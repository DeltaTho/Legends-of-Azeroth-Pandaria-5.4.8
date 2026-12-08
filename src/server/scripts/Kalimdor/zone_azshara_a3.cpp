/*
* This file is part of the Legends of Azeroth Pandaria Project. See THANKS file for Copyright information
*
* This program is free software; you can redistribute it and/or modify it
* under the terms of the GNU General Public License as published by the
* Free Software Foundation; either version 2 of the License, or (at your
* option) any later version.
*
* This program is distributed in the hope that it will be useful, but WITHOUT
* ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
* FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for
* more details.
*
* You should have received a copy of the GNU General Public License along
* with this program. If not, see <http://www.gnu.org/licenses/>.
*/

// Azshara, Archmage Xylem's camp at the Ruins of Nordressa: Trouble Under Foot (14226), Renewable Resource (14250)
// and Waste of Thyme (14263).

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "SpellMgr.h"
#include "Spell.h"
#include "Player.h"
#include "PetDefines.h"
#include <mutex>
#include <unordered_set>
#include <unordered_map>

enum XylemErrands
{
    QUEST_TROUBLE_UNDER_FOOT        = 14226,

    NPC_PERSONAL_ARCANE_ASSISTANT   = 35178,
    NPC_LEGASHI_SATYR               = 6200,
    NPC_LEGASHI_ROGUE               = 6201,
    NPC_LEGASHI_HELLCALLER          = 6202,

    SPELL_FORCECAST_SUMMON_ASSISTANT = 67843,   // the Image casts it on the player, who then casts 67842 Summon Personal Arcane Assistant
    SPELL_POLYMORPH_INSECT          = 67794,    // pet bar, 30 yd, 1 s transform into the cockroach model
    SPELL_SUMMON_COCKROACH          = 67822,    // summons Polymorphed Cockroach 35628 for 60 s, caster looks like Invisible Stalker for 60 s
    SPELL_RETURN_TO_CAMP            = 68945,    // pet bar, teleports the master to spell_target_position
    SPELL_ASSISTANT_HEARTBEAT       = 69951,    // area aura on the assistant and on its owner within 100 yd, Azshara only

    SPELL_SUMMON_BESALT_BUNNY_10    = 67960,    // Besalt Bunny 35772 at a random point 10 yd around the caster
    SPELL_SUMMON_BESALT_BUNNY_12    = 67961,    // 12 yd
    SPELL_SUMMON_BESALT_BUNNY_15    = 67962,    // 15 yd

    ZONE_AZSHARA                    = 16,

    GO_LIVING_IRE_THYME             = 195587,
    LIVING_IRE_PLANT_WINDOW         = 60,       // seconds; the plant's respawn time

    TEXT_IMAGE_DISMISS_PET          = 10,       // creature_text group of the Image of Archmage Xylem 35187
};

// Players the Image has already told to dismiss their pet (TEXT_IMAGE_DISMISS_PET). One telling per need: the entry goes
// when the player gets an assistant, hands the quest in, abandons it or logs out. Maps update on several threads.
static std::mutex PetWarningLock;
static std::unordered_set<uint32> PetWarningGiven;

static bool MarkPetWarningGiven(Player* player)
{
    std::lock_guard<std::mutex> lock(PetWarningLock);
    return PetWarningGiven.insert(player->GetGUID().GetCounter()).second;
}

static void ClearPetWarning(Player* player)
{
    std::lock_guard<std::mutex> lock(PetWarningLock);
    PetWarningGiven.erase(player->GetGUID().GetCounter());
}

static bool IsAssistantQuestActive(Player* player)
{
    QuestStatus status = player->GetQuestStatus(QUEST_TROUBLE_UNDER_FOOT);
    return status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE;
}

// Takes a player's assistants away from the player's side: it does not wait for the assistant's own update. With
// onlyStale it keeps one that is alive and within its leash and says whether there is one.
static bool DismissArcaneAssistants(Player* player, bool onlyStale)
{
    std::list<Creature*> assistants;
    player->GetAllMinionsByEntry(assistants, NPC_PERSONAL_ARCANE_ASSISTANT);

    bool kept = false;
    for (Creature* assistant : assistants)
    {
        if (onlyStale && assistant->IsAlive() && assistant->GetMap() == player->GetMap() && assistant->IsWithinDist(player, 100.0f))
        {
            kept = true;
            continue;
        }

        if (player->GetPetGUID() == assistant->GetGUID())
            player->SetPetGUID(ObjectGuid::Empty);
        assistant->DespawnOrUnsummon();
    }

    if (!kept)
        player->RemoveAurasDueToSpell(SPELL_ASSISTANT_HEARTBEAT);
    return kept;
}

static bool IsLegashiDemon(uint32 entry)
{
    return entry == NPC_LEGASHI_SATYR || entry == NPC_LEGASHI_ROGUE || entry == NPC_LEGASHI_HELLCALLER;
}

// Personal Arcane Assistant 35178 (quest 14226 Trouble Under Foot). Summoned by 67842 as the player's guardian pet
// (SummonProperties 2201: category PET, quest slot 6), so the core gives it a pet bar.
// Sourced: the bar holds Polymorph Insect on the first button and Return to Camp on the last and nothing else; the
// assistant does nothing in a fight; it is lost when its master goes away (the heartbeat 69951 reaches 100 yd and is
// castable in Azshara only) and a new one comes from the Image of Archmage Xylem.
// A class pet and the assistant do not go together: with a pet out the Image gives none, and calling the pet sends the
// assistant away (Wowhead 2010-11-27 and its reply, 2014-02-25, 2024-05-04).
// Ours: it stays while the quest is in the log (complete included, so Return to Camp still works for the turn-in), goes
// at the turn-in or an abandon, and comes along when Return to Camp moves its master.
//
// Lifetime. The assistant is an active object, so its own check runs wherever its master went; the same ends are also
// reached from the master's side without it (player_azshara_arcane_assistant: quest state, leaving Azshara; the core
// unsummons it on logout and map change), and the Image's hand-out clears whatever is left before giving a new one.
struct npc_azshara_arcane_assistant : public ScriptedAI
{
    npc_azshara_arcane_assistant(Creature* creature) : ScriptedAI(creature) { }

    enum
    {
        CHECK_INTERVAL  = 1000,
        CHECK_GRACE     = 3000,     // the heartbeat's first tick and a teleport of the master both need a moment
    };

    uint32 checkTimer = CHECK_GRACE;
    bool returning = false;

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        // Runs from TempSummon::InitSummon, before Guardian::InitSummon sends the bar and the react state to the client.
        me->SetReactState(REACT_PASSIVE);

        // A guardian is updated only while a player is near it. Its master leaves in one step (Return to Camp, a spirit
        // healer, a hearthstone inside Kalimdor, a flight), and the leash below has to run then.
        me->setActive(true, ActiveFlags::Script);

        // Unit::SetMinion made the assistant the master's pet (summon category PET). Left there it would refuse the
        // class pet's summon (Spell::CheckCast, ALREADY_HAVE_SUMMON) with no way to dismiss it. The bar hangs on
        // UNIT_FIELD_SUMMON, not on this; UpdateAI sends the assistant away when a real pet takes the place.
        if (Unit* owner = me->GetOwner())
            if (owner->GetPetGUID() == me->GetGUID())
                owner->SetPetGUID(ObjectGuid::Empty);

        if (CharmInfo* charmInfo = me->GetCharmInfo())
        {
            // No attack / follow / stay and no stance buttons: two spells, first and last slot.
            charmInfo->InitEmptyActionBar(false);
            charmInfo->SetActionBar(ACTION_BAR_INDEX_START, SPELL_POLYMORPH_INSECT, ACT_PASSIVE);
            charmInfo->SetActionBar(ACTION_BAR_INDEX_END - 1, SPELL_RETURN_TO_CAMP, ACT_PASSIVE);
        }

        me->CastSpell(me, SPELL_ASSISTANT_HEARTBEAT, true);
    }

    // The pet handler clears the movement and calls AttackStart after a cast on an enemy; the assistant never fights.
    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    // A button pressed out of range or out of sight (the pet handler comes here for these two results only): the
    // assistant does not run to the target, the player gets the cast error.
    void SpellRequiresMovement(Unit* target, Spell* spell) override
    {
        spell->SendPetCastResult(target && !me->IsWithinLOSInMap(target) ? SPELL_FAILED_LINE_OF_SIGHT : SPELL_FAILED_OUT_OF_RANGE);
        spell->finish(false);
        delete spell;
    }

    void SpellHitTarget(Unit* target, SpellInfo const* spell) override
    {
        if (spell->Id == SPELL_RETURN_TO_CAMP && target->GetGUID() == me->GetOwnerGUID())
        {
            returning = true;
            checkTimer = CHECK_INTERVAL;
        }
    }

    void JustDied(Unit* /*killer*/) override
    {
        me->DespawnOrUnsummon(1000);
    }

    void UpdateAI(uint32 diff) override
    {
        if (checkTimer > diff)
        {
            checkTimer -= diff;
            return;
        }

        checkTimer = CHECK_INTERVAL;

        Unit* ownerUnit = me->GetOwner();
        Player* owner = ownerUnit ? ownerUnit->ToPlayer() : nullptr;
        if (!owner || !owner->IsInWorld())
        {
            me->DespawnOrUnsummon();
            return;
        }

        // Quest gone, or the master called a pet of his own.
        if (!IsAssistantQuestActive(owner) || (owner->GetPetGUID() && owner->GetPetGUID() != me->GetGUID()))
        {
            me->DespawnOrUnsummon();
            return;
        }

        if (returning)
        {
            // Return to Camp moved the master; the camp is far beyond the heartbeat. Wait for the client to confirm the
            // teleport (the master's cell is loaded then) and go to its side.
            if (owner->IsBeingTeleported())
                return;

            returning = false;
            if (owner->GetMap() == me->GetMap() && !me->IsWithinDist(owner, 20.0f))
            {
                float x, y, z;
                owner->GetClosePoint(x, y, z, me->GetObjectSize(), PET_FOLLOW_DIST, me->GetFollowAngle());
                me->NearTeleportTo(x, y, z, owner->GetOrientation());
                checkTimer = CHECK_GRACE;
            }
        }
        else if (owner->GetMap() != me->GetMap() || owner->GetZoneId() != ZONE_AZSHARA || !me->IsWithinDist(owner, 100.0f))
        {
            // What the heartbeat stands for, checked directly: an area aura comes and goes on its own 500 ms timer.
            me->DespawnOrUnsummon();
            return;
        }

        if (!me->HasUnitState(UNIT_STATE_CASTING) && me->GetMotionMaster()->GetCurrentMovementGeneratorType() != FOLLOW_MOTION_TYPE)
            me->GetMotionMaster()->MoveFollow(owner, PET_FOLLOW_DIST, me->GetFollowAngle());
    }
};

// Forcecast Summon Personal Arcane Assistant 67843, cast by the Image of Archmage Xylem on a player (SmartAI: on accepting
// 14226 and on every hello while it is in the log). Talking to the Image again is the sourced way to a new assistant, so
// the hand-out first clears what a lost one left behind; it must work whatever became of the old one.
//  - A live assistant within its leash: nothing happens.
//  - Any other assistant of the player (dead, left behind) is unsummoned and the heartbeat is taken off the player.
//  - A class pet out: no assistant (sourced: "if you have one out, you'll have to dismiss"; 67842 fails in CheckCast on
//    the pet guid). Ours: the Image says why, to that player, once until he has had an assistant. The pet guid also
//    stands for a dead pet that was not dismissed (until its corpse is gone) and is empty while a flying mount has put
//    the pet away: that player gets an assistant and loses it when the pet comes back, as with any called pet.
class spell_azshara_forcecast_arcane_assistant : public SpellScript
{
    PrepareSpellScript(spell_azshara_forcecast_arcane_assistant);

    void HandleForceCast(SpellEffIndex effIndex)
    {
        Player* player = GetHitPlayer();
        if (!player)
            return;

        if (!IsAssistantQuestActive(player) || DismissArcaneAssistants(player, true))
        {
            PreventHitDefaultEffect(effIndex);
            return;
        }

        if (player->GetPetGUID())
        {
            PreventHitDefaultEffect(effIndex);
            if (MarkPetWarningGiven(player))
                if (Creature* image = GetCaster()->ToCreature())
                    if (image->IsAIEnabled)
                        image->AI()->Talk(TEXT_IMAGE_DISMISS_PET, player);
            return;
        }

        ClearPetWarning(player);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_azshara_forcecast_arcane_assistant::HandleForceCast, EFFECT_0, SPELL_EFFECT_FORCE_CAST);
    }
};

// The master's side of the assistant's lifetime: it goes when Trouble Under Foot leaves the log (turn-in, abandon) and
// when the master leaves Azshara, without waiting for the assistant's own update.
class player_azshara_arcane_assistant : public PlayerScript
{
public:
    player_azshara_arcane_assistant() : PlayerScript("player_azshara_arcane_assistant") { }

    // OnQuestAbandoned also runs at a hand-in (RewardQuest -> RemoveActiveQuest); both end the assistant.
    void OnQuestAbandoned(Player* player, Quest const* quest) override
    {
        if (quest && quest->GetQuestId() == QUEST_TROUBLE_UNDER_FOOT)
        {
            DismissArcaneAssistants(player, false);
            ClearPetWarning(player);
        }
    }

    void OnQuestRewarded(Player* player, Quest const* quest) override
    {
        if (quest && quest->GetQuestId() == QUEST_TROUBLE_UNDER_FOOT)
        {
            DismissArcaneAssistants(player, false);
            ClearPetWarning(player);
        }
    }

    void OnLogout(Player* player) override
    {
        ClearPetWarning(player);
    }

    void OnUpdateZone(Player* player, uint32 newZone, uint32 /*newArea*/) override
    {
        if (newZone != ZONE_AZSHARA)
            DismissArcaneAssistants(player, false);
    }
};

// Polymorph Insect 67794 (the assistant's first button). The spell itself only shows the cockroach model on its target
// for a second; a Legashi demon it lands on answers with Summon Cockroach 67822 on itself (DBC id block; inferred link).
// The answer waits for the demon's next update so that the hit of 67794 is over before the demon evades.
class spell_azshara_polymorph_insect : public SpellScript
{
    PrepareSpellScript(spell_azshara_polymorph_insect);

    void HandleAfterHit()
    {
        Creature* demon = GetHitCreature();
        if (!demon || !IsLegashiDemon(demon->GetEntry()) || !demon->IsAlive() || demon->HasAura(SPELL_SUMMON_COCKROACH))
            return;

        demon->m_Events.Schedule(1, [demon]()
        {
            if (demon->IsAlive() && !demon->HasAura(SPELL_SUMMON_COCKROACH))
                demon->CastSpell(demon, SPELL_SUMMON_COCKROACH, true);
        });
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_azshara_polymorph_insect::HandleAfterHit);
    }
};

// Summon Cockroach 67822, cast by a Legashi demon on itself: a Polymorphed Cockroach 35628 appears where it stands (wild
// summon, 60 s, anybody may squash it) and the demon takes the Invisible Stalker model for 60 s (DBC).
// Ours: while it is hidden the demon is out of the fight - passive, not selectable, not attackable - and walks home
// unseen; when the aura ends it is an ordinary demon again. SmartAI's evade keeps auras the creature cast on itself, so
// the 60 s survive it.
class spell_azshara_summon_cockroach : public AuraScript
{
    PrepareAuraScript(spell_azshara_summon_cockroach);

    enum { HIDDEN_FLAGS = UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC };

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Creature* demon = GetTarget()->ToCreature();
        if (!demon || !IsLegashiDemon(demon->GetEntry()))
            return;

        demon->SetReactState(REACT_PASSIVE);
        demon->SetFlag(UNIT_FIELD_FLAGS, HIDDEN_FLAGS);

        // Not from inside the aura's own application: the evade walks the demon's auras.
        demon->m_Events.Schedule(1, [demon]()
        {
            if (demon->IsAlive() && demon->HasAura(SPELL_SUMMON_COCKROACH) && demon->IsAIEnabled)
                demon->AI()->EnterEvadeMode();
        });
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Creature* demon = GetTarget()->ToCreature();
        if (!demon || !IsLegashiDemon(demon->GetEntry()))
            return;

        demon->RemoveFlag(UNIT_FIELD_FLAGS, HIDDEN_FLAGS);
        demon->InitializeReactState();
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_azshara_summon_cockroach::HandleApply, EFFECT_1, SPELL_AURA_TRANSFORM, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_summon_cockroach::HandleRemove, EFFECT_1, SPELL_AURA_TRANSFORM, AURA_EFFECT_HANDLE_REAL);
    }
};

// Besalt Bunny Spell Spawner 67964 (quest 14250 Renewable Resource). Balboa casts it on himself when an Arcane Charge's
// detection pulse reaches him. Its script effect was unbound; the spells beside it in the DBC summon a Besalt Bunny 10,
// 12 or 15 yd around the caster, and each bunny drops one Animate Besalt Chunk 195602 (its SmartAI casts 67950).
// Sourced: five chunks fly out of the giant. Ours: how the five are spread over the three distances.
class spell_azshara_besalt_bunny_spawner : public SpellScript
{
    PrepareSpellScript(spell_azshara_besalt_bunny_spawner);

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        for (uint32 spell : { SPELL_SUMMON_BESALT_BUNNY_10, SPELL_SUMMON_BESALT_BUNNY_10, SPELL_SUMMON_BESALT_BUNNY_12, SPELL_SUMMON_BESALT_BUNNY_12, SPELL_SUMMON_BESALT_BUNNY_15 })
            caster->CastSpell(caster, spell, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_azshara_besalt_bunny_spawner::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// Living Ire 67887 (quest 14263 Waste of Thyme), cast at the player who opens a Living Ire Thyme by the plant's linked
// trap (core: GameObject::CastLinkedTrapSpell, through a World Trigger standing on the plant). A plant that holds only
// its quest item goes back to "ready" when the loot window is closed without taking it, and every reopening would add a
// stack. Sourced: a stack per pick. So a player gets one stack from one plant: the same plant gives him no second stack
// for 60 s, the time a picked plant needs to grow back. Ours: the bookkeeping. Casts that do not come from a plant
// (no thyme within 2 yd of the caster) are not touched.
static std::mutex LivingIreLock;
static std::unordered_map<uint64, time_t> LivingIreGiven;      // (player low guid << 32 | plant low guid) -> time of the stack

class spell_azshara_living_ire : public SpellScript
{
    PrepareSpellScript(spell_azshara_living_ire);

    SpellCastResult CheckPlant()
    {
        Unit* target = GetExplTargetUnit();
        if (!target || target->GetTypeId() != TYPEID_PLAYER || GetCaster()->GetTypeId() != TYPEID_UNIT)
            return SPELL_CAST_OK;

        GameObject* plant = GetCaster()->FindNearestGameObject(GO_LIVING_IRE_THYME, 2.0f);
        if (!plant)
            return SPELL_CAST_OK;

        uint64 key = (uint64(target->GetGUID().GetCounter()) << 32) | uint64(plant->GetGUID().GetCounter());
        time_t now = time(nullptr);

        std::lock_guard<std::mutex> lock(LivingIreLock);
        if (LivingIreGiven.size() > 512)
            for (auto itr = LivingIreGiven.begin(); itr != LivingIreGiven.end();)
                itr = now - itr->second >= LIVING_IRE_PLANT_WINDOW ? LivingIreGiven.erase(itr) : std::next(itr);

        auto itr = LivingIreGiven.find(key);
        if (itr != LivingIreGiven.end() && now - itr->second < LIVING_IRE_PLANT_WINDOW)
            return SPELL_FAILED_DONT_REPORT;

        LivingIreGiven[key] = now;
        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_azshara_living_ire::CheckPlant);
    }
};

void AddSC_azshara_a3()
{
    new creature_script<npc_azshara_arcane_assistant>("npc_azshara_arcane_assistant");
    new spell_script<spell_azshara_forcecast_arcane_assistant>("spell_azshara_forcecast_arcane_assistant");
    new player_azshara_arcane_assistant();
    new spell_script<spell_azshara_polymorph_insect>("spell_azshara_polymorph_insect");
    new aura_script<spell_azshara_summon_cockroach>("spell_azshara_summon_cockroach");
    new spell_script<spell_azshara_besalt_bunny_spawner>("spell_azshara_besalt_bunny_spawner");
    new spell_script<spell_azshara_living_ire>("spell_azshara_living_ire");
}

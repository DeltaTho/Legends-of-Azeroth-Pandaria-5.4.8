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

// Azshara, Bear's Head: Xylem's Asylum and Azuregos's refuge (14299, 14389 Wasn't It Obvious?, 14390 Easy is Boring,
// 14391 Turning the Tables, 14392 Farewell, Minnow).

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "Player.h"
#include "TemporarySummon.h"
#include "ObjectAccessor.h"
#include "DBCStores.h"
#include "Group.h"
#include "Opcodes.h"
#include "WorldPacket.h"
#include "WorldSession.h"

enum AzuregosRefuge
{
    AREA_BEARS_HEAD                 = 1224,     // AreaGroup 2103 of Death? 69812, Death? 2 94606 and Safe Fall 82655

    NPC_DEAD_PLAYER                 = 37053,

    QUEST_WASNT_IT_OBVIOUS          = 14389,
    AREATRIGGER_FIND_ANARA          = 5610,     // the quest's only objective: sphere of 46.5 yd around Anara, phase id 171

    SPELL_FALL_TO_DEATH_PORTAL      = 68744,    // teleport above the refuge + Safe Fall 82655 + periodic dummy (100 ms) naming 75404
    SPELL_FALL_TO_DEATH_AURA        = 75404,    // dummy aura naming 69812, removed by landing + REMOVE_AURA 68744
    SPELL_DEATH                     = 69812,    // phase mask 4 / phase 171, linked 94606 (pacify, silence, grey screen), summons 37053
    SPELL_CLONE_ME                  = 45204,    // the target takes the caster's look (mirror image data)

    PHASEMASK_SPIRIT_WORLD          = 4,        // Anara 37040 and the Spirit of Azuregos 36436

    SPELL_SEE_SHADOW_PORTAL         = 68694,    // the three portal stones at the summit of the Arcane Pinnacle (section B2)
    SPELL_SEE_FIRE_PORTAL           = 68695,
    SPELL_SEE_FROST_PORTAL          = 68696,
    SPELL_SEE_TOWER_PORTAL          = 69952,    // detects invisibility type 5: Xylem's Retreat 201606 in the same portal stack

    SPELL_IDENTITY_CRISIS_FIRST     = 74590,    // 74590-74604: transform into one of Xylem's fifteen apprentices, 30 min
    SPELL_IDENTITY_CRISIS_LAST      = 74604,

    SPELL_SAFE_FALL                 = 82655,    // safe fall 999, 10 min, castable in Bear's Head only

    QUEST_XYLEMS_ASYLUM             = 14299,
    SPELL_ARCANE_PORTAL             = 66827,    // the Waning Sanity portals' teleport to the summit of the Arcane Pinnacle (section B2's row)
};

// Fall to Death Portal 68744 (quest 14389 Wasn't It Obvious?). The object Ambitious Reach 196474 behind Joanna makes its
// user cast 69814, which force-casts this on him: he is moved above the refuge (spell_target_position) with Safe Fall
// 82655, and effect 2 ticks every 100 ms with Fall to Death Aura 75404 as its amount.
// Sourced (DBC): the chain 68744 -> 75404 -> 69812. The tick puts 75404 on the falling player; 75404's second effect
// removes this aura, and 75404 itself is removed by landing (AuraInterruptFlags 0x02000000).
// Ours: 75404 is handed over only once the teleport is acknowledged and the player is in the air and not flying, and
// the three ways this aura gives up without a death (real death or outside Bear's Head; never in the air, i.e. no
// destination row; still flying - the object dismounts its user, so this is a druid's flight form).
class spell_azshara_fall_to_death_portal : public AuraScript
{
    PrepareAuraScript(spell_azshara_fall_to_death_portal);

    enum
    {
        MIN_AIRBORNE_HEIGHT     = 3,        // yd above the floor: higher than a jump, far below the 33 yd of the arrival
        NEVER_AIRBORNE_TIMEOUT  = 10000,
        FLYING_TIMEOUT          = 60000,
    };

    uint32 elapsed = 0;

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsInWorld())
            return;

        // The teleport of effect 0 is not acknowledged yet: the position is not the one to judge.
        if (player->IsBeingTeleported())
            return;

        // Death? can only be cast in Bear's Head; a real death ends the fall too (the aura goes with the other auras).
        if (!player->IsAlive() || player->GetAreaId() != AREA_BEARS_HEAD)
        {
            Remove();
            return;
        }

        elapsed += aurEff->GetAmplitude() > 0 ? aurEff->GetAmplitude() : 100;

        // The movement flags are the client's and may predate the teleport; the height is the server's own.
        float const floorZ = player->GetMapHeight(player->GetPositionX(), player->GetPositionY(), player->GetPositionZ() + 0.5f);
        bool const airborne = player->IsFalling() || player->GetPositionZ() - floorZ >= float(MIN_AIRBORNE_HEIGHT);

        if (airborne && !player->IsFlying())
        {
            // 75404's second effect removes this aura.
            player->CastSpell(player, SPELL_FALL_TO_DEATH_AURA, true);
            return;
        }

        if (elapsed >= uint32(airborne ? FLYING_TIMEOUT : NEVER_AIRBORNE_TIMEOUT))
            Remove();
    }

    void Register() override
    {
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_azshara_fall_to_death_portal::HandlePeriodic, EFFECT_2, SPELL_AURA_PERIODIC_DUMMY);
    }
};

// Where a player falling from Ambitious Reach lands (the destination of 68744 is straight above it).
Position const SpiritWorldLandingSpot = { 3880.52f, -4902.86f, 146.7f, 0.88f };

// "Find Anara, and hopefully, Azuregos": the objective of 14389 is areatrigger 5610, which exists in phase 171 only, the
// phase Death? gives. The client reports a trigger when it walks into it; whether it also does for a player who gets the
// phase while already standing inside is not known, and nothing else credited the quest. So the server reports the
// trigger for him (ours), through the handler the client's packet would reach: it checks the position, the conditions
// and the quest state itself, and a second report finds the quest complete and does nothing.
// Party bots (ours): a bot has no client, so it sends no fall-land packet and no areatrigger, and it does not click
// Ambitious Reach; it can neither take the fall nor enter the spirit world. When a player is credited, the bots of his
// group that have the quest open and are in Bear's Head are completed with him.
static void ReportFindAnaraTrigger(Player* player)
{
    if (!player->HasAura(SPELL_DEATH) || player->GetQuestStatus(QUEST_WASNT_IT_OBVIOUS) != QUEST_STATUS_INCOMPLETE)
        return;

    AreaTriggerEntry const* trigger = sAreaTriggerStore.LookupEntry(AREATRIGGER_FIND_ANARA);
    if (!trigger || !player->IsInAreaTrigger(trigger))
        return;

    WorldPacket packet(CMSG_AREATRIGGER);
    packet << uint32(AREATRIGGER_FIND_ANARA);
    packet.WriteBit(0);     // from the client
    packet.WriteBit(1);     // entered
    packet.FlushBits();
    packet.rpos(0);
    player->GetSession()->HandleAreaTriggerOpcode(packet);

    if (player->GetQuestStatus(QUEST_WASNT_IT_OBVIOUS) != QUEST_STATUS_COMPLETE)
        return;

    if (Group* group = player->GetGroup())
        for (GroupReference* itr = group->GetFirstMember(); itr != nullptr; itr = itr->next())
            if (Player* member = itr->GetSource())
                if (member != player && member->GetSession()->IsBot() && member->IsInWorld() && member->IsAlive() &&
                    member->GetMapId() == player->GetMapId() && member->GetAreaId() == AREA_BEARS_HEAD &&
                    member->GetQuestStatus(QUEST_WASNT_IT_OBVIOUS) == QUEST_STATUS_INCOMPLETE)
                    member->CompleteQuest(QUEST_WASNT_IT_OBVIOUS);
}

// Fall to Death Aura 75404: a hidden dummy aura whose amount names Death? 69812, with no duration and removed by
// landing (AuraInterruptFlags 0x02000000, honoured in Player::HandleFall on the client's fall-land packet, whatever the
// height or speed of the fall: "even after casting Levitate you still die when you contact the ground", Wowhead 14389
// 2010-11-29). All of that is the DBC's and the core's; the script only casts the named spell when the aura goes that
// way. The player turns "ghost": phase mask 4 with the grey screen, pacified and silenced (94606), where Anara and the
// Spirit of Azuregos stand, and Dead Player 37053 is summoned on the spot. He is alive throughout ("does not count as
// a death in the statistics", Wowhead 14389 2012-02-26).
// Ours: Death? only for a living player in Bear's Head, and cast on the next update - HandleFall runs before the
// landing position of the same packet is stored, and the body is summoned where the player is. The landing spot is
// inside areatrigger 5610, which is reported at once (see above).
class spell_azshara_fall_to_death_aura : public AuraScript
{
    PrepareAuraScript(spell_azshara_fall_to_death_aura);

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode() != AURA_REMOVE_BY_INTERRUPT)
            return;

        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;

        player->m_Events.Schedule(1, [player]()
        {
            if (!player->IsAlive() || player->GetAreaId() != AREA_BEARS_HEAD)
                return;

            if (!player->HasAura(SPELL_DEATH))
                player->CastSpell(player, SPELL_DEATH, true);

            ReportFindAnaraTrigger(player);
        });
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_fall_to_death_aura::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// Login in Bear's Head, and Xylem's Asylum abandoned there.
// - Fall to Death Aura 75404 has no duration and is saved: a player who logged out during the fall would carry it to his
//   next landing in Bear's Head, wherever and whenever that is. It goes at login (ours); he uses Ambitious Reach again.
// - Death? 69812 is saved too, so a player who logs out in the spirit world comes back as a "ghost", but the body the
//   spell summoned left the world with him. It is put back (ours) at the landing spot, which is where it lay unless he
//   drifted on the way down.
// - Xylem's Asylum 14299 abandoned on the plateau: the detection of both Xylem's Retreat portals and of the portal back
//   to the summit goes with the quest, and the only giver is Xylem's Image at the summit. The player is sent there
//   (ours), by the spell the portal back casts.
class player_azshara_spirit_world : public PlayerScript
{
public:
    player_azshara_spirit_world() : PlayerScript("player_azshara_spirit_world") { }

    void OnLogin(Player* player) override
    {
        player->RemoveAurasDueToSpell(SPELL_FALL_TO_DEATH_AURA);

        if (player->IsAlive() && player->HasAura(SPELL_DEATH) && player->GetAreaId() == AREA_BEARS_HEAD)
            player->SummonCreature(NPC_DEAD_PLAYER, SpiritWorldLandingSpot, TEMPSUMMON_MANUAL_DESPAWN, Milliseconds(0), 0, player->GetGUID());
    }

    void OnQuestAbandoned(Player* player, Quest const* quest) override
    {
        if (quest && quest->GetQuestId() == QUEST_XYLEMS_ASYLUM && player->IsAlive() && player->GetAreaId() == AREA_BEARS_HEAD)
            player->CastSpell(player, SPELL_ARCANE_PORTAL, true);
    }
};

// Dead Player 37053: the third effect of Death? 69812 summons it where the player landed, private to him and his
// group (SummonProperties 942: ally, personal spawn). Its template model is the invisible stalker.
// Sourced: "if you talk to Anara and 'return' to the land of the living, you'll find your original body where you
// landed and 'died'. You're now a clone of yourself" (Wowhead 14391, 2012-08-27); the script effects 69941 "Mirror Image"
// and 69962 "Dead" in the same DBC id block name the two steps.
// Ours: the body is seen from both sides (spirit world and living); one body per player; it goes when its owner leaves
// Bear's Head or the world, or after half an hour. A player who lands in a shapeshift form or under a transform leaves
// a body of his own race (the plain model: the core sends the mirror image's gear and features only for a player in his
// own shape). While its owner is a "ghost" the body also reports areatrigger 5610 for him every two seconds - for the
// player who drifted on the way down (Levitate) and walks to Anara.
struct npc_azshara_dead_player : public ScriptedAI
{
    npc_azshara_dead_player(Creature* creature) : ScriptedAI(creature) { }

    enum
    {
        CHECK_INTERVAL  = 2000,
        MAX_LIFETIME    = 30 * MINUTE * IN_MILLISECONDS,
    };

    ObjectGuid ownerGuid;
    uint32 checkTimer = CHECK_INTERVAL;
    uint32 lifetime = 0;

    void IsSummonedBy(Unit* summoner) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);

        Player* owner = summoner ? summoner->ToPlayer() : nullptr;
        if (!owner)
        {
            me->DespawnOrUnsummon(1);
            return;
        }

        ownerGuid = owner->GetGUID();

        // One body per player: an earlier one (he was returned to life and fell again) goes.
        std::list<TempSummon*> bodies;
        owner->GetSummons(bodies, NPC_DEAD_PLAYER);
        for (TempSummon* body : bodies)
            if (body != me)
                body->DespawnOrUnsummon();

        // Summoned before the phase aura of the same spell lands, so it carries the living phase; the ghost sees it too.
        me->SetPhaseMask(PHASEMASK_NORMAL | PHASEMASK_SPIRIT_WORLD, true);

        // Clone Me copies the display its caster has at this moment.
        owner->CastSpell(me, SPELL_CLONE_ME, true);
        if (owner->GetDisplayId() != owner->GetNativeDisplayId())
        {
            // No mirror image data is sent for a player out of his own shape: show the race's model without asking for it.
            me->SetDisplayId(owner->GetNativeDisplayId());
            me->RemoveFlag(UNIT_FIELD_FLAGS_2, UNIT_FLAG2_MIRROR_IMAGE);
        }

        me->SetStandState(UNIT_STAND_STATE_DEAD);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void UpdateAI(uint32 diff) override
    {
        lifetime += diff;

        if (checkTimer > diff)
        {
            checkTimer -= diff;
            return;
        }

        checkTimer = CHECK_INTERVAL;

        Player* owner = ObjectAccessor::GetPlayer(*me, ownerGuid);
        if (!owner || !owner->IsInWorld() || owner->GetMapId() != me->GetMapId() || owner->GetAreaId() != AREA_BEARS_HEAD || lifetime >= MAX_LIFETIME)
        {
            me->DespawnOrUnsummon();
            return;
        }

        ReportFindAnaraTrigger(owner);
    }
};

// See Tower Portal 69952 (quest 14299 Xylem's Asylum): "I have opened the portal to my retreat". Xylem's Retreat stands on
// the same spot as the three trial portals at the summit of the Arcane Pinnacle and is seen with this detection only
// (invisibility type 5; the spell can be cast in area 4801 alone). Its spell_area row casts it on a player who has the
// quest whenever he enters the summit and on every quest status change there (Player::SendQuestUpdate).
// Ours: one portal shows at a time, and the last choice stands. While a portal stone's detection is on the player this
// spell is not cast, so a quest accepted, completed, handed in or abandoned at the summit does not swap the trial
// portal he chose for the retreat. Xylem's Image takes the stone's detection off before he casts it (SmartAI, on
// accepting the quest and on a greeting), leaving the summit takes it off too (AreaGroup 1843), and the next arrival
// casts this again. The spell's effects 1 and 2, which name See Fire Portal and See Frost Portal, have nothing left to
// remove and stay unscripted.
class spell_azshara_see_tower_portal : public SpellScript
{
    PrepareSpellScript(spell_azshara_see_tower_portal);

    SpellCastResult CheckStoneDetection()
    {
        for (uint32 spellId : { SPELL_SEE_SHADOW_PORTAL, SPELL_SEE_FIRE_PORTAL, SPELL_SEE_FROST_PORTAL })
            if (GetCaster()->HasAura(spellId))
                return SPELL_FAILED_DONT_REPORT;

        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_azshara_see_tower_portal::CheckStoneDetection);
    }
};

// 68694 - See Shadow Portal, 68695 - See Fire Portal, 68696 - See Frost Portal: a second script beside section B2's
// spell_azshara_see_trial_portal. A portal stone clicked after Xylem opened his retreat shows its trial portal alone:
// the tower portal's detection goes (ours; the stones' spells have no effect that names 69952, and the two portals
// would otherwise overlap on one spot). It stays away until the player talks to Xylem's Image or comes back to the
// summit (see above).
class spell_azshara_trial_stone_hides_tower_portal : public SpellScript
{
    PrepareSpellScript(spell_azshara_trial_stone_hides_tower_portal);

    void HandleAfterHit()
    {
        if (Unit* target = GetHitUnit())
            target->RemoveAurasDueToSpell(SPELL_SEE_TOWER_PORTAL);
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_azshara_trial_stone_hides_tower_portal::HandleAfterHit);
    }
};

// Identity Crisis 74589, the use effect of the Faded Wizard Hat 53057 (reward of 14392 Farewell, Minnow). The spell
// itself is a 30 min transform into creature 0; the fifteen spells after it each transform into one of Xylem's
// apprentices (Coral, Darwin, Fib, Henny, Joanna, Lobos, Lux, Morta, Quarla, Raethas, Phloem, Teresa, Tex, Tharkul, Zoey)
// for 30 min, and nothing chose one.
// Sourced: "The first time I used the hat it turned me into a male goblin then the second time it turned me into a male
// orc"; "male and female goblin, orc, undead, gnome, human, elf" (Wowhead 14392, 2010-12-01) - the apprentices' races.
// Ours: the empty base aura is not applied (one buff, not two), and a new use replaces the look of the last one.
class spell_azshara_identity_crisis : public SpellScript
{
    PrepareSpellScript(spell_azshara_identity_crisis);

    void HandleTransform(SpellEffIndex /*effIndex*/)
    {
        PreventHitAura();

        Unit* target = GetHitUnit();
        if (!target)
            return;

        for (uint32 spellId = SPELL_IDENTITY_CRISIS_FIRST; spellId <= SPELL_IDENTITY_CRISIS_LAST; ++spellId)
            target->RemoveAurasDueToSpell(spellId);

        target->CastSpell(target, urand(SPELL_IDENTITY_CRISIS_FIRST, SPELL_IDENTITY_CRISIS_LAST), true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_azshara_identity_crisis::HandleTransform, EFFECT_0, SPELL_EFFECT_APPLY_AURA);
    }
};

// Safe Fall 82655 in Bear's Head. Sourced: players who drop off the plateau live - "If you fall off when you're
// transported, there is a portal at the base of the mountain ... that will take you up to the top" (Wowhead 14299,
// 2012-12-22), "if you simply jump off the cliff and land in the area where Azuregos is you won't take even 1hp of fall
// damage" (14389, 2010-11-29); the spell is limited to Bear's Head (AreaGroup 2103) and lasts ten minutes, and the
// only cast in the data is the Fall to Death Portal's.
// Ours: how the plateau gives it - a spell_area row casts it on everybody who enters Bear's Head, whatever his quests
// (a player who abandons Xylem's Asylum up there must still get down alive), and this script casts it again when it
// runs out or is clicked off there, since spell_area is not read again while the player stays in the area.
class spell_azshara_bears_head_safe_fall : public AuraScript
{
    PrepareAuraScript(spell_azshara_bears_head_safe_fall);

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        AuraRemoveMode const mode = GetTargetApplication()->GetRemoveMode();
        if (mode != AURA_REMOVE_BY_EXPIRE && mode != AURA_REMOVE_BY_CANCEL)
            return;

        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;

        // Not from inside the aura's own removal. A cast outside Bear's Head fails.
        player->m_Events.Schedule(1, [player]()
        {
            if (player->GetAreaId() == AREA_BEARS_HEAD && !player->HasAura(SPELL_SAFE_FALL))
                player->CastSpell(player, SPELL_SAFE_FALL, true);
        });
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_bears_head_safe_fall::HandleRemove, EFFECT_0, SPELL_AURA_SAFE_FALL, AURA_EFFECT_HANDLE_REAL);
    }
};

void AddSC_azshara_b3()
{
    new player_azshara_spirit_world();
    new aura_script<spell_azshara_fall_to_death_portal>("spell_azshara_fall_to_death_portal");
    new aura_script<spell_azshara_fall_to_death_aura>("spell_azshara_fall_to_death_aura");
    new creature_script<npc_azshara_dead_player>("npc_azshara_dead_player");
    new spell_script<spell_azshara_see_tower_portal>("spell_azshara_see_tower_portal");
    new spell_script<spell_azshara_trial_stone_hides_tower_portal>("spell_azshara_trial_stone_hides_tower_portal");
    new spell_script<spell_azshara_identity_crisis>("spell_azshara_identity_crisis");
    new aura_script<spell_azshara_bears_head_safe_fall>("spell_azshara_bears_head_safe_fall");
}

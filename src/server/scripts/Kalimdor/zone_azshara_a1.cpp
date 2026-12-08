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

// Azshara, section A1: the Orgrimmar Rear Gate and the Mountainfoot Strip Mine.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "SpellMgr.h"
#include "CreatureTextMgr.h"
#include "Player.h"
#include "Vehicle.h"
#include "GridNotifiers.h"

enum StoneCold
{
    QUEST_STONE_COLD            = 14165,

    NPC_MOUNTAINFOOT_MINER      = 35257,
    NPC_HORZAK_ZIGNIBBLE        = 35091,

    SPELL_LUGGING_A_GOBLIN      = 67032, // the carrier's aura: vehicle kit 464, a "Shapeshift Check" 83023 every 2 s
    SPELL_GOBLIN_SHATTER_CUE    = 69621, // dummy on a nearby Mountainfoot Miner (conditions), spell visual 98
    SPELL_RIDE_VEHICLE          = 46598, // Ride Vehicle Hardcoded: the miner takes seat 0 of its carrier's kit

    TEXT_MINER_OOPS             = 1,     // "Oops." (broadcast text 36768)

    MINER_SHATTER_DESPAWN_MS    = 1500,
    MINER_WATCH_MS              = 3000,  // longer than the 2 s between two Shapeshift Checks
    MINER_DELIVERY_RANGE        = 10,    // yards from Horzak, as the SmartAI row this replaces
};

// A carrier who leaves the map (portal, dungeon finder, summon) is taken out of the world with his vehicle kit before
// any aura goes, so no script sees the miner drop: it would stand where he left, stone and for ever. From the pickup on
// and at every Shapeshift Check the miner is therefore left a look at itself a little later than the next check is due:
// no longer carried and not already on its way out (delivered or shattered, both despawn it) means the carrier is gone,
// and the miner goes too.
static void WatchCarriedMiner(Creature* miner)
{
    miner->m_Events.AddLambdaEventAtOffset([miner]()
    {
        if (miner->IsInWorld() && miner->IsAlive() && !miner->GetVehicle())
            miner->DespawnOrUnsummon(MINER_SHATTER_DESPAWN_MS);
    }, MINER_WATCH_MS);
}

// The pickup: the player's click casts 67032 on the miner; effect 2 is a dummy on it. This was a SmartAI row of the miner
// (on spellhit: cast Ride Vehicle on the invoker), which also let a second player click a carried miner over to his own
// back. Now a miner that is on somebody's back cannot be picked up, the boarded miner is its carrier's at once (the
// spellclick flag goes; a respawn restores the template's npcflag) and it is watched from the first moment. A miner
// that did not board keeps its flag, and the Shapeshift Check ends a buff with nobody on the carrier's back.
// 67032 Lugging a Goblin
class spell_azshara_lugging_pickup : public SpellScript
{
    PrepareSpellScript(spell_azshara_lugging_pickup);

    SpellCastResult CheckTarget()
    {
        if (Unit* target = GetExplTargetUnit())
            if (target->GetEntry() == NPC_MOUNTAINFOOT_MINER && target->GetVehicle())
                return SPELL_FAILED_BAD_TARGETS;

        return SPELL_CAST_OK;
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Creature* miner = GetHitCreature();
        if (!miner || miner->GetEntry() != NPC_MOUNTAINFOOT_MINER || miner->GetVehicle())
            return;

        miner->CastSpell(GetCaster(), SPELL_RIDE_VEHICLE, true);
        if (!miner->GetVehicle())
            return;

        miner->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        WatchCarriedMiner(miner);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_azshara_lugging_pickup::CheckTarget);
        OnEffectHitTarget += SpellEffectFn(spell_azshara_lugging_pickup::HandleDummy, EFFECT_2, SPELL_EFFECT_DUMMY);
    }
};

// Quest 14165 Stone Cold. A stone miner rides on the player's back (kit 464 of 67032, the miner in seat 0) until he is
// set down at Horzak (the Shapeshift Check below: it takes the miner off before it removes 67032).
// Sourced (Wowhead 2010-11-23 [+50], 2014-05-13 [+1]): when the player mounts or clicks the buff off, the miner falls,
// shatters ("Oops.") and the player has to fetch another one. Before this script the miner was only set down where
// the aura ended: still stone, still clickable, never despawning.
// Ours: the form of the shatter. The player casts the client's Goblin Shatter Cue, the miner says "Oops." and is gone
// 1.5 s later; it respawns in the mine after its normal 5 minutes.
// 67032 Lugging a Goblin
class spell_azshara_lugging_a_goblin : public AuraScript
{
    PrepareAuraScript(spell_azshara_lugging_a_goblin);

    // Runs before the default handler removes the kit, so the miner is still seated.
    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* carrier = GetTarget();
        Vehicle* kit = carrier->GetVehicleKit();
        if (!kit)
            return;

        Unit* passenger = kit->GetPassenger(0);
        Creature* miner = passenger ? passenger->ToCreature() : nullptr;
        if (!miner || miner->GetEntry() != NPC_MOUNTAINFOOT_MINER)
            return;

        // Not clickable while it lies there; a respawn restores the template's npcflag.
        miner->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);

        if (carrier->IsInWorld())
        {
            if (carrier->IsAlive())
                carrier->CastSpell(miner, SPELL_GOBLIN_SHATTER_CUE, true);
            sCreatureTextMgr->SendChat(miner, TEXT_MINER_OOPS, carrier);
        }

        miner->DespawnOrUnsummon(MINER_SHATTER_DESPAWN_MS);
    }

    void Register() override
    {
        OnEffectRemove += AuraEffectRemoveFn(spell_azshara_lugging_a_goblin::HandleRemove, EFFECT_0, SPELL_AURA_SET_VEHICLE_ID, AURA_EFFECT_HANDLE_REAL);
    }
};

// 83023 Shapeshift Check: cast on the carrier every 2 s by 67032's periodic effect; a script effect nothing handled.
// 67032 cannot be cast in the forms of its SpellShapeshift row (cat, tree, travel, aquatic, bear, ghost wolf, flight) nor
// mounted, and mounting ends it by its aura interrupt flags; shifting after the pickup did not. Inferred from the
// spell's name and the cast restriction: a carrier who is in one of those forms (or mounted, or riding a vehicle) drops
// the miner, which shatters through the aura script above.
class spell_azshara_lugging_shapeshift_check : public SpellScript
{
    PrepareSpellScript(spell_azshara_lugging_shapeshift_check);

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        Unit* carrier = GetCaster();
        if (!carrier->HasAura(SPELL_LUGGING_A_GOBLIN))
            return;

        Vehicle* kit = carrier->GetVehicleKit();
        Unit* passenger = kit ? kit->GetPassenger(0) : nullptr;
        Creature* miner = passenger ? passenger->ToCreature() : nullptr;
        if (!miner || miner->GetEntry() != NPC_MOUNTAINFOOT_MINER)
        {
            // nobody on his back (the miner was freed by a Refleshification player, or the carrier came back from another
            // map): the buff has nothing to show
            carrier->RemoveAurasDueToSpell(SPELL_LUGGING_A_GOBLIN);
            return;
        }

        // (the pickup already did both; kept for a miner whose boarding finished after the pickup's own check)
        miner->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        WatchCarriedMiner(miner);

        // The delivery. It was a SmartAI row of the miner that credited "the closest player within 5 yd", looked up anew
        // for each of its three actions: every living player inside combat reach counts as distance 0 there, so with a
        // party member (or a bot) at the carrier's heels the miner vanished and the credit went to the other player or
        // to nobody, and of two carriers arriving together one lost his miner. Here each carrier's own check sets down
        // his own miner and credits him.
        if (carrier->FindNearestCreature(NPC_HORZAK_ZIGNIBBLE, float(MINER_DELIVERY_RANGE)))
        {
            miner->ExitVehicle();
            carrier->RemoveAurasDueToSpell(SPELL_LUGGING_A_GOBLIN);
            if (Player* player = carrier->ToPlayer())
                player->AreaExploredOrEventHappens(QUEST_STONE_COLD);
            miner->DespawnOrUnsummon();
            return;
        }

        bool drop = carrier->IsMounted() || carrier->GetVehicle();
        if (!drop)
        {
            ShapeshiftForm form = carrier->GetShapeshiftForm();
            SpellInfo const* lugging = sSpellMgr->GetSpellInfo(SPELL_LUGGING_A_GOBLIN);
            if (lugging && form != FORM_NONE && form <= 32 && (lugging->StancesNot & (uint32(1) << (uint32(form) - 1))))
                drop = true;
        }

        if (drop)
            carrier->RemoveAurasDueToSpell(SPELL_LUGGING_A_GOBLIN);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_azshara_lugging_shapeshift_check::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// The ways a carried miner outlived its carrier's part in the quest:
// - logout: Unit::RemoveFromWorld removes the vehicle kit before the auras go, so the aura script found no passenger and
//   the miner stayed where the player logged out (67032 is not saved);
// - abandoning Stone Cold: the player went on carrying a miner he could no longer deliver.
// - arriving on another map: the aura came along without its miner (see the Shapeshift Check).
// The abandon hook also runs when the quest is handed in; the aura is long gone then.
class player_azshara_stone_cold : public PlayerScript
{
public:
    player_azshara_stone_cold() : PlayerScript("player_azshara_stone_cold") { }

    void OnLogout(Player* player) override
    {
        player->RemoveAurasDueToSpell(SPELL_LUGGING_A_GOBLIN);
    }

    void OnMapChanged(Player* player) override
    {
        player->RemoveAurasDueToSpell(SPELL_LUGGING_A_GOBLIN);
    }

    void OnQuestAbandoned(Player* player, const Quest* quest) override
    {
        if (quest && quest->GetQuestId() == QUEST_STONE_COLD)
            player->RemoveAurasDueToSpell(SPELL_LUGGING_A_GOBLIN);
    }
};

// 66778 Reprogramming: the spellclick spell of a beaten Runaway Shredder 35111 and of a Backup Shredder 35196. Effect 0
// summons the player's own Reprogrammed Shredder; effect 1 is a dummy on the units around the caster (10 yd, limited by
// conditions to beaten runaways and Backup Shredders), and that hit despawns the used-up shredder (its SmartAI).
// Two players who beat their runaways side by side: one cast took both, and the second player's 2 s cast lost its
// target. The dummy now keeps one target: the clicked shredder, or the nearest one when the cast carries no unit target.
class spell_azshara_reprogramming : public SpellScript
{
    PrepareSpellScript(spell_azshara_reprogramming);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        if (targets.size() < 2)
            return;

        WorldObject* keep = nullptr;
        if (Unit* clicked = GetExplTargetUnit())
            if (std::find(targets.begin(), targets.end(), clicked) != targets.end())
                keep = clicked;

        if (!keep)
        {
            targets.sort(Trinity::ObjectDistanceOrderPred(GetCaster()));
            keep = targets.front();
        }

        targets.clear();
        targets.push_back(keep);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_reprogramming::FilterTargets, EFFECT_1, TARGET_UNIT_SRC_AREA_ENTRY);
    }
};

enum ShredderKit
{
    QUEST_RUNAWAY_SHREDDER      = 14129,
    QUEST_THE_CAPTAINS_LOGS     = 14134,
    QUEST_UP_A_TREE             = 14135,
    QUEST_DEFEND_THE_GATES      = 14146,
    QUEST_ARBORCIDE             = 14155,

    NPC_REPROGRAMMED_SHREDDER   = 35129,

    TEXT_SHREDDER_BLADES        = 0,     // "Shredder Blades Activated." (broadcast text 35398)
    TEXT_SHREDDER_GRENADES      = 1,     // "Grenade Launcher Armed." (35416)
    TEXT_SHREDDER_RESERVES      = 2,     // "Emergency Power Reserves Online." (35443)
    TEXT_SHREDDER_NONE          = 255,

    SHREDDER_BAR_DELAY_MS       = 100,
};

// The Reprogrammed Shredder's buttons are handed out quest by quest (conditions of source type 21 on 35129: Gather
// Lumber for 14134, Buzzsaw and Fling Blade from 14135, Grenade Launcher from 14146, Recharge for 14155), and the chain
// is played without leaving the seat: each quest is handed in from the log and the next one accepted from its popup.
// The core reads those conditions only when the bar is sent, which is on boarding (Player::VehicleSpellInitialize), so a
// pilot who accepted Up a Tree in the seat had no Buzzsaw until he got out and reprogrammed another shredder.
// The bar is sent again whenever one of the five quests is accepted, rewarded or abandoned by a player seated in a
// Reprogrammed Shredder, a moment later so that the new quest status is in place; the shredder then tells its pilot
// what came online (the three texts exist as broadcast texts; that the shredder whispers them is ours).
// Sourced (Wowhead 14155 2011-11-18): handing in Arborcide takes the shredder away.
class player_azshara_shredder_bar : public PlayerScript
{
public:
    player_azshara_shredder_bar() : PlayerScript("player_azshara_shredder_bar") { }

    void OnQuestAdded(Player* player, const Quest* quest) override
    {
        if (!quest)
            return;

        switch (quest->GetQuestId())
        {
            case QUEST_UP_A_TREE:        Refresh(player, quest, TEXT_SHREDDER_BLADES);   break;
            case QUEST_DEFEND_THE_GATES: Refresh(player, quest, TEXT_SHREDDER_GRENADES); break;
            case QUEST_ARBORCIDE:        Refresh(player, quest, TEXT_SHREDDER_RESERVES); break;
            default:                     Refresh(player, quest, TEXT_SHREDDER_NONE);     break;
        }
    }

    void OnQuestRewarded(Player* player, const Quest* quest) override
    {
        Refresh(player, quest, TEXT_SHREDDER_NONE, quest && quest->GetQuestId() == QUEST_ARBORCIDE);
    }

    void OnQuestAbandoned(Player* player, const Quest* quest) override
    {
        Refresh(player, quest, TEXT_SHREDDER_NONE);
    }

private:
    static void Refresh(Player* player, const Quest* quest, uint8 text, bool leave = false)
    {
        if (!quest)
            return;

        switch (quest->GetQuestId())
        {
            case QUEST_RUNAWAY_SHREDDER:
            case QUEST_THE_CAPTAINS_LOGS:
            case QUEST_UP_A_TREE:
            case QUEST_DEFEND_THE_GATES:
            case QUEST_ARBORCIDE:
                break;
            default:
                return;
        }

        // not on a vehicle, or on another one: nothing to do (VehicleSpellInitialize itself returns without a vehicle)
        Creature* shredder = player->GetVehicleCreatureBase();
        if (!shredder || shredder->GetEntry() != NPC_REPROGRAMMED_SHREDDER)
            return;

        ObjectGuid shredderGuid = shredder->GetGUID();
        player->m_Events.AddLambdaEventAtOffset([player, shredderGuid, text, leave]()
        {
            if (!player->IsInWorld())
                return;

            Creature* seat = player->GetVehicleCreatureBase();
            if (!seat || seat->GetGUID() != shredderGuid)
                return;

            if (leave)
            {
                // its SmartAI removes the emptied shredder
                player->ExitVehicle();
                return;
            }

            player->VehicleSpellInitialize();
            if (text != TEXT_SHREDDER_NONE)
                sCreatureTextMgr->SendChat(seat, text, player);
        }, SHREDDER_BAR_DELAY_MS);
    }
};

// 67362 Refleshification (item 49038 The Refleshifier, quest 14194): the spell takes any unit. It is refused on anything
// but a Mountainfoot Miner ("invalid target" instead of a channel that does nothing), and on a miner that rides on a
// Stone Cold player's back: that one was turned to flesh there, credited to the Refleshification player and despawned,
// and its carrier lost his load without a word (ours; no source describes the two quests meeting on one miner).
class spell_azshara_refleshification : public SpellScript
{
    PrepareSpellScript(spell_azshara_refleshification);

    SpellCastResult CheckTarget()
    {
        Unit* target = GetExplTargetUnit();
        if (!target || target->GetEntry() != NPC_MOUNTAINFOOT_MINER || target->GetVehicle())
            return SPELL_FAILED_BAD_TARGETS;

        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_azshara_refleshification::CheckTarget);
    }
};

// 66993 Quest Phase - Victory Aura: cast by the dead Talrendis Ancient 35198 on the players around who have Arborcide
// unfinished (conditions). Effect 1 is their kill credit; effect 0 is an aura of one hour (detect invisibility, for a
// phase the DBC planned and this core builds from quest state), which is taken off again: nothing here uses it.
class spell_azshara_victory_aura : public SpellScript
{
    PrepareSpellScript(spell_azshara_victory_aura);

    void RemoveAura()
    {
        if (Unit* target = GetHitUnit())
            target->RemoveAurasDueToSpell(GetSpellInfo()->Id);
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_azshara_victory_aura::RemoveAura);
    }
};

enum KalecCrossing
{
    QUEST_FRIENDS_COME_IN_ALL_COLORS = 14130,
    SPELL_KALEC_WATER_WALKING        = 93395, // cast by Kalec 35867 on the player who accepts the quest (SmartAI)
};

// Quest 14130 Friends Come In All Colors: Kalec's five minutes of Water Walking belong to the errand. Abandoning the
// quest ends them (ours; retaking it gives them again, Wowhead 2010-11-23 reply).
class player_azshara_kalec_crossing : public PlayerScript
{
public:
    player_azshara_kalec_crossing() : PlayerScript("player_azshara_kalec_crossing") { }

    void OnQuestAbandoned(Player* player, const Quest* quest) override
    {
        if (!quest || quest->GetQuestId() != QUEST_FRIENDS_COME_IN_ALL_COLORS)
            return;

        // This hook also runs when the quest is handed in: Player::RewardQuest calls RemoveActiveQuest before it puts the
        // quest into the rewarded set, so the two cannot be told apart here. A moment later they can: handed in at Ergll
        // the buff stays for the way back (no source ends it there); only a quest that is really gone takes it along.
        player->m_Events.AddLambdaEventAtOffset([player]()
        {
            if (player->IsInWorld() && !player->IsQuestRewarded(QUEST_FRIENDS_COME_IN_ALL_COLORS)
                && player->GetQuestStatus(QUEST_FRIENDS_COME_IN_ALL_COLORS) == QUEST_STATUS_NONE)
                player->RemoveAurasDueToSpell(SPELL_KALEC_WATER_WALKING);
        }, 100);
    }
};

void AddSC_azshara_a1()
{
    new player_azshara_kalec_crossing();
    new spell_script<spell_azshara_victory_aura>("spell_azshara_victory_aura");
    new spell_script<spell_azshara_refleshification>("spell_azshara_refleshification");
    new player_azshara_shredder_bar();
    new spell_script<spell_azshara_reprogramming>("spell_azshara_reprogramming");
    new aura_script<spell_azshara_lugging_a_goblin>("spell_azshara_lugging_a_goblin");
    new spell_script<spell_azshara_lugging_pickup>("spell_azshara_lugging_pickup");
    new spell_script<spell_azshara_lugging_shapeshift_check>("spell_azshara_lugging_shapeshift_check");
    new player_azshara_stone_cold();
}

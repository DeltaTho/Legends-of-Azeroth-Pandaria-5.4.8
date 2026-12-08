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

/*
 * Stranglethorn Vale, outdoor Zul'Gurub (map 0, area 19): the end of the Zanzil chain.
 *
 *   26553 / 26812 High Priestess Jeklik   areatrigger 6066 (the strip across the approach to Jeklik's terrace)
 *   26555 / 26814 High Priest Venoxis     areatrigger 6069 (the archway into Venoxis's courtyard)
 *
 * Research: internal notes E1.md (event briefs B1 and B2, with the [pass 2] crowd-control rule and the
 * rope ladder seats), plan.md "S6"; this coder's report is internal notes S6.md (state walks, what is
 * ours). Neither TDB nor TCPP has these events; mop had the actors as static sniff copies (deleted with this script).
 *
 * What the player sees (sources in the dossier; ours marked):
 * - Jeklik: walking west through 6066 with the quest, Jeklik's body (lying, half health) and Zanzil appear. Zanzil heals her
 *   (80856, a single cast every few seconds, never while he is stunned, polymorphed, asleep or fleeing). "High Priestess
 *   Jeklik is nearly healed!" above 80 %. He fights whoever hits him (or hits the body next to him) with Lightning Bolt and,
 *   at about a third of his health, says he needs a break, leaves Zanzil's Elixir, teleports and drags the body through the
 *   air to another spot, back at full health. Killing the body anywhere (in the air too) bursts it and credits everyone on
 *   the quest within 60 yd or on its threat list; Zanzil says his two lines and runs into the portal. A fully healed body
 *   yells "I LIVE!" and the event ends (ours: it is gone 5 s later; the player walks back through the trigger).
 * - Venoxis: walking south through the arch with the quest, Venoxis (lying, half health) and Zanzil appear ("Here comes
 *   Zanzil!" and his taunt). Zanzil throws his elixir at the courtyard snakes (they become Spirits of Venoxis that crawl to
 *   Venoxis and heal him 5 %); with no snake in reach he throws it at the floor and the spirit rises there (ours, G1b: the
 *   snakes come from another section's spawns). At 1 hp Zanzil vanishes, leaves an elixir and comes back elsewhere. When
 *   Venoxis reaches 1 hp or full health, Zanzil gives up / gloats, the Shade of the Hexxer walks in and talks, Zanzil leaves
 *   ("Yes, Jin'do."), the Shade grips everyone on the quest (stun + quest credit), then casts Jin'do's Rage (12 s); a balloon
 *   (Horde) or biplane (Alliance) flies in with a rope ladder; clicking it lifts the player out and home. Not rescued: the
 *   Rage kills (the quest is already complete). Ours: Grasp, Rage and the rescue reach only players on the quest.
 *
 * The encounters belong to the map, not to a player (archetypes "Summons"): the body is a map summon that owns the rest and
 * ends the event when no quester is near for 30 s.
 */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "SpellInfo.h"
#include "ObjectAccessor.h"
#include "ObjectMgr.h"
#include "Player.h"
#include "TemporarySummon.h"
#include "ThreatManager.h"
#include "Vehicle.h"
#include "MotionMaster.h"
#include "Map.h"
#include "GameObject.h"
#include "GossipDef.h"
#include <algorithm>
#include <cmath>
#include <vector>

enum ZanzilChain
{
    // Quests
    QUEST_TROLL_HOLE_H              = 26552,
    QUEST_TROLL_HOLE_A              = 26811,
    QUEST_JEKLIK_H                  = 26553,
    QUEST_JEKLIK_A                  = 26812,
    QUEST_PLUNGING_H                = 26554,
    QUEST_PLUNGING_A                = 26813,
    QUEST_VENOXIS_H                 = 26555,
    QUEST_VENOXIS_A                 = 26814,

    // Creatures
    NPC_JEKLIK                      = 43257,
    NPC_ZANZIL_JEKLIK               = 43255,
    NPC_VENOXIS                     = 43323,
    NPC_ZANZIL_VENOXIS              = 43322,
    NPC_SPIRIT_OF_VENOXIS           = 43839,
    NPC_SHADE_OF_THE_HEXXER         = 43332,
    NPC_TOUR_BALLOON                = 43335,   // Horde rescue, VehicleId 957, rope ladder 43334 in seat 2, rider in seat 0
    NPC_EXPLORERS_BIPLANE           = 44156,   // Alliance rescue, VehicleId 1015, rope ladder 44157 in seat 2, rider in seat 0
    NPC_TROLL_HOLE_CREDIT           = 43253,
    NPC_PLUNGING_CREDIT             = 43321,
    NPC_MOCCASIN                    = 4953,
    NPC_SNAKE                       = 2914,
    NPC_ADDER                       = 3300,

    GO_ZANZILS_ELIXIR               = 204400,  // 81073: heals and restores 261, one charge

    // Spells
    SPELL_ZANZILS_ELIXIR_JEKLIK     = 80856,   // on Jeklik (condition 13 -> 43257), 1 s cast; its 8 s HoT is suppressed (below)
    SPELL_JEKLIK_HEALING_VISUAL     = 80838,
    SPELL_JEKLIK_AOE_CREDIT         = 80841,   // KILL_CREDIT2 43257 to the players within 60 yd
    SPELL_JEKLIK_TROLL_EXPLOSION    = 80844,
    SPELL_JEKLIK_BONE               = 80845,
    SPELL_JEKLIK_MEAT               = 80846,
    SPELL_JEKLIK_BLOODY_MEAT        = 80847,
    SPELL_VOODOO_MOVE               = 81944,   // dummy visual the body wears while it is moved
    SPELL_LIGHTNING_BOLT            = 9532,
    SPELL_ZANZILS_ELIXIR_VENOXIS    = 80924,   // 1.5 s throw: SCRIPT_EFFECT on the snake + summon 43839 at it
    SPELL_SPIRIT_HEAL               = 83849,   // HEAL_PCT 5, 5 s cast
    SPELL_SUMMON_HEXXER             = 80961,   // DEST_DB (-11994.1,-1663.6), 120 s
    SPELL_JINDOS_GRASP              = 81011,   // stun 45 s + KILL_CREDIT 43323 (conditions 13: players on the quest)
    SPELL_JINDOS_RAGE               = 81002,   // 599,999 shadow, 12 s cast (conditions 13: players on the quest)
    SPELL_FORCECAST_RESCUE          = 80960,   // players on the quest cast 80956
    SPELL_SUMMON_BALLOON            = 82605,
    SPELL_SUMMON_PLANE              = 82606,
    SPELL_TELEPORT_OUT_H            = 80955,   // DEST_DB by Chabal
    SPELL_TELEPORT_OUT_A            = 82607,   // DEST_DB by Maywiki
    SPELL_JINDOS_TELEPORT           = 81012,   // Zanzil to the Shade, DEST_DB (-11998.2,-1687.3)

    // Texts
    TEXT_ZJ_ENGAGE                  = 0,       // 43255: BT 43300
    TEXT_ZJ_LOW_HEALTH              = 1,       // BT 43321 / 43292
    TEXT_ZJ_TELEPORT_EMOTE          = 2,       // BT 43409 (boss emote)
    TEXT_ZJ_JEKLIK_DESTROYED        = 3,       // BT 43304
    TEXT_ZJ_ESCAPE                  = 4,       // BT 43305
    TEXT_JEKLIK_NEARLY_HEALED       = 0,       // 43257: BT 43297 (boss whisper to each quester)
    TEXT_JEKLIK_I_LIVE              = 1,       // BT 43303 (yell)
    TEXT_ZV_TAUNT                   = 0,       // 43322: BT 43320
    TEXT_ZV_HERE_COMES_ZANZIL       = 1,       // BT 43322 (boss emote)
    TEXT_ZV_FAILURE                 = 2,       // BT 43324
    TEXT_ZV_WINNER                  = 3,       // BT 43323
    TEXT_ZV_LOW_HEALTH              = 4,       // BT 43321 / 43292
    TEXT_ZV_TELEPORT_EMOTE          = 5,       // BT 43409 (boss emote)
    TEXT_ZV_YES_JINDO               = 6,       // BT 43384
    TEXT_VENOXIS_NEARLY_HEALED      = 0,       // 43323: BT 43315 (boss whisper to each quester)
    TEXT_SHADE_WHATS_GOING_ON       = 0,       // 43332: BT 43382 (yell)
    TEXT_SHADE_FINISH_VENOXIS       = 1,       // BT 43383 (yell)
    TEXT_SHADE_INTERFERED           = 2,       // BT 43385
    TEXT_SHADE_HAKKAR               = 3,       // BT 43386
    TEXT_SHADE_JEKLIK               = 4,       // BT 43387
    TEXT_SHADE_PREPARE_TO_DIE       = 5,       // BT 43388 (yell)
    TEXT_PILOT_LOOK_RIGHT           = 0,       // 43335: BT 43389 / 44156: BT 44446 (personal)
    TEXT_PILOT_GRAB_LADDER          = 1,       // 43335: BT 43390 / 44156: BT 44447 (personal)

    // AI actions and data
    ACTION_JEKLIK_DEAD              = 1,
    ACTION_JEKLIK_HEALED            = 2,
    ACTION_MOVE_BODY                = 3,       // spot index first via SetData(DATA_BODY_SPOT)
    ACTION_VENOXIS_FAILED           = 4,
    ACTION_VENOXIS_WON              = 5,
    ACTION_JINDO_CALLS              = 6,
    ACTION_SHADE_DONE               = 7,
    ACTION_RESET_NOW                = 8,
    DATA_ENCOUNTER_STATE            = 1,
    DATA_BODY_SPOT                  = 2,

    POINT_BODY_LANDED               = 1,
    POINT_ESCAPE                    = 2,
    POINT_SPIRIT_VENOXIS            = 3,
    POINT_SHADE_STAGE               = 4,
    POINT_VEHICLE_HOVER             = 5,
    POINT_VEHICLE_LIFT              = 6,
};

enum ZanzilChainEvents
{
    EVENT_CHECK_QUESTERS            = 1,
    EVENT_DESPAWN_ENCOUNTER,
    EVENT_HEAL_JEKLIK,
    EVENT_LIGHTNING_BOLT,
    EVENT_REENGAGE,
    EVENT_ESCAPE,
    EVENT_DESPAWN_SELF,
    EVENT_THROW_ELIXIR,
    EVENT_SUMMON_SHADE,
    EVENT_JINDO_TELEPORT,
    EVENT_SPIRIT_TICK,
    EVENT_SHADE_STEP,
    EVENT_SHADE_STAGE_TIMEOUT,
    EVENT_VEHICLE_FOLLOW,
    EVENT_VEHICLE_LINE_2,
    EVENT_VEHICLE_LIFT,
    EVENT_VEHICLE_TELEPORT_OUT,
    EVENT_VEHICLE_OWNER_CHECK,
};

enum ZanzilEncounterState
{
    STATE_FIGHT                     = 0,
    STATE_OUTCOME                   = 1,       // Jeklik: dead or healed; Venoxis: the Shade's scene
    STATE_FINISHED                  = 2,       // Venoxis: after Jin'do's Rage
};

namespace
{

// Tuning, all ours (pending user question Q6 for the heal pace and Jeklik's spot heights).
uint32 const QuesterCheckMs             = 5000;
uint32 const EmptyResetMs               = 30000;    // no quester near for 30 s -> the event ends ("run back ... they respawn")
float  const JeklikQuesterRange         = 80.0f;    // from the body, wherever Zanzil has moved it
float  const VenoxisQuesterRange        = 70.0f;    // from Venoxis's bed
uint32 const JeklikHealIntervalMs       = 4500;     // 80856 every 4.5 s (1 s cast) ...
float  const JeklikHealPctPerCast       = 2.5f;     // ... +2.5 %: half to full in about 90 s of uncontrolled healing
uint32 const CrowdControlRetryMs        = 1000;
uint32 const NearlyHealedCooldownMs     = 10000;
uint32 const ReengageMs                 = 10000;    // "reappears elsewhere about 10 s later" (26553 2010-12-28 [+8])
float  const ZanzilJeklikVanishPct      = 35.0f;    // "at about 600 hp" of 1,776 (26553 2010-12-28 [+8])
float  const DefendBodyRange            = 10.0f;    // hitting the body next to Zanzil makes him attack
float  const JeklikCreditRange          = 60.0f;    // 80841's radius
uint32 const ElixirDespawnSec           = 60;
uint32 const ThrowIntervalMinMs         = 7000;     // one spirit every 7-9 s: 5 % each, ~90 s from half to full
uint32 const ThrowIntervalMaxMs         = 9000;
float  const ThrowRange                 = 40.0f;    // 80924's range
uint32 const MaxLiveSpirits             = 8;
uint32 const SpiritDurationMs           = 40000;    // 80924's duration
float  const SpiritHealRange            = 8.0f;
uint32 const SpiritGiveUpMs             = 25000;    // a spirit that cannot reach him heals from where it stands (<= 38 yd)
uint32 const ShadeScenePauseMs          = 3000;
uint32 const AfterRageResetMs           = 30000;
float  const VehicleSpeedRate           = 2.0f;     // 14 yd/s: arrives about half way through the 12 s cast, lines at ~6 / ~8.5 s
uint32 const VehicleLiftMs              = 300;      // after boarding
uint32 const VehicleTeleportMs          = 1500;     // after boarding: home before the Rage lands (W-1)

Position const JeklikSpots[] =                       // Wowhead pins (+-5 yd), z from the terrain; [0] = mop's sniff spawn
{
    { -12219.6f, -1464.74f, 131.773f, 4.59022f },
    { -12219.3f, -1429.7f,  130.6f,   0.0f },
    { -12241.2f, -1413.3f,  130.6f,   0.0f },
    { -12279.5f, -1413.3f,  130.6f,   0.0f },
    { -12279.5f, -1454.3f,  130.6f,   0.0f },
    { -12252.1f, -1462.5f,  130.6f,   0.0f },
};
uint8 const JeklikSpotCount = 6;
Position const ZanzilJeklikStart     = { -12219.5f, -1456.24f, 130.684f, 4.72984f };   // mop's sniff spawn
Position const JeklikTerraceCentre   = { -12248.5f, -1439.6f,  130.6f,   0.0f };
Position const JeklikPortalSpot      = { -12229.8f, -1450.73f, 130.879f, 5.93412f };   // Zanzil's Portal 204386 (184113)

Position const VenoxisBed            = { -12028.5f, -1705.92f, 41.9784f, 5.21853f };   // mop's sniff spawn
Position const ZanzilVenoxisStart    = { -12024.2f, -1708.68f, 39.3985f, 2.11185f };   // mop's sniff spawn
Position const ZanzilVenoxisSpots[] =
{
    { -12027.6f, -1708.1f, 39.3f, 2.1f },             // 80934 Zanzil Teleport 01 (TDB spell_target_position)
    { -11994.3f, -1717.3f, 32.3f, 2.6f },             // 80936 Zanzil Teleport 03 (TDB)
    { -11975.0f, -1690.0f, 32.4f, 3.1f },             // ours (mop's sniff spirit spots, on the floor)
    { -12013.0f, -1672.0f, 32.5f, 5.2f },
    { -12033.9f, -1692.0f, 39.4f, 5.0f },
};
uint8 const ZanzilVenoxisSpotCount = 5;
Position const SpiritFallbackSpots[] =               // mop's sniff spirit / elixir spots in the courtyard (ours as rise points)
{
    { -11992.2f, -1688.96f, 32.4617f, 0.0f },
    { -11974.8f, -1689.91f, 32.3813f, 0.0f },
    { -11997.0f, -1718.54f, 32.4432f, 0.0f },
    { -12013.3f, -1671.78f, 32.4919f, 0.0f },
    { -12007.1f, -1691.74f, 32.4086f, 0.0f },
};
uint8 const SpiritFallbackSpotCount = 5;
Position const ShadeStage            = { -12001.5f, -1685.6f, 32.3f, 3.9f };          // courtyard centre (AT 6114): ours

uint32 const SnakeEntries[] = { NPC_MOCCASIN, NPC_SNAKE, NPC_ADDER };

// The encounter bodies; map 0 has one instance, so one of each.
ObjectGuid JeklikBodyGuid;
ObjectGuid VenoxisBodyGuid;

bool IsZanzilCrowdControlled(Unit const* unit)
{
    return unit->HasUnitState(UNIT_STATE_CONTROLLED) || unit->HasBreakableByDamageCrowdControlAura();
}

bool HasQuestIncomplete(Player const* player, uint32 horde, uint32 alliance)
{
    return player->GetQuestStatus(horde) == QUEST_STATUS_INCOMPLETE || player->GetQuestStatus(alliance) == QUEST_STATUS_INCOMPLETE;
}

// The stranded quests come back the way the log push gave them: added, start item given, details shown. CanTakeQuest checks
// the previous quest and the faction, so the caller can simply try both factions' ids.
bool OfferChainQuest(Player* player, uint32 questId)
{
    Quest const* quest = sObjectMgr->GetQuestTemplate(questId);
    if (!quest || player->GetQuestStatus(questId) != QUEST_STATUS_NONE || player->GetQuestRewardStatus(questId))
        return false;
    if (!player->CanTakeQuest(quest, false) || !player->CanAddQuest(quest, true))
        return false;

    player->AddQuestAndCheckCompletion(quest, player);
    player->PlayerTalkClass->SendQuestGiverQuestDetails(quest, player->GetGUID(), true, false);
    return true;
}

// Ours: a player who reaches the far side of a portal without its quest (abandoned, or sent by Chabal / Maywiki) gets the
// portal quest back, credited, so the chain does not end there.
void RepairPortalQuest(Player* player, uint32 portalH, uint32 portalA, uint32 credit)
{
    for (uint32 questId : { portalH, portalA })
    {
        if (player->GetQuestStatus(questId) != QUEST_STATUS_INCOMPLETE)
            OfferChainQuest(player, questId);
        if (player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE)
            player->KilledMonsterCredit(credit);
    }
}

template<typename F>
void ForEachPlayerNear(WorldObject const* source, Position const& centre, float range, F func)
{
    Map::PlayerList const& players = source->GetMap()->GetPlayers();
    for (Map::PlayerList::const_iterator itr = players.begin(); itr != players.end(); ++itr)
        if (Player* player = itr->GetSource())
            if (player->IsInWorld() && player->GetDistance(centre) <= range)
                func(player);
}

bool AnyQuesterNear(WorldObject const* source, Position const& centre, float range, uint32 horde, uint32 alliance, bool countComplete)
{
    bool found = false;
    ForEachPlayerNear(source, centre, range, [&](Player* player)
    {
        if (!player->IsAlive())
            return;
        if (HasQuestIncomplete(player, horde, alliance))
            found = true;
        else if (countComplete && (player->GetQuestStatus(horde) == QUEST_STATUS_COMPLETE || player->GetQuestStatus(alliance) == QUEST_STATUS_COMPLETE))
            found = true;
    });
    return found;
}

float GroundZ(WorldObject const* source, float x, float y, float fallbackZ)
{
    float z = source->GetMapHeight(x, y, fallbackZ + 5.0f, true, 15.0f);
    return (z > INVALID_HEIGHT && std::fabs(z - fallbackZ) < 10.0f) ? z : fallbackZ;
}

// Zanzil stands 6 yd from the body's spot, towards the middle of the terrace, facing it (ours).
Position ZanzilSpotNearBody(WorldObject const* source, Position const& body)
{
    float dx = JeklikTerraceCentre.GetPositionX() - body.GetPositionX();
    float dy = JeklikTerraceCentre.GetPositionY() - body.GetPositionY();
    float len = std::sqrt(dx * dx + dy * dy);
    if (len < 0.1f)
        len = 1.0f;
    float x = body.GetPositionX() + dx / len * 6.0f;
    float y = body.GetPositionY() + dy / len * 6.0f;
    float o = Position::NormalizeOrientation(std::atan2(body.GetPositionY() - y, body.GetPositionX() - x));
    return { x, y, GroundZ(source, x, y, body.GetPositionZ()), o };
}

Player* AttackerPlayer(Unit* attacker)
{
    return attacker ? attacker->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
}
} // namespace

// ---------------------------------------------------------------------------------------------------------------------------
// Zanzil the Outcast, shared by both events: heals or throws on a timer that skips while he is crowd-controlled, fights
// whoever attacks him, and at a health threshold vanishes (says so, leaves an elixir, teleports to the next spot, full
// health, ignores everyone for 10 s, then goes back for whoever hit him). Never aggressive on sight, calls no help.
// ---------------------------------------------------------------------------------------------------------------------------
struct npc_zg_zanzil_base : public ScriptedAI
{
    npc_zg_zanzil_base(Creature* creature) : ScriptedAI(creature), _summons(creature) { }

    void Reset() override
    {
        if (!_stopped && !_vanished)
            me->SetReactState(REACT_DEFENSIVE);
        me->SetNoCallAssistance(true);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }

    void AttackStart(Unit* who) override
    {
        if (_stopped || _vanished)
            return;
        ScriptedAI::AttackStart(who);
    }

    void JustEngagedWith(Unit* who) override
    {
        me->SetNoCallAssistance(true);
        _events.ScheduleEvent(EVENT_LIGHTNING_BOLT, Milliseconds(urand(2000, 4000)));
        OnEngage(who);
    }

    void JustSummoned(Creature* summon) override { _summons.Summon(summon); }
    void SummonedCreatureDespawn(Creature* summon) override { _summons.Despawn(summon); }

    void DamageTaken(Unit* attacker, uint32& damage) override
    {
        if (_stopped)
        {
            damage = 0;
            return;
        }

        if (Player* player = AttackerPlayer(attacker))
            _lastAttacker = player->GetGUID();

        // The vanish needs damage. It never kills him; it waits (at 1 hp at least) while he is crowd-controlled and runs on
        // the next update, outside the damage code.
        if (!_pendingVanish && (_vanished || !me->HealthBelowPctDamaged(int32(VanishPct()), damage)) && damage < me->GetHealth())
            return;
        if (damage >= me->GetHealth())
            damage = me->GetHealth() - 1;
        if (!_vanished)
            _pendingVanish = true;
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        if (_pendingVanish && !_stopped && !IsZanzilCrowdControlled(me))
            Vanish();

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_LIGHTNING_BOLT:
                    if (!_stopped && !_vanished && me->GetVictim())
                    {
                        if (IsZanzilCrowdControlled(me) || me->HasUnitState(UNIT_STATE_CASTING))
                        {
                            _events.ScheduleEvent(EVENT_LIGHTNING_BOLT, Milliseconds(CrowdControlRetryMs));
                            break;
                        }
                        DoCastVictim(SPELL_LIGHTNING_BOLT);
                        _events.ScheduleEvent(EVENT_LIGHTNING_BOLT, Milliseconds(urand(3000, 5000)));
                    }
                    break;
                case EVENT_REENGAGE:
                    _vanished = false;
                    if (_stopped)
                        break;
                    // He "appears again" (26553 2010-12-28 [+8]) at his new spot and only now moves the body (26812 2011-06-05)
                    me->SetVisible(true);
                    me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_NOT_SELECTABLE);
                    OnVanished();
                    me->SetReactState(REACT_DEFENSIVE);
                    if (Player* player = ObjectAccessor::GetPlayer(*me, _lastAttacker))
                        if (player->IsAlive() && me->IsWithinDist(player, 40.0f) && me->IsValidAttackTarget(player))
                            AttackStart(player);
                    break;
                case EVENT_DESPAWN_SELF:
                    _summons.DespawnAll();
                    me->DespawnOrUnsummon();
                    return;
                default:
                    HandleEvent(eventId);
                    break;
            }
        }

        if (_stopped || _vanished || !UpdateVictim())
            return;
        DoMeleeAttackIfReady();
    }

protected:
    virtual float VanishPct() const = 0;
    virtual uint8 LowHealthText() const = 0;
    virtual uint8 TeleportEmoteText() const = 0;
    virtual Position NextSpot() = 0;
    virtual void OnEngage(Unit* /*who*/) { }
    virtual void OnVanished() { }
    virtual void HandleEvent(uint32 /*eventId*/) { }

    void Stop()
    {
        _stopped = true;
        _pendingVanish = false;
        _events.Reset();
        me->InterruptNonMeleeSpells(true);
        me->AttackStop();
        me->CombatStop(true);
        me->GetThreatManager().ClearAllThreat();
        me->SetReactState(REACT_PASSIVE);
        me->SetVisible(true);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
    }

    // "once he is at 600 health he ... will disappear ... you will have about 10 seconds to attack Jeklik before Zanzil appears
    // again" (26553 2010-12-28 [+8]): hidden, untouchable and doing nothing (no heal, no throw) for ReengageMs
    void Vanish()
    {
        _pendingVanish = false;
        _vanished = true;
        Talk(LowHealthText());
        Talk(TeleportEmoteText());
        me->SummonGameObject(GO_ZANZILS_ELIXIR, me->GetPositionX(), me->GetPositionY(), me->GetPositionZ(), me->GetOrientation(), { }, ElixirDespawnSec);

        me->InterruptNonMeleeSpells(true);
        me->AttackStop();
        me->CombatStop(true);
        me->GetThreatManager().ClearAllThreat();
        me->SetReactState(REACT_PASSIVE);
        _events.CancelEvent(EVENT_LIGHTNING_BOLT);

        Position spot = NextSpot();
        me->GetMotionMaster()->Clear();
        me->NearTeleportTo(spot.GetPositionX(), spot.GetPositionY(), spot.GetPositionZ(), spot.GetOrientation());
        me->SetHomePosition(spot);
        me->SetFullHealth();
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_NOT_SELECTABLE);
        me->SetVisible(false);
        _events.ScheduleEvent(EVENT_REENGAGE, Milliseconds(ReengageMs));
    }

    EventMap _events;
    SummonList _summons;
    ObjectGuid _lastAttacker;
    bool _stopped = false;
    bool _vanished = false;
    bool _pendingVanish = false;
};

// 43255 Zanzil the Outcast at Jeklik's terrace (summoned by the body).
struct npc_zg_zanzil_jeklik : public npc_zg_zanzil_base
{
    npc_zg_zanzil_jeklik(Creature* creature) : npc_zg_zanzil_base(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _body = summoner->GetGUID();
        me->SetReactState(REACT_DEFENSIVE);
        _events.ScheduleEvent(EVENT_HEAL_JEKLIK, Milliseconds(2000));
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_JEKLIK_DEAD:
                if (_stopped)
                    return;
                Stop();
                me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                Talk(TEXT_ZJ_JEKLIK_DESTROYED);
                _events.ScheduleEvent(EVENT_ESCAPE, Milliseconds(2500));
                break;
            case ACTION_JEKLIK_HEALED:
                Stop();
                break;
            default:
                break;
        }
    }

protected:
    float VanishPct() const override { return ZanzilJeklikVanishPct; }
    uint8 LowHealthText() const override { return TEXT_ZJ_LOW_HEALTH; }
    uint8 TeleportEmoteText() const override { return TEXT_ZJ_TELEPORT_EMOTE; }

    void OnEngage(Unit* /*who*/) override
    {
        if (_greeted)
            return;
        _greeted = true;
        Talk(TEXT_ZJ_ENGAGE);
    }

    // Round robin over the body's spots after the first; the body is dragged to the spot in front of him (80854's design)
    Position NextSpot() override
    {
        _bodySpot = uint8(_bodySpot % (JeklikSpotCount - 1) + 1);
        return ZanzilSpotNearBody(me, JeklikSpots[_bodySpot]);
    }

    void OnVanished() override
    {
        if (Creature* body = ObjectAccessor::GetCreature(*me, _body))
            if (body->IsAlive() && body->IsAIEnabled)
            {
                body->AI()->SetData(DATA_BODY_SPOT, _bodySpot);
                body->AI()->DoAction(ACTION_MOVE_BODY);
            }
    }

    void HandleEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_HEAL_JEKLIK:
            {
                if (_stopped)
                    break;
                // [pass 2] a crowd-controlled Zanzil heals nothing; the timer re-arms without casting
                if (IsZanzilCrowdControlled(me) || me->HasUnitState(UNIT_STATE_CASTING) || _pendingVanish || _vanished)
                {
                    _events.ScheduleEvent(EVENT_HEAL_JEKLIK, Milliseconds(CrowdControlRetryMs));
                    break;
                }
                Creature* body = ObjectAccessor::GetCreature(*me, _body);
                if (body && body->IsAlive() && me->IsWithinDist(body, 18.0f))
                {
                    me->SetFacingToObject(body);
                    me->CastSpell(me, SPELL_ZANZILS_ELIXIR_JEKLIK, false);
                }
                _events.ScheduleEvent(EVENT_HEAL_JEKLIK, Milliseconds(JeklikHealIntervalMs));
                break;
            }
            case EVENT_ESCAPE:
                Talk(TEXT_ZJ_ESCAPE);
                me->SetWalk(false);
                me->GetMotionMaster()->Clear();
                me->GetMotionMaster()->MovePoint(POINT_ESCAPE, JeklikPortalSpot);
                _events.ScheduleEvent(EVENT_DESPAWN_SELF, Milliseconds(5000));
                break;
            default:
                break;
        }
    }

private:
    ObjectGuid _body;
    uint8 _bodySpot = 0;
    bool _greeted = false;
};

// 43257 High Priestess Jeklik: the body, summoned by the map at 6066. Never moves on its own, never fights, does not
// regenerate; owns Zanzil and the event's end.
struct npc_zg_jeklik_body : public ScriptedAI
{
    npc_zg_jeklik_body(Creature* creature) : ScriptedAI(creature), _summons(creature) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->setRegeneratingHealth(false);
        ScriptedAI::InitializeAI();
    }

    void Reset() override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }

    // Passive and never evades: no walk home, no reset to full health, the template's Dead Visual stays
    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        if (!me->IsAlive())
            return;
        me->CombatStop(true);
        me->GetThreatManager().ClearAllThreat();
    }

    void JustSummoned(Creature* summon) override { _summons.Summon(summon); }
    void SummonedCreatureDespawn(Creature* summon) override { _summons.Despawn(summon); }

    uint32 GetData(uint32 type) const override { return type == DATA_ENCOUNTER_STATE ? uint32(_state) : 0; }

    void SetData(uint32 type, uint32 value) override
    {
        if (type == DATA_BODY_SPOT && value < JeklikSpotCount)
            _nextSpot = uint8(value);
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_MOVE_BODY && _state == STATE_FIGHT && me->IsAlive())
        {
            // "When Zanzil is hit he moves the body: it flies through the air to another spot" (26553 2010-12-04 [+4]);
            // ours: an arc (MoveJump) for 80854's pull. Credit works in the air (the retail bug is not kept).
            Position const& spot = JeklikSpots[_nextSpot];
            me->CastSpell(me, SPELL_VOODOO_MOVE, true);
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MoveJump(spot, 20.0f, 12.0f, POINT_BODY_LANDED);
            me->SetHomePosition(spot);
        }
        else if (action == ACTION_RESET_NOW)
            EndEncounter();
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == EFFECT_MOTION_TYPE && id == POINT_BODY_LANDED)
            me->RemoveAurasDueToSpell(SPELL_VOODOO_MOVE);
    }

    void DamageTaken(Unit* attacker, uint32& /*damage*/) override
    {
        if (_state != STATE_FIGHT)
            return;
        // "he will attack you ... if you hit the body" next to him; from range he just stands there (26553 / 26812 comments)
        Player* player = AttackerPlayer(attacker);
        Creature* zanzil = ObjectAccessor::GetCreature(*me, _zanzil);
        if (player && zanzil && zanzil->IsAlive() && !zanzil->IsInCombat() && zanzil->IsAIEnabled
            && zanzil->IsWithinDist(attacker, DefendBodyRange))
            zanzil->AI()->AttackStart(attacker);
    }

    void SpellHit(Unit* /*caster*/, SpellInfo const* spell) override
    {
        if (spell->Id != SPELL_ZANZILS_ELIXIR_JEKLIK || _state != STATE_FIGHT || !me->IsAlive())
            return;

        if (!me->HasAura(SPELL_JEKLIK_HEALING_VISUAL))
            me->CastSpell(me, SPELL_JEKLIK_HEALING_VISUAL, true);
        uint32 heal = std::max<uint32>(1, uint32(me->GetMaxHealth() * JeklikHealPctPerCast / 100.0f));
        me->ModifyHealth(int32(heal));
    }

    void JustDied(Unit* /*killer*/) override
    {
        _state = STATE_OUTCOME;
        me->RemoveAurasDueToSpell(SPELL_JEKLIK_HEALING_VISUAL);
        // "the body flew apart" (26812 2013-03-01 [+3]): the burst and the gibs, then the area credit (80841, 60 yd)
        me->CastSpell(me, SPELL_JEKLIK_TROLL_EXPLOSION, true);
        me->CastSpell(me, SPELL_JEKLIK_BONE, true);
        me->CastSpell(me, SPELL_JEKLIK_MEAT, true);
        me->CastSpell(me, SPELL_JEKLIK_BLOODY_MEAT, true);
        me->CastSpell(me, SPELL_JEKLIK_AOE_CREDIT, true);
        // Ours: the same credit by hand to the questers within 60 yd and to every quester on her threat list (pets, ranged)
        std::vector<ObjectGuid> threat;
        for (ThreatReference const* ref : me->GetThreatManager().GetUnsortedThreatList())
            if (Player* player = AttackerPlayer(ref->GetVictim()))
                threat.push_back(player->GetGUID());
        ForEachPlayerNear(me, me->GetPosition(), 500.0f, [&](Player* player)
        {
            bool onThreat = std::find(threat.begin(), threat.end(), player->GetGUID()) != threat.end();
            if ((onThreat || player->GetDistance(me) <= JeklikCreditRange) && HasQuestIncomplete(player, QUEST_JEKLIK_H, QUEST_JEKLIK_A))
                player->KilledMonsterCredit(NPC_JEKLIK);
        });

        if (Creature* zanzil = ObjectAccessor::GetCreature(*me, _zanzil))
            if (zanzil->IsAIEnabled)
                zanzil->AI()->DoAction(ACTION_JEKLIK_DEAD);   // he leaves by himself after his lines
        me->DespawnOrUnsummon(2500);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_started)
            Start();

        _nearlyHealedCooldown = _nearlyHealedCooldown > diff ? _nearlyHealedCooldown - diff : 0;
        if (_state == STATE_FIGHT)
            CheckHealth();

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CHECK_QUESTERS:
                    if (AnyQuesterNear(me, me->GetPosition(), JeklikQuesterRange, QUEST_JEKLIK_H, QUEST_JEKLIK_A, false))
                        _emptyMs = 0;
                    else if ((_emptyMs += QuesterCheckMs) >= EmptyResetMs)
                    {
                        EndEncounter();
                        return;
                    }
                    _events.ScheduleEvent(EVENT_CHECK_QUESTERS, Milliseconds(QuesterCheckMs));
                    break;
                case EVENT_DESPAWN_ENCOUNTER:
                    EndEncounter();
                    return;
                default:
                    break;
            }
        }
    }

private:
    void Start()
    {
        _started = true;
        me->SetReactState(REACT_PASSIVE);
        me->setRegeneratingHealth(false);
        me->SetHealth(me->CountPctFromMaxHealth(50));   // "already at half health" (26812 2012-09-12 [+7])
        if (Creature* zanzil = me->SummonCreature(NPC_ZANZIL_JEKLIK, ZanzilJeklikStart, TEMPSUMMON_MANUAL_DESPAWN))
            _zanzil = zanzil->GetGUID();
        _events.ScheduleEvent(EVENT_CHECK_QUESTERS, Milliseconds(QuesterCheckMs));
    }

    void CheckHealth()
    {
        if (me->GetHealth() >= me->GetMaxHealth())
        {
            // Fail state "I LIVE!" (BT 43303; 26812 2013-03-24 [+1]). Ours: the event ends 5 s later instead of a stuck body
            _state = STATE_OUTCOME;
            me->RemoveAurasDueToSpell(SPELL_JEKLIK_HEALING_VISUAL);
            Talk(TEXT_JEKLIK_I_LIVE);
            if (Creature* zanzil = ObjectAccessor::GetCreature(*me, _zanzil))
                if (zanzil->IsAIEnabled)
                    zanzil->AI()->DoAction(ACTION_JEKLIK_HEALED);
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
            me->CombatStop(true);
            _events.ScheduleEvent(EVENT_DESPAWN_ENCOUNTER, Milliseconds(5000));
            return;
        }

        if (!_nearlyHealedCooldown && me->HealthAbovePct(80))
        {
            _nearlyHealedCooldown = NearlyHealedCooldownMs;
            ForEachPlayerNear(me, me->GetPosition(), JeklikQuesterRange, [&](Player* player)
            {
                if (HasQuestIncomplete(player, QUEST_JEKLIK_H, QUEST_JEKLIK_A))
                    Talk(TEXT_JEKLIK_NEARLY_HEALED, player);
            });
        }
    }

    void EndEncounter()
    {
        _summons.DespawnAll();
        me->DespawnOrUnsummon();
    }

    EventMap _events;
    SummonList _summons;
    ObjectGuid _zanzil;
    ZanzilEncounterState _state = STATE_FIGHT;
    uint32 _emptyMs = 0;
    uint32 _nearlyHealedCooldown = 0;
    uint8 _nextSpot = 0;
    bool _started = false;
};
// 43322 Zanzil the Outcast at Venoxis's courtyard (summoned by the body).
struct npc_zg_zanzil_venoxis : public npc_zg_zanzil_base
{
    npc_zg_zanzil_venoxis(Creature* creature) : npc_zg_zanzil_base(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_DEFENSIVE);
        Talk(TEXT_ZV_HERE_COMES_ZANZIL);
        Talk(TEXT_ZV_TAUNT);
        _events.ScheduleEvent(EVENT_THROW_ELIXIR, Milliseconds(3000));
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_VENOXIS_FAILED:
            case ACTION_VENOXIS_WON:
                if (_stopped)
                    return;
                Stop();
                _summons.DespawnEntry(NPC_SPIRIT_OF_VENOXIS);
                Talk(action == ACTION_VENOXIS_FAILED ? TEXT_ZV_FAILURE : TEXT_ZV_WINNER);
                break;
            case ACTION_JINDO_CALLS:
                Talk(TEXT_ZV_YES_JINDO);
                _events.ScheduleEvent(EVENT_JINDO_TELEPORT, Milliseconds(1500));
                break;
            case ACTION_RESET_NOW:
                _summons.DespawnAll();
                me->DespawnOrUnsummon();
                break;
            default:
                break;
        }
    }

protected:
    float VanishPct() const override { return 0.0f; }   // "at 1 hp he vanishes" (wiki; 26555 2010-11-29 [+8])
    uint8 LowHealthText() const override { return TEXT_ZV_LOW_HEALTH; }
    uint8 TeleportEmoteText() const override { return TEXT_ZV_TELEPORT_EMOTE; }

    Position NextSpot() override
    {
        _spot = uint8((_spot + 1) % ZanzilVenoxisSpotCount);
        return ZanzilVenoxisSpots[_spot];
    }

    void HandleEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_THROW_ELIXIR:
                if (_stopped)
                    break;
                // [pass 2] a crowd-controlled Zanzil throws nothing; spirits already crawling still heal
                if (IsZanzilCrowdControlled(me) || me->HasUnitState(UNIT_STATE_CASTING) || _pendingVanish || _vanished)
                {
                    _events.ScheduleEvent(EVENT_THROW_ELIXIR, Milliseconds(CrowdControlRetryMs));
                    break;
                }
                Throw();
                _events.ScheduleEvent(EVENT_THROW_ELIXIR, Milliseconds(urand(ThrowIntervalMinMs, ThrowIntervalMaxMs)));
                break;
            case EVENT_JINDO_TELEPORT:
                me->CastSpell(me, SPELL_JINDOS_TELEPORT, true);
                _events.ScheduleEvent(EVENT_DESPAWN_SELF, Milliseconds(2000));
                break;
            default:
                break;
        }
    }

private:
    void Throw()
    {
        uint32 live = 0;
        for (ObjectGuid const& guid : _summons)
            if (Creature* spirit = ObjectAccessor::GetCreature(*me, guid))
                if (spirit->IsAlive() && spirit->GetEntry() == NPC_SPIRIT_OF_VENOXIS)
                    ++live;
        if (live >= MaxLiveSpirits)
            return;

        // "Zanzil throws potions at the snakes; they become Spirits of Venoxis" (26814 2013-03-03 [+29])
        Creature* snake = nullptr;
        for (uint32 entry : SnakeEntries)
        {
            std::list<Creature*> found;
            me->GetCreatureListWithEntryInGrid(found, entry, ThrowRange);
            for (Creature* candidate : found)
                if (candidate->IsAlive() && me->IsWithinLOSInMap(candidate)
                    && (!snake || me->GetDistance(candidate) < me->GetDistance(snake)))
                    snake = candidate;
        }
        if (snake)
        {
            me->SetFacingToObject(snake);
            me->CastSpell(snake, SPELL_ZANZILS_ELIXIR_VENOXIS, false);   // spell_zg_zanzils_elixir_venoxis takes the snake
            return;
        }

        // G1b fallback (ours): no snake in reach (the courtyard snakes are another section's spawns; killed, or not there):
        // he throws at the courtyard floor and the spirit rises there.
        Position const& spot = SpiritFallbackSpots[urand(0, SpiritFallbackSpotCount - 1)];
        float x = spot.GetPositionX() + frand(-2.0f, 2.0f);
        float y = spot.GetPositionY() + frand(-2.0f, 2.0f);
        Position rise = { x, y, GroundZ(me, x, y, spot.GetPositionZ()), 0.0f };
        me->SetFacingTo(Position::NormalizeOrientation(std::atan2(y - me->GetPositionY(), x - me->GetPositionX())));
        me->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK_THROWN);
        me->SummonCreature(NPC_SPIRIT_OF_VENOXIS, rise, TEMPSUMMON_TIMED_DESPAWN, Milliseconds(SpiritDurationMs));
    }

    uint8 _spot = 0;
};

// 43839 Spirit of Venoxis: crawls to Venoxis, casts Heal (5 %) on him and is gone. Never fights back; players kill them
// (222 hp, "AoE kills them", 26555 2011-04-17).
struct npc_zg_spirit_of_venoxis : public ScriptedAI
{
    npc_zg_spirit_of_venoxis(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
        ScriptedAI::InitializeAI();
    }

    void Reset() override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        me->CombatStop(true);
        me->GetThreatManager().ClearAllThreat();
    }

    void SpellHitTarget(Unit* target, SpellInfo const* spell) override
    {
        if (spell->Id == SPELL_SPIRIT_HEAL && target->GetEntry() == NPC_VENOXIS)
        {
            _healed = true;
            me->DespawnOrUnsummon(500);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_started)
        {
            _started = true;
            me->SetReactState(REACT_PASSIVE);
            me->SetWalk(true);
            _events.ScheduleEvent(EVENT_SPIRIT_TICK, Milliseconds(500));
        }

        _events.Update(diff);
        _aliveMs += diff;
        if (_events.ExecuteEvent() != EVENT_SPIRIT_TICK || _healed)
            return;
        _events.ScheduleEvent(EVENT_SPIRIT_TICK, Milliseconds(1000));

        Creature* venoxis = ObjectAccessor::GetCreature(*me, VenoxisBodyGuid);
        if (!venoxis || !venoxis->IsAlive())
        {
            me->DespawnOrUnsummon();
            return;
        }
        if (me->HasUnitState(UNIT_STATE_CASTING) || IsZanzilCrowdControlled(me))
            return;

        float dist = me->GetDistance(venoxis);
        if (dist <= SpiritHealRange || (_aliveMs >= SpiritGiveUpMs && dist <= 38.0f && me->IsWithinLOSInMap(venoxis)))
        {
            me->StopMoving();
            me->GetMotionMaster()->Clear();
            me->SetFacingToObject(venoxis);
            me->CastSpell(venoxis, SPELL_SPIRIT_HEAL, false);
            return;
        }
        if (me->GetMotionMaster()->GetCurrentMovementGeneratorType() != POINT_MOTION_TYPE)
        {
            float angle = venoxis->GetAngle(me);
            float x = venoxis->GetPositionX() + std::cos(angle) * 4.0f;
            float y = venoxis->GetPositionY() + std::sin(angle) * 4.0f;
            me->GetMotionMaster()->MovePoint(POINT_SPIRIT_VENOXIS, x, y, venoxis->GetPositionZ());
        }
    }

private:
    EventMap _events;
    uint32 _aliveMs = 0;
    bool _started = false;
    bool _healed = false;
};

// 43323 High Priest Venoxis: the body, summoned by the map at 6069. Passive, attackable, never below 1 hp, does not
// regenerate; owns Zanzil, the Shade and the event's end.
struct npc_zg_venoxis_body : public ScriptedAI
{
    npc_zg_venoxis_body(Creature* creature) : ScriptedAI(creature), _summons(creature) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->setRegeneratingHealth(false);
        ScriptedAI::InitializeAI();
    }

    void Reset() override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        if (!me->IsAlive())
            return;
        me->CombatStop(true);
        me->GetThreatManager().ClearAllThreat();
    }

    void JustSummoned(Creature* summon) override { _summons.Summon(summon); }
    void SummonedCreatureDespawn(Creature* summon) override { _summons.Despawn(summon); }

    uint32 GetData(uint32 type) const override { return type == DATA_ENCOUNTER_STATE ? uint32(_state) : 0; }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_SHADE_DONE:
                _state = STATE_FINISHED;
                _events.ScheduleEvent(EVENT_DESPAWN_ENCOUNTER, Milliseconds(AfterRageResetMs));
                break;
            case ACTION_RESET_NOW:
                EndEncounter();
                break;
            default:
                break;
        }
    }

    // "minimum health (1 hp) directly triggers the role-play" (26814 2013-03-03 [+29])
    void DamageTaken(Unit* attacker, uint32& damage) override
    {
        // "Zanzil's job is to heal Venoxis to full, while halfheartedly burning you down" (26814 2013-03-03 [+29]): he turns on
        // whoever attacks Venoxis (ours: within 40 yd of him)
        if (_state == STATE_FIGHT && AttackerPlayer(attacker))
            for (ObjectGuid const& guid : _summons)
                if (Creature* zanzil = ObjectAccessor::GetCreature(*me, guid))
                    if (zanzil->GetEntry() == NPC_ZANZIL_VENOXIS && zanzil->IsAlive() && !zanzil->IsInCombat() && zanzil->IsAIEnabled
                        && zanzil->IsWithinDist(attacker, 40.0f))
                        zanzil->AI()->AttackStart(attacker);

        if (damage < me->GetHealth())
            return;
        damage = me->GetHealth() > 1 ? me->GetHealth() - 1 : 0;
        if (_state == STATE_FIGHT)
            _pendingFailure = true;
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_started)
            Start();

        _nearlyHealedCooldown = _nearlyHealedCooldown > diff ? _nearlyHealedCooldown - diff : 0;
        if (_state == STATE_FIGHT)
        {
            if (_pendingFailure)
                Outcome(true);
            else if (me->GetHealth() >= me->GetMaxHealth())
                Outcome(false);
            else if (!_nearlyHealedCooldown && me->HealthAbovePct(80))
            {
                _nearlyHealedCooldown = NearlyHealedCooldownMs;
                ForEachPlayerNear(me, me->GetPosition(), VenoxisQuesterRange, [&](Player* player)
                {
                    if (HasQuestIncomplete(player, QUEST_VENOXIS_H, QUEST_VENOXIS_A))
                        Talk(TEXT_VENOXIS_NEARLY_HEALED, player);
                });
            }
        }

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CHECK_QUESTERS:
                    if (AnyQuesterNear(me, VenoxisBed, VenoxisQuesterRange, QUEST_VENOXIS_H, QUEST_VENOXIS_A, _state != STATE_FIGHT))
                        _emptyMs = 0;
                    else if ((_emptyMs += QuesterCheckMs) >= EmptyResetMs)
                    {
                        EndEncounter();
                        return;
                    }
                    _events.ScheduleEvent(EVENT_CHECK_QUESTERS, Milliseconds(QuesterCheckMs));
                    break;
                case EVENT_SUMMON_SHADE:
                    me->CastSpell(me, SPELL_SUMMON_HEXXER, true);
                    break;
                case EVENT_DESPAWN_ENCOUNTER:
                    EndEncounter();
                    return;
                default:
                    break;
            }
        }
    }

private:
    void Start()
    {
        _started = true;
        me->SetReactState(REACT_PASSIVE);
        me->setRegeneratingHealth(false);
        me->SetHealth(me->CountPctFromMaxHealth(50));   // ours, by analogy with Jeklik's body
        me->SummonCreature(NPC_ZANZIL_VENOXIS, ZanzilVenoxisStart, TEMPSUMMON_MANUAL_DESPAWN);
        _events.ScheduleEvent(EVENT_CHECK_QUESTERS, Milliseconds(QuesterCheckMs));
    }

    // Either outcome completes the quest (26555 2010-11-25 [+9]; 26814 2013-06-06 [+2]): the Shade's Grasp credits it
    void Outcome(bool failure)
    {
        _state = STATE_OUTCOME;
        _pendingFailure = false;
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
        me->CombatStop(true);
        me->GetThreatManager().ClearAllThreat();
        for (ObjectGuid const& guid : _summons)
            if (Creature* summon = ObjectAccessor::GetCreature(*me, guid))
                if (summon->GetEntry() == NPC_ZANZIL_VENOXIS && summon->IsAIEnabled)
                    summon->AI()->DoAction(failure ? ACTION_VENOXIS_FAILED : ACTION_VENOXIS_WON);
        _events.ScheduleEvent(EVENT_SUMMON_SHADE, Milliseconds(2000));
    }

    void EndEncounter()
    {
        std::vector<Creature*> zanzils;
        for (ObjectGuid const& guid : _summons)
            if (Creature* summon = ObjectAccessor::GetCreature(*me, guid))
                if (summon->GetEntry() == NPC_ZANZIL_VENOXIS && summon->IsAIEnabled)
                    zanzils.push_back(summon);
        for (Creature* zanzil : zanzils)
            zanzil->AI()->DoAction(ACTION_RESET_NOW);   // he takes his spirits with him
        _summons.DespawnAll();
        me->DespawnOrUnsummon();
    }

    EventMap _events;
    SummonList _summons;
    ZanzilEncounterState _state = STATE_FIGHT;
    uint32 _emptyMs = 0;
    uint32 _nearlyHealedCooldown = 0;
    bool _started = false;
    bool _pendingFailure = false;
};

// 43332 Shade of the Hexxer (Venoxis): summoned by 80961 at the arch, walks into the courtyard and runs the scene. Never
// fights (IMMUNE_TO_PC from the template, passive, never in combat: an engaged creature would drop the flag).
struct npc_zg_shade_of_the_hexxer_venoxis : public ScriptedAI
{
    npc_zg_shade_of_the_hexxer_venoxis(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
        ScriptedAI::InitializeAI();
    }

    void Reset() override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void IsSummonedBy(Unit* summoner) override
    {
        _venoxis = summoner->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
        Talk(TEXT_SHADE_WHATS_GOING_ON);
        // Ours: he walks to the middle of the courtyard, so Jin'do's Rage (40 yd) reaches the bed and the whole courtyard
        me->SetWalk(true);
        me->GetMotionMaster()->MovePoint(POINT_SHADE_STAGE, ShadeStage);
        _events.ScheduleEvent(EVENT_SHADE_STAGE_TIMEOUT, Milliseconds(12000));
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == POINT_MOTION_TYPE && id == POINT_SHADE_STAGE && !_step)
            BeginScene();
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SHADE_STAGE_TIMEOUT:
                    if (!_step)
                        BeginScene();
                    break;
                case EVENT_SHADE_STEP:
                    NextStep();
                    break;
                default:
                    break;
            }
        }
    }

private:
    void BeginScene()
    {
        _step = 1;
        me->SetFacingTo(ShadeStage.GetOrientation());
        NextStep();
    }

    // Wowhead npc 43332 quotes / wiki: "Zanzil! Finish with Venoxis ..." / "Yes, Jin'do." / "And you. You've interfered ..."
    // / Grasp / "Hakkar grows impatient ..." / "You may have slain Jeklik ..." / "Prepare to die!" + Jin'do's Rage
    void NextStep()
    {
        uint32 next = ShadeScenePauseMs;
        switch (_step++)
        {
            case 1:
                Talk(TEXT_SHADE_FINISH_VENOXIS);
                if (Creature* zanzil = me->FindNearestCreature(NPC_ZANZIL_VENOXIS, 100.0f))
                    if (zanzil->IsAIEnabled)
                        zanzil->AI()->DoAction(ACTION_JINDO_CALLS);
                break;
            case 2:
                Talk(TEXT_SHADE_INTERFERED);
                break;
            case 3:
                Grasp();
                next = 2000;
                break;
            case 4:
                Talk(TEXT_SHADE_HAKKAR);
                break;
            case 5:
                Talk(TEXT_SHADE_JEKLIK);
                break;
            case 6:
                Talk(TEXT_SHADE_PREPARE_TO_DIE);
                me->CastSpell(me, SPELL_FORCECAST_RESCUE, true);   // the balloon / biplane sets off as the cast begins
                me->CastSpell(me, SPELL_JINDOS_RAGE, false);
                next = 13000;
                break;
            case 7:
                if (Creature* venoxis = ObjectAccessor::GetCreature(*me, _venoxis))
                    if (venoxis->IsAIEnabled)
                        venoxis->AI()->DoAction(ACTION_SHADE_DONE);
                return;
            default:
                return;
        }
        _events.ScheduleEvent(EVENT_SHADE_STEP, Milliseconds(next));
    }

    // "quest complete at that moment" (26814 [+29]): 81011 credits and stuns the players on the quest (conditions 13).
    // Ours: the same credit by hand to every quester within its 100 yd, in case the spell misses one (line of sight).
    void Grasp()
    {
        me->CastSpell(me, SPELL_JINDOS_GRASP, true);
        ForEachPlayerNear(me, me->GetPosition(), 100.0f, [&](Player* player)
        {
            if (player->IsAlive() && HasQuestIncomplete(player, QUEST_VENOXIS_H, QUEST_VENOXIS_A))
                player->KilledMonsterCredit(NPC_VENOXIS);
        });
    }

    EventMap _events;
    ObjectGuid _venoxis;
    uint8 _step = 0;
};
// 43335 Hardwrench Tour Balloon (Horde) / 44156 Explorers' League Biplane (Alliance): the player's private rescue vehicle
// (82605 / 82606, SummonProperties 492 personal). It flies from its summon point to above the player so that the rope ladder
// (accessory, seat 2) hangs beside him; the pilot's two lines go to him alone. A click on the ladder (80949 / 82609) seats
// him in seat 0 below the vehicle and removes the stun; the vehicle rises and 80955 / 82607 sends him home (the teleport
// takes him off). A rider is no target of Jin'do's Rage (conditions 13 on the ladder aura). Ours: the hover point, the rise and the timings; where the ladder hangs depends on the models (least sure).
struct npc_zg_rescue_vehicle : public ScriptedAI
{
    npc_zg_rescue_vehicle(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }
    void JustAppeared() override { }

    void IsSummonedBy(Unit* summoner) override
    {
        _owner = summoner->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        if (TempSummon* summon = me->ToTempSummon())
            summon->SetCanFollowOwner(false);
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->SetSpeed(MOVE_FLIGHT, VehicleSpeedRate, true);
        me->SetSpeed(MOVE_RUN, VehicleSpeedRate, true);
        FlyToOwner();
        _events.ScheduleEvent(EVENT_VEHICLE_FOLLOW, Milliseconds(2000));
        _events.ScheduleEvent(EVENT_VEHICLE_OWNER_CHECK, Milliseconds(2000));
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE || id != POINT_VEHICLE_HOVER || _arrived || !_rider.IsEmpty())
            return;
        _arrived = true;
        me->SetFacingTo(_facing);
        if (!_spoke)
        {
            _spoke = true;
            if (Player* owner = ObjectAccessor::GetPlayer(*me, _owner))
                Talk(TEXT_PILOT_LOOK_RIGHT, owner);
            _events.ScheduleEvent(EVENT_VEHICLE_LINE_2, Milliseconds(2500));
        }
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        Player* player = passenger->ToPlayer();
        if (!player)
            return;
        if (apply)
        {
            _rider = player->GetGUID();
            player->RemoveAurasDueToSpell(SPELL_JINDOS_GRASP);   // as the ladder's 80949 / 82609 effect 2 does
            _events.CancelEvent(EVENT_VEHICLE_FOLLOW);
            _events.ScheduleEvent(EVENT_VEHICLE_LIFT, Milliseconds(VehicleLiftMs));
            _events.ScheduleEvent(EVENT_VEHICLE_TELEPORT_OUT, Milliseconds(VehicleTeleportMs));
        }
        else if (player->GetGUID() == _rider)
            me->DespawnOrUnsummon(1000);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_VEHICLE_FOLLOW:
                    // A player who is not stunned may move: the ladder follows him until he takes it
                    if (Player* owner = ObjectAccessor::GetPlayer(*me, _owner))
                        if (_rider.IsEmpty() && owner->GetDistance2d(_ownerPos.GetPositionX(), _ownerPos.GetPositionY()) > 3.0f)
                        {
                            _arrived = false;
                            FlyToOwner();
                        }
                    _events.ScheduleEvent(EVENT_VEHICLE_FOLLOW, Milliseconds(2000));
                    break;
                case EVENT_VEHICLE_LINE_2:
                    if (Player* owner = ObjectAccessor::GetPlayer(*me, _owner))
                        Talk(TEXT_PILOT_GRAB_LADDER, owner);
                    break;
                case EVENT_VEHICLE_LIFT:
                    me->GetMotionMaster()->Clear();
                    me->GetMotionMaster()->MovePoint(POINT_VEHICLE_LIFT, me->GetPositionX(), me->GetPositionY(), me->GetPositionZ() + 25.0f, false);
                    break;
                case EVENT_VEHICLE_TELEPORT_OUT:
                    if (Player* rider = ObjectAccessor::GetPlayer(*me, _rider))
                        if (rider->GetVehicleBase() == me)
                            rider->CastSpell(rider, rider->GetTeam() == HORDE ? SPELL_TELEPORT_OUT_H : SPELL_TELEPORT_OUT_A, true);
                    me->DespawnOrUnsummon(2000);
                    break;
                case EVENT_VEHICLE_OWNER_CHECK:
                {
                    if (!_rider.IsEmpty())
                        break;
                    Player* owner = ObjectAccessor::GetPlayer(*me, _owner);
                    if (!owner || !owner->IsAlive() || !me->IsWithinDist(owner, 150.0f))
                    {
                        // The player died (Jin'do's Rage), left or logged out: the vehicle flies off
                        _events.CancelEvent(EVENT_VEHICLE_FOLLOW);
                        me->GetMotionMaster()->Clear();
                        me->GetMotionMaster()->MovePoint(POINT_VEHICLE_LIFT, me->GetPositionX(), me->GetPositionY(), me->GetPositionZ() + 30.0f, false);
                        me->DespawnOrUnsummon(3000);
                        break;
                    }
                    _events.ScheduleEvent(EVENT_VEHICLE_OWNER_CHECK, Milliseconds(2000));
                    break;
                }
                default:
                    break;
            }
        }
    }

private:
    void FlyToOwner()
    {
        Player* owner = ObjectAccessor::GetPlayer(*me, _owner);
        if (!owner)
            return;
        _ownerPos = owner->GetPosition();

        // Ladder seat 2: VehicleSeat 8191 (balloon) offset (-9, 0, -19), 8338 (biplane) (-2, -5.5, -14). The vehicle stands so
        // that the seat is about 1 yd above the player's feet, facing the way it flew in.
        bool balloon = me->GetEntry() == NPC_TOUR_BALLOON;
        float ox = balloon ? -9.0f : -2.0f;
        float oy = balloon ? 0.0f : -5.5f;
        float oz = balloon ? -19.0f : -14.0f;
        _facing = Position::NormalizeOrientation(std::atan2(_ownerPos.GetPositionY() - me->GetPositionY(), _ownerPos.GetPositionX() - me->GetPositionX()));
        float c = std::cos(_facing);
        float s = std::sin(_facing);
        float x = _ownerPos.GetPositionX() - (ox * c - oy * s);
        float y = _ownerPos.GetPositionY() - (ox * s + oy * c);
        float z = _ownerPos.GetPositionZ() - oz + 1.0f;
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(POINT_VEHICLE_HOVER, x, y, z, false);
    }

    EventMap _events;
    ObjectGuid _owner;
    ObjectGuid _rider;
    Position _ownerPos;
    float _facing = 0.0f;
    bool _arrived = false;
    bool _spoke = false;
};

// The events start for a quester at the triggers or, if he gets the quest after crossing (log hand-in of the portal quest,
// a re-added quest), the moment it is added while he is already inside (ours).
void StartJeklik(Player* player)
{
    if (Creature* body = ObjectAccessor::GetCreature(*player, JeklikBodyGuid))
        if (body->IsInWorld())
            return;   // running (the newcomer shares it) or ending (it starts again once it is gone)

    if (TempSummon* body = player->GetMap()->SummonCreature(NPC_JEKLIK, JeklikSpots[0]))
    {
        body->SetTempSummonType(TEMPSUMMON_MANUAL_DESPAWN);
        JeklikBodyGuid = body->GetGUID();
    }
}

void StartVenoxis(Player* player)
{
    if (Creature* body = ObjectAccessor::GetCreature(*player, VenoxisBodyGuid))
    {
        if (body->IsInWorld() && body->IsAIEnabled && body->AI()->GetData(DATA_ENCOUNTER_STATE) != STATE_FINISHED)
            return;   // running: the newcomer shares it
        if (body->IsAIEnabled)
            body->AI()->DoAction(ACTION_RESET_NOW);
    }

    if (TempSummon* body = player->GetMap()->SummonCreature(NPC_VENOXIS, VenoxisBed))
    {
        body->SetTempSummonType(TEMPSUMMON_MANUAL_DESPAWN);
        VenoxisBodyGuid = body->GetGUID();
    }
}

class player_zg_zanzil_chain : public PlayerScript
{
public:
    player_zg_zanzil_chain() : PlayerScript("player_zg_zanzil_chain") { }

    void OnQuestAdded(Player* player, Quest const* quest) override
    {
        if (player->GetMapId() != 0 || !player->IsAlive())
            return;
        switch (quest->GetQuestId())
        {
            case QUEST_JEKLIK_H:
            case QUEST_JEKLIK_A:
                if (player->GetDistance(JeklikSpots[0]) <= 58.0f)   // west of the 6066 strip, on the terrace
                    StartJeklik(player);
                break;
            case QUEST_VENOXIS_H:
            case QUEST_VENOXIS_A:
                if (player->GetDistance(VenoxisBed) <= 55.0f)       // south of the 6069 arch, in the courtyard
                    StartVenoxis(player);
                break;
            default:
                break;
        }
    }
};

// 6066: the strip across the approach to Jeklik's terrace (box 20.5 x 66.6 x 30).
class at_zg_jeklik_ramp : public AreaTriggerScript
{
public:
    at_zg_jeklik_ramp() : AreaTriggerScript("at_zg_jeklik_ramp") { }

    bool OnTrigger(Player* player, AreaTriggerEntry const* /*trigger*/) override
    {
        if (!player->IsAlive())
            return false;

        RepairPortalQuest(player, QUEST_TROLL_HOLE_H, QUEST_TROLL_HOLE_A, NPC_TROLL_HOLE_CREDIT);

        // "Once you're inside again the quest will appear" (26553 2010-12-01 reply [+4])
        if (!HasQuestIncomplete(player, QUEST_JEKLIK_H, QUEST_JEKLIK_A)
            && !OfferChainQuest(player, QUEST_JEKLIK_H) && !OfferChainQuest(player, QUEST_JEKLIK_A))
            return false;

        StartJeklik(player);
        return false;
    }
};

// 6069: the archway into Venoxis's courtyard (thin box 13.3 x 1.8 x 10). Flying over the walls starts nothing (26814
// 2011-04-30 [+74]); walking out and back in restarts a finished event (26555 2010-12-05 [+13]).
class at_zg_venoxis_arch : public AreaTriggerScript
{
public:
    at_zg_venoxis_arch() : AreaTriggerScript("at_zg_venoxis_arch") { }

    bool OnTrigger(Player* player, AreaTriggerEntry const* /*trigger*/) override
    {
        if (!player->IsAlive())
            return false;

        RepairPortalQuest(player, QUEST_PLUNGING_H, QUEST_PLUNGING_A, NPC_PLUNGING_CREDIT);

        if (!HasQuestIncomplete(player, QUEST_VENOXIS_H, QUEST_VENOXIS_A)
            && !OfferChainQuest(player, QUEST_VENOXIS_H) && !OfferChainQuest(player, QUEST_VENOXIS_A))
            return false;

        StartVenoxis(player);
        return false;
    }
};

// 80856 Zanzil's Elixir (Jeklik): its periodic heal (10 hp a second for 8 s) is not ticked. The heal is the body's scripted
// 2.5 % per cast, so a crowd-controlled Zanzil stops healing at once ([pass 2] rule: never a HoT on Jeklik).
class spell_zg_zanzils_elixir_jeklik : public AuraScript
{
    PrepareAuraScript(spell_zg_zanzils_elixir_jeklik);

    void PreventTick(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();
    }

    void Register() override
    {
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_zg_zanzils_elixir_jeklik::PreventTick, EFFECT_0, SPELL_AURA_PERIODIC_HEAL);
    }
};

// 80924 Zanzil's Elixir (Venoxis): effect 0 (SCRIPT_EFFECT) takes the snake it hits; effect 1 summons the spirit at its spot.
// The snake respawns on its own timer.
class spell_zg_zanzils_elixir_venoxis : public SpellScript
{
    PrepareSpellScript(spell_zg_zanzils_elixir_venoxis);

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        Creature* target = GetHitCreature();
        if (!target)
            return;
        for (uint32 entry : SnakeEntries)
            if (target->GetEntry() == entry)
            {
                target->DespawnOrUnsummon(100);
                return;
            }
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_zg_zanzils_elixir_venoxis::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 80956 Summon Rescue Vehicle: two dummies carry 82605 (balloon) and 82606 (biplane); the player's team picks one.
class spell_zg_summon_rescue_vehicle : public SpellScript
{
    PrepareSpellScript(spell_zg_summon_rescue_vehicle);

    void HandleDummy(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        Player* player = GetHitUnit() ? GetHitUnit()->ToPlayer() : nullptr;
        if (!player)
            return;
        bool horde = player->GetTeam() == HORDE;
        if ((effIndex == EFFECT_0) == horde)
            player->CastSpell(player, horde ? SPELL_SUMMON_BALLOON : SPELL_SUMMON_PLANE, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_zg_summon_rescue_vehicle::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
        OnEffectHitTarget += SpellEffectFn(spell_zg_summon_rescue_vehicle::HandleDummy, EFFECT_1, SPELL_EFFECT_DUMMY);
    }
};

// 80949 / 82609 (the rope ladders' spellclick): CONTROL_VEHICLE on a nearby rescue vehicle (condition 13 picks the entry).
// Several questers' private vehicles can hang close together: take the clicker's own if there is one.
class spell_zg_rope_ladder : public SpellScript
{
    PrepareSpellScript(spell_zg_rope_ladder);

    void SelectOwnVehicle(WorldObject*& target)
    {
        Unit* caster = GetCaster();
        if (!caster)
            return;
        std::list<Creature*> vehicles;
        caster->GetCreatureListWithEntryInGrid(vehicles, NPC_TOUR_BALLOON, 150.0f);
        caster->GetCreatureListWithEntryInGridAppend(vehicles, NPC_EXPLORERS_BIPLANE, 150.0f);
        for (Creature* vehicle : vehicles)
            if (vehicle->IsAlive() && vehicle->GetPrivateObjectOwner() == caster->GetGUID() && vehicle->GetVehicleKit())
            {
                target = vehicle;
                return;
            }
    }

    void Register() override
    {
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_zg_rope_ladder::SelectOwnVehicle, EFFECT_0, TARGET_UNIT_NEARBY_ENTRY);
    }
};

void AddSC_stranglethorn_zanzil()
{
    new creature_script<npc_zg_jeklik_body>("npc_zg_jeklik_body");
    new creature_script<npc_zg_zanzil_jeklik>("npc_zg_zanzil_jeklik");
    new creature_script<npc_zg_venoxis_body>("npc_zg_venoxis_body");
    new creature_script<npc_zg_zanzil_venoxis>("npc_zg_zanzil_venoxis");
    new creature_script<npc_zg_spirit_of_venoxis>("npc_zg_spirit_of_venoxis");
    new creature_script<npc_zg_shade_of_the_hexxer_venoxis>("npc_zg_shade_of_the_hexxer_venoxis");
    new creature_script<npc_zg_rescue_vehicle>("npc_zg_rescue_vehicle");
    new player_zg_zanzil_chain();
    new at_zg_jeklik_ramp();
    new at_zg_venoxis_arch();
    new aura_script<spell_zg_zanzils_elixir_jeklik>("spell_zg_zanzils_elixir_jeklik");
    new spell_script<spell_zg_zanzils_elixir_venoxis>("spell_zg_zanzils_elixir_venoxis");
    new spell_script<spell_zg_summon_rescue_vehicle>("spell_zg_summon_rescue_vehicle");
    new spell_script<spell_zg_rope_ladder>("spell_zg_rope_ladder");
}
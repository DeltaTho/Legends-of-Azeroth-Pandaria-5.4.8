/*
* This file is part of the Pandaria 5.4.8 Project. See THANKS file for Copyright information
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

// Kezan (map 648, zone 4737): the end of the goblin start on Kezan.
//
// - 14126 "Life Savings": the hand-off to the Lost Isles survives a logout during the
//   cinematic (player_kezan_life_savings).
// - 14126 "Life Savings": Sassy drives the player to the yacht in the Hot Rod 37676
//   (npc_life_savings_hot_rod), the yacht's Rope Ladder and boarding mortar.
// - 14120 -> 14125: fiery boulders fall around the player (player_kezan_bazillion_boulders).
// - 14125 "447": sparks, gas and smoke at the three sabotaged objects (spell_447_sabotage_visual).
//
// Registered through AddSC_kezan (zone_kezan.cpp), like the Lost Isles files.

#include "ScriptPCH.h"
#include "CreatureTextMgr.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "WorldSession.h"
#include <cmath>
#include <list>
#include <mutex>
#include <unordered_map>
#include <unordered_set>

namespace KezanEscape
{
enum Misc
{
    MAP_KEZAN                           = 648,
    QUEST_LIFE_SAVINGS                  = 14126,

    SPELL_LIFE_SAVINGS_COMPLETE         = 91847, // movie 22 + screen effect (the quest's RewardSpell)
    SPELL_LIFE_SAVINGS_TELEPORT         = 74100, // bind (area 4721) + teleport to the Lost Isles

    AREA_SHIPWRECK_SHORE                = 4721,  // 74100 effect 0 MiscValue
};

enum LifeSavingsRide
{
    NPC_LIFE_SAVINGS_HOT_ROD            = 37676, // Vehicle 592: seat 0 (6986) Sassy, seat 1 (7006) the player
    NPC_SASSY_DRIVER                    = 37680, // vehicle_template_accessory 37676 seat 0
    NPC_CANDY_CANE                      = 35053,
    NPC_CHIP_ENDALE                     = 35054,

    SPELL_HOT_ROD_SKID                  = 70325, // "Life Savings: Hot Rod Skid"
    SPELL_HOT_ROD_RIDE_KNOCKBACK        = 70330, // "Life Savings: Hot Rod - Knockback" (cone, conditioned to the run-over crowd)
    SPELL_ROPE_LADDER_JUMP              = 70390, // "Life Savings: Rope Ladder", jump to spell_target_position (on the deck)

    TALK_SASSY_GO_AROUND                = 0,     // creature_text 37680, BT 37257-37259 (wiki "On the trip")
    TALK_SASSY_OUT_OF_THE_WAY           = 1,
    TALK_SASSY_DOUBLE_CROSSED           = 2,
    TALK_EX_WERE_THROUGH                = 3,     // creature_text 35053 (BT 49306) / 35054 (BT 49307)
    TALK_SASSY_PEDAL_TO_THE_METAL       = 3,     // creature_text 37680 (BT 37256), as the car sets off

    POINT_RIDE_FIRST                    = 1,     // MovePoint ids 1..N follow RideRoute
    POINT_RIDE_JUMP                     = 100,

    RIDE_ROUTE_SAY_GO_AROUND            = 4,     // index in RideRoute reached -> line
    RIDE_ROUTE_YELL_OUT_OF_THE_WAY      = 5,     // and the knockback from here to the jump

    RIDE_START_DELAY                    = 1500,  // let the boarding finish
    RIDE_BOARD_WAIT                     = 5000,  // nobody boarded: unsummon
    RIDE_LEG_TIMEOUT                    = 15000, // a leg is at most ~105 yd at ~20 yd/s
    RIDE_KNOCKBACK_PERIOD               = 500,
    RIDE_EJECT_DELAY                    = 2500,  // after landing
    RIDE_EX_LINE_DELAY                  = 1500,  // after the eject
    RIDE_DESPAWN_DELAY                  = 1000,  // after the ex's line
};

// HQ -> highway -> around the Kaja'Cola balloon -> docks. OURS: no sniffed path exists for 37676 in
// either TDB. The points are the corners of the map 648 navmesh's ground path from Sassy's spot
// outside KTC Headquarters (-8424.75, 1322.33) to the end of the yacht's dock, each leg 30-105 yd
// (a long road is driven point by point; every leg was checked with a Detour path query on the
// live 0648 mmaps, 2026-12-01). The car then jumps onto the deck.
static Position const RideRoute[] =
{
    { -8384.0f, 1344.0f, 102.3f },
    { -8341.3f, 1365.3f,  89.2f },
    { -8278.4f, 1370.7f,  65.2f },
    { -8254.1f, 1375.2f,  51.6f },
    { -8214.9f, 1417.9f,  33.2f }, // "We'll have to go around."
    { -8154.1f, 1500.5f,  36.9f }, // "OUT OF THE WAY!" - runs people over from here on
    { -8130.7f, 1553.3f,  12.4f },
    { -8085.3f, 1621.3f,   7.9f },
    { -8077.9f, 1664.0f,  11.9f },
    { -8080.3f, 1719.2f,  18.6f },
    { -8088.0f, 1787.5f,  25.5f },
    { -8071.2f, 1804.5f,  35.7f },
    { -8021.3f, 1813.3f,  34.6f },
    { -7954.1f, 1829.9f,   8.1f }, // the Villa Mooks on the dock ("mook bowling")
    { -7914.7f, 1830.7f,   5.7f },
    { -7881.0f, 1827.9f,   4.3f }, // end of the dock
};
static uint32 const RideRouteSize = sizeof(RideRoute) / sizeof(RideRoute[0]);

// The deck spot the old gossip teleport used (Sassy's SmartAI row 0 until world 2026_12_11_71) and
// where the player is left. The yacht's own Goblin Hot Rod 49131 (phase 192) is parked a few yards on.
static Position const RideDeckLanding = { -7851.0f, 1840.4f, 7.9f, 0.0f };
static Position const RideDeckExit    = { -7850.4f, 1840.0f, 7.9f, 0.4f };

// Sassy's gossip copy outside KTC Headquarters (guid 375608): the only place a ride may start. The yacht copy
// (230565) shares the entry and SmartAI; its option is hidden by a gossip condition (world 2026_12_11_76).
static Position const RideStartSassy  = { -8424.75f, 1322.33f, 102.9f, 0.0f };

// Distance from p to the segment a-b in the xy plane.
static float DistToSegment2d(Position const& p, Position const& a, Position const& b)
{
    float const dx = b.GetPositionX() - a.GetPositionX(), dy = b.GetPositionY() - a.GetPositionY();
    float const len2 = dx * dx + dy * dy;
    float t = 0.0f;
    if (len2 > 0.0f)
        t = std::max(0.0f, std::min(1.0f, ((p.GetPositionX() - a.GetPositionX()) * dx + (p.GetPositionY() - a.GetPositionY()) * dy) / len2));
    float const qx = a.GetPositionX() + dx * t, qy = a.GetPositionY() + dy * t;
    return std::sqrt((p.GetPositionX() - qx) * (p.GetPositionX() - qx) + (p.GetPositionY() - qy) * (p.GetPositionY() - qy));
}

// A player saved somewhere along the ride (he logged out in the car): true when within 20 yd of the route.
static bool IsOnRideRoute(Position const& p)
{
    for (uint32 i = 0; i + 1 < RideRouteSize; ++i)
        if (DistToSegment2d(p, RideRoute[i], RideRoute[i + 1]) <= 20.0f)
            return true;
    return DistToSegment2d(p, RideRoute[RideRouteSize - 1], RideDeckLanding) <= 20.0f;
}

// Riders whose session closed during the drive (walk K4-m4/m6): only they are put on the deck at their next
// login. Written on map 648's thread (the car's AI), read at login on the session's thread: hence the lock. Lives
// until the worldserver stops; a player whose ride was cut by a restart walks or asks Sassy again.
static std::mutex RideLoggedOutLock;
static std::unordered_set<ObjectGuid::LowType> RideLoggedOut;

static void MarkRideLoggedOut(ObjectGuid const& guid)
{
    std::lock_guard<std::mutex> lock(RideLoggedOutLock);
    RideLoggedOut.insert(guid.GetCounter());
}

static bool TakeRideLoggedOut(ObjectGuid const& guid)
{
    std::lock_guard<std::mutex> lock(RideLoggedOutLock);
    return RideLoggedOut.erase(guid.GetCounter()) != 0;
}

static void SendRideToDeck(Player* player)
{
    player->m_Events.AddLambdaEventAtOffset([player]()
    {
        if (player->IsInWorld() && player->GetMapId() == MAP_KEZAN && !player->IsOnVehicle())
            player->NearTeleportTo(RideDeckExit.GetPositionX(), RideDeckExit.GetPositionY(), RideDeckExit.GetPositionZ(), RideDeckExit.GetOrientation());
    }, 500);
}

// Kezan (zone 4737) lies west of x = -7600 on map 648 and the Lost Isles (zone 4720) east of x = 0
// (every creature spawn of the two zones, mop_world 2026-12-01).
static bool IsOnKezan(float x)
{
    return x < -7000.0f;
}

// ---------------------------------------------------------------------------
// 14126 "Life Savings": Sassy's drive to the yacht (KB-B2).
//
// What the player sees (wiki "Life Savings" On the trip; comments 2011-09-01 + replies: Sassy
// drove in 2012; 2010-12-30 [+12] "Villa Mook bowling at the docks leading to the yacht"):
// "Okay, Sassy, I'm ready to go." -> Sassy (34668 SmartAI) casts 70319 "Force Cast Summon the Hot
// Rod" on the player, who casts 70321: Hot Rod 37676 at Sassy's spot (condition: nearby 34668),
// the player boarded into seat 1 by its ride spell 66724 "Sassy's Driving", the Sassy accessory
// 37680 at the wheel. "Hang on! I'm putting the pedal to the metal!!!" - the car sprints down
// from KTC Headquarters; at the bend before the Kaja'Cola
// balloon Sassy says "We'll have to go around.", then yells "OUT OF THE WAY!" and from there runs
// over the citizens and the mooks on the dock (70330 knockback, conditioned to 35063/35075/49218,
// who walk back to their spot 4 s later). At the end of the dock the car jumps onto the deck and
// skids (70325): "Here we are, safe and... OH NO! We've been double-crossed!"; the player is set
// down on the deck, Chip (to a female) / Candy (to a male) says "We're through, <name>! I'm with
// Candy/Chip now.", the car and Sassy go. The seat has no CAN_ENTER_OR_EXIT: the player cannot
// bail out.
// Sourced: the spells, the vehicle and its accessory, the lines (wiki; Chip/Candy BT 49307/49306).
// Sourced too: Sassy's four ride lines (BT 37256-37259, TDB 12.1 broadcast_text_duration rows).
// Ours: the route (no sniff), the timings, where each line is said, the knockback targets and
// the walk back. The deck jump spot of the ladder/mortar is 70390's LoA spell_target_position (no TDB row).
// Exit paths: the rider gone mid-ride (logout: the car is unsummoned and player_kezan_life_savings
// puts him on the deck at his next login; any other exit on the spot: sent to the deck), a leg
// that does not arrive in 15 s (retried once without path finding, then the player is set down
// and sent to the deck), nobody boarding in 5 s (unsummoned). 14126 never needs repeating: the
// gossip stays while the quest is complete.
// ---------------------------------------------------------------------------
struct npc_life_savings_hot_rod : public ScriptedAI
{
    enum RidePhase
    {
        RIDE_WAITING,
        RIDE_STARTING,
        RIDE_DRIVING,
        RIDE_JUMPING,
        RIDE_LANDED,
        RIDE_DONE,
    };

    npc_life_savings_hot_rod(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override { }
    void OnCharmed(bool /*apply*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetWalk(false);
        _phase = RIDE_WAITING;
        _timer = RIDE_BOARD_WAIT;

        // Summoned anywhere but at the HQ Sassy (review W1: the yacht Sassy shares the gossip): no ride.
        if (me->GetExactDist2d(&RideStartSassy) > 60.0f)
        {
            _phase = RIDE_DONE;
            me->DespawnOrUnsummon();
        }
    }

    void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
    {
        Player* player = who->ToPlayer();
        if (!player)
            return;

        if (apply)
        {
            // The car is the summoner's alone (walk K4-m6: its spellclick would seat anyone): put others out.
            ObjectGuid const summoner = me->IsSummon() ? me->ToTempSummon()->GetSummonerGUID() : ObjectGuid::Empty;
            if (player->GetGUID() != summoner || _phase != RIDE_WAITING || !_riderGuid.IsEmpty())
            {
                if (player->GetGUID() != _riderGuid)
                    player->m_Events.AddLambdaEventAtOffset([player]()
                    {
                        if (player->IsInWorld() && player->GetVehicleBase() && player->GetVehicleBase()->GetEntry() == NPC_LIFE_SAVINGS_HOT_ROD)
                            player->ExitVehicle();
                    }, 1);
                return;
            }

            _riderGuid = player->GetGUID();
            _phase = RIDE_STARTING;
            _timer = RIDE_START_DELAY;
            return;
        }

        if (player->GetGUID() != _riderGuid || _phase == RIDE_DONE || _ejecting)
            return;

        // Gone before the deck: logout, teleport, anything that took him out of the seat.
        TC_LOG_DEBUG("scripts", "npc_life_savings_hot_rod: %s left the ride at point %u", player->GetName().c_str(), _point);
        _phase = RIDE_DONE;
        _knockback = false;
        me->DespawnOrUnsummon(1000);

        if (player->GetSession()->PlayerLogout())
            MarkRideLoggedOut(player->GetGUID());
        else if (player->IsInWorld() && player->GetMapId() == MAP_KEZAN &&
            player->GetDistance(me) < 50.0f && player->GetQuestStatus(QUEST_LIFE_SAVINGS) == QUEST_STATUS_COMPLETE)
            SendRideToDeck(player);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (_phase == RIDE_DRIVING && type == POINT_MOTION_TYPE && id == POINT_RIDE_FIRST + _point)
        {
            Player* player = GetRider();
            if (_point == RIDE_ROUTE_SAY_GO_AROUND)
                SassyTalk(TALK_SASSY_GO_AROUND, player);
            else if (_point == RIDE_ROUTE_YELL_OUT_OF_THE_WAY)
            {
                SassyTalk(TALK_SASSY_OUT_OF_THE_WAY, player);
                _knockback = true;
                _knockTimer = 0;
            }

            ++_point;
            _retried = false;
            if (_point < RideRouteSize)
                StartLeg(true);
            else
            {
                _knockback = false;
                _phase = RIDE_JUMPING;
                _timer = RIDE_LEG_TIMEOUT;
                me->GetMotionMaster()->MoveJump(RideDeckLanding, 20.0f, 10.0f, POINT_RIDE_JUMP);
            }
            return;
        }

        if (_phase == RIDE_JUMPING && type == EFFECT_MOTION_TYPE && id == POINT_RIDE_JUMP)
            Land();
    }

    void UpdateAI(uint32 diff) override
    {
        // A static 37676 (none after kz-q 2026_12_11_22) is scenery, not a ride.
        if (_phase == RIDE_DONE || !me->IsSummon())
            return;

        if (_phase != RIDE_WAITING && _phase != RIDE_LANDED && !GetRider())
        {
            // The rider vanished without PassengerBoarded (removed from the world with the car).
            if (!ObjectAccessor::FindPlayer(_riderGuid))
                MarkRideLoggedOut(_riderGuid);
            _phase = RIDE_DONE;
            _knockback = false;
            me->DespawnOrUnsummon(1000);
            return;
        }

        if (_knockback)
        {
            if (_knockTimer <= diff)
            {
                me->CastSpell(me, SPELL_HOT_ROD_RIDE_KNOCKBACK, true);
                _knockTimer = RIDE_KNOCKBACK_PERIOD;
            }
            else
                _knockTimer -= diff;
        }

        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }
        _timer = 0;

        switch (_phase)
        {
            case RIDE_WAITING:
                // Summoned, nobody boarded.
                _phase = RIDE_DONE;
                me->DespawnOrUnsummon();
                break;
            case RIDE_STARTING:
                _phase = RIDE_DRIVING;
                _point = 0;
                _retried = false;
                SassyTalk(TALK_SASSY_PEDAL_TO_THE_METAL, GetRider());
                StartLeg(true);
                break;
            case RIDE_DRIVING:
                // The leg never arrived: once more in a straight line, then give up.
                if (!_retried)
                {
                    _retried = true;
                    StartLeg(false);
                }
                else
                    GiveUp();
                break;
            case RIDE_JUMPING:
                Land();
                break;
            case RIDE_LANDED:
                LandedStep();
                break;
            default:
                break;
        }
    }

private:
    Player* GetRider() const
    {
        if (_riderGuid.IsEmpty())
            return nullptr;
        Player* player = ObjectAccessor::GetPlayer(*me, _riderGuid);
        if (!player || player->GetVehicleBase() != me)
            return nullptr;
        return player;
    }

    void SassyTalk(uint8 group, Player* player)
    {
        if (!player || !me->GetVehicleKit())
            return;
        if (Unit* passenger = me->GetVehicleKit()->GetPassenger(0))
            if (Creature* sassy = passenger->ToCreature())
                if (sassy->GetEntry() == NPC_SASSY_DRIVER)
                    sCreatureTextMgr->SendChat(sassy, group, player);
    }

    void StartLeg(bool generatePath)
    {
        Position const& p = RideRoute[_point];
        me->GetMotionMaster()->MovePoint(POINT_RIDE_FIRST + _point, p.GetPositionX(), p.GetPositionY(), p.GetPositionZ(), generatePath);
        _timer = RIDE_LEG_TIMEOUT;
    }

    void Land()
    {
        if (_phase != RIDE_JUMPING)
            return;

        _phase = RIDE_LANDED;
        _landedStep = 0;
        _timer = RIDE_EJECT_DELAY;
        me->CastSpell(me, SPELL_HOT_ROD_SKID, true);
        SassyTalk(TALK_SASSY_DOUBLE_CROSSED, GetRider());
    }

    void LandedStep()
    {
        switch (_landedStep++)
        {
            case 0:
                if (Player* player = GetRider())
                {
                    _exGuid = player->GetGUID();
                    // PassengerBoarded(false) must not take this exit for an abort.
                    _ejecting = true;
                    player->ExitVehicle(&RideDeckExit);
                    _ejecting = false;
                    // Unit::ExitVehicle ignores the exit position in this core (review M3): the player is set
                    // down where the car is. Fix him up if that is not the deck (the jump's 15 s fallback).
                    if (player->GetExactDist2d(&RideDeckExit) > 3.0f)
                        SendRideToDeck(player);

                    // The ex's line runs on the player: the core unsummons the car (his minion) about 1 ms
                    // after he leaves it (Unit.cpp ~18636, delta review D-W2), so its AI never gets there.
                    player->m_Events.AddLambdaEventAtOffset([player]()
                    {
                        if (!player->IsInWorld() || player->GetMapId() != MAP_KEZAN)
                            return;
                        uint32 const ex = player->GetGender() == GENDER_FEMALE ? NPC_CHIP_ENDALE : NPC_CANDY_CANE;
                        if (Creature* speaker = player->FindNearestCreature(ex, 40.0f))
                            sCreatureTextMgr->SendChat(speaker, TALK_EX_WERE_THROUGH, player);
                    }, RIDE_EX_LINE_DELAY);
                }
                _timer = RIDE_EX_LINE_DELAY;
                break;
            default:
                _phase = RIDE_DONE;
                me->DespawnOrUnsummon();
                break;
        }
    }

    // A leg failed twice: set the player down and send him to the deck.
    void GiveUp()
    {
        Player* player = GetRider();
        TC_LOG_DEBUG("scripts", "npc_life_savings_hot_rod: leg %u did not arrive, the rider is sent to the deck", _point);
        _phase = RIDE_DONE;
        _knockback = false;
        if (player)
        {
            player->ExitVehicle();
            SendRideToDeck(player);
        }
        me->DespawnOrUnsummon(1000);
    }

    ObjectGuid _riderGuid;
    ObjectGuid _exGuid;
    uint8 _phase = RIDE_WAITING;
    uint32 _timer = RIDE_BOARD_WAIT;
    uint32 _point = 0;
    uint8 _landedStep = 0;
    bool _retried = false;
    bool _ejecting = false;
    bool _knockback = false;
    uint32 _knockTimer = 0;
};

// 70330 "Life Savings: Hot Rod - Knockback": whoever the car ran over (conditions: Kezan Citizens
// 35063/35075, Villa Mooks 49218) gets up and walks back to his spot. Ours.
class spell_life_savings_hot_rod_knockback : public SpellScript
{
    PrepareSpellScript(spell_life_savings_hot_rod_knockback);

    void HandleAfterHit()
    {
        Creature* target = GetHitCreature();
        if (!target || !target->IsAlive())
            return;

        target->m_Events.AddLambdaEventAtOffset([target]()
        {
            if (target->IsAlive() && !target->IsInCombat())
                target->GetMotionMaster()->MoveTargetedHome();
        }, 4000);
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_life_savings_hot_rod_knockback::HandleAfterHit);
    }
};

// 70389 "Life Savings: Rope Ladder - Cover" (gameobject 201791, in the water by the yacht) and
// 92629 "Last Chance Yacht Boarding Mortar - Cover" (gameobject 207355, on the dock): both are a bare
// SCRIPT_EFFECT on the user; the ladder's real spell is 70390 "Life Savings: Rope Ladder" (jump to
// its spell_target_position on the deck). The mortar has no destination of its own anywhere (mop,
// both TDBs): it uses 70390's too (ours). Wiki: both were added by the 2010-12-08 hotfix so that a
// player who falls in or reaches the dock on foot can board.
class spell_life_savings_yacht_boarding : public SpellScript
{
    PrepareSpellScript(spell_life_savings_yacht_boarding);

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        if (Player* player = GetHitPlayer())
            player->CastSpell(player, SPELL_ROPE_LADDER_JUMP, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_life_savings_yacht_boarding::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// ---------------------------------------------------------------------------
// 14120 "A Bazillion Macaroons?!" -> 14125 "447": Mount Kajaro is erupting and fiery boulders
// rain down on Kezan (KB-B4; quest texts of 14120-14125; 5.4.8 spells 70473 "A Bazillion
// Macaroons?!: Summon Fiery Boulder Caster" -> 37748, which casts 70472 "A Bazillion Macaroons?!:
// Fiery Boulder", a DUMMY on a destination whose spell visual is the boulder).
// Nothing in the data says what cast 70473 or how often: ours. While a player is outdoors in
// Kezan after handing in 14120 and before 447 is complete (the E5 phase), every 15-30 s a
// boulder caster private to him hovers 20 yd above a ground spot 15-40 yd away and casts 70472
// at that spot (70472 is a projectile, SpellMisc speed 40: the boulder falls from the caster);
// it goes 8 s later. 70472's nearby-entry destination finds nothing in its 0 yd range, so the
// explicit destination stands. What the visual looks like is not known here (the 5.4.8
// SpellVisual.dbc is not extracted). Playerbots get none.
// ---------------------------------------------------------------------------
enum BazillionBoulders
{
    ZONE_KEZAN                          = 4737,
    QUEST_A_BAZILLION_MACAROONS         = 14120,
    QUEST_447                           = 14125,
    NPC_FIERY_BOULDER_CASTER            = 37748,
    SPELL_FIERY_BOULDER                 = 70472,

    BOULDER_FIRST_MIN                   = 5000,
    BOULDER_FIRST_MAX                   = 15000,
    BOULDER_EVERY_MIN                   = 15000,
    BOULDER_EVERY_MAX                   = 30000,
    BOULDER_CASTER_LIFE                 = 8000,
};

static float const BoulderCasterHeight = 20.0f;

// 37748
struct npc_bazillion_boulder_caster : public ScriptedAI
{
    npc_bazillion_boulder_caster(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override { }
    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetDisableGravity(true);
        me->SetCanFly(true);
        _castTimer = 300;
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_castTimer)
            return;

        if (_castTimer <= diff)
        {
            _castTimer = 0;
            me->CastSpell(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ() - BoulderCasterHeight, SPELL_FIERY_BOULDER, true);
        }
        else
            _castTimer -= diff;
    }

private:
    uint32 _castTimer = 0;
};

class player_kezan_bazillion_boulders : public PlayerScript
{
public:
    player_kezan_bazillion_boulders() : PlayerScript("player_kezan_bazillion_boulders") { }

    // Called on every player update: the cheap tests first. Only map 648's update thread gets past
    // the map test, so _next is touched by one thread (hence no OnLogout pruning,
    // which may run on another thread).
    void OnUpdate(Player* player, uint32 /*diff*/) override
    {
        if (player->GetMapId() != MAP_KEZAN || player->GetZoneId() != ZONE_KEZAN)
            return;

        if (player->GetQuestStatus(QUEST_A_BAZILLION_MACAROONS) != QUEST_STATUS_REWARDED)
            return;

        QuestStatus const s447 = player->GetQuestStatus(QUEST_447);
        if (s447 == QUEST_STATUS_COMPLETE || s447 == QUEST_STATUS_REWARDED)
            return;

        if (player->GetSession()->IsBot() || !player->IsAlive())
            return;

        uint32 const now = getMSTime();
        uint32& next = _next[player->GetGUID().GetCounter()];
        if (!next)
        {
            next = now + urand(BOULDER_FIRST_MIN, BOULDER_FIRST_MAX);
            return;
        }
        if (int32(now - next) < 0)
            return;
        next = now + urand(BOULDER_EVERY_MIN, BOULDER_EVERY_MAX);

        if (!player->IsOutdoors() || player->IsOnVehicle())
            return;

        float const angle = frand(0.0f, 2.0f * float(M_PI));
        float const dist = frand(15.0f, 40.0f);
        float const x = player->GetPositionX() + dist * std::cos(angle);
        float const y = player->GetPositionY() + dist * std::sin(angle);
        Map* map = player->GetMap();
        float const z = map->GetHeight(player->GetPhaseMask(), x, y, player->GetPositionZ() + 30.0f, true, 80.0f);
        if (z <= INVALID_HEIGHT + 1.0f || std::fabs(z - player->GetPositionZ()) > 30.0f || !map->IsOutdoors(x, y, z))
            return;

        player->SummonCreature(NPC_FIERY_BOULDER_CASTER, x, y, z + BoulderCasterHeight, 0.0f, TEMPSUMMON_TIMED_DESPAWN, Milliseconds(BOULDER_CASTER_LIFE), player->GetGUID());
    }

private:
    std::unordered_map<ObjectGuid::LowType, uint32> _next; // never pruned: one entry per character that saw the eruption
};

// ---------------------------------------------------------------------------
// 14125 "447": the sabotage visuals (KB-B5).
// Each quest goober casts its force spell on the user (data10: 201735 Defective Generator ->
// 70197, 201733 Leaky Stove -> 70238, 201734 Flammable Bed -> 70245). Those only put a 100 ms
// "Master" marker on the player (70223 / 70239, or the 70251 missile for the bed, whose
// destination has no condition anywhere); the summons that show the sabotage - 70198 / 70241 /
// 70249 "447: Summon Overloaded Generator / Stove Leak / Smoldering Bed" (conditions: at the
// nearby goober), creatures 37561 / 37590 / 37594 whose SmartAI puts on the visual aura
// (70226 / 70236 / 70250) and despawns after 60 s - were never cast.
// What the player sees: sparks at the generator, gas at the stove, a smouldering bed, for a
// minute after each use. Ours: the force spells now make the user cast the summon instead of
// the marker; one per object and player at a time (a quick second click summons nothing). The
// data's own "replace" (spell_linked_spell 70223/70239/70247 -> 70220/70240/70248 Despawn, which
// the helpers' SmartAI obeys) is thereby unused: same look, the old helper just stays its minute.
// ---------------------------------------------------------------------------
enum Sabotage447
{
    SPELL_447_FORCE_GENERATOR           = 70197,
    SPELL_447_FORCE_STOVE               = 70238,
    SPELL_447_FORCE_BED                 = 70245,
    SPELL_447_SUMMON_GENERATOR          = 70198,
    SPELL_447_SUMMON_STOVE              = 70241,
    SPELL_447_SUMMON_BED                = 70249,
    NPC_447_OVERLOADED_GENERATOR        = 37561,
    NPC_447_STOVE_LEAK                  = 37590,
    NPC_447_SMOLDERING_BED              = 37594,
};

class spell_447_sabotage_visual : public SpellScript
{
    PrepareSpellScript(spell_447_sabotage_visual);

    void HandleForceCast(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);

        Player* player = GetHitPlayer();
        if (!player || player->GetQuestStatus(QUEST_447) == QUEST_STATUS_REWARDED)
            return;

        uint32 summonSpell = 0, entry = 0;
        switch (GetSpellInfo()->Id)
        {
            case SPELL_447_FORCE_GENERATOR: summonSpell = SPELL_447_SUMMON_GENERATOR; entry = NPC_447_OVERLOADED_GENERATOR; break;
            case SPELL_447_FORCE_STOVE:     summonSpell = SPELL_447_SUMMON_STOVE;     entry = NPC_447_STOVE_LEAK;           break;
            case SPELL_447_FORCE_BED:       summonSpell = SPELL_447_SUMMON_BED;       entry = NPC_447_SMOLDERING_BED;       break;
            default: return;
        }

        std::list<Creature*> live;
        player->GetCreatureListWithEntryInGrid(live, entry, 40.0f);
        for (Creature* c : live)
            if (c->IsAlive() && c->IsSummon() && c->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
                return;

        player->CastSpell(player, summonSpell, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_447_sabotage_visual::HandleForceCast, EFFECT_0, SPELL_EFFECT_FORCE_CAST);
    }
};

// ---------------------------------------------------------------------------
// 14126 "Life Savings": login recovery (KB-B1, ours: no source says what retail did on a
// disconnect during the cinematic).
//
// At the turn-in the RewardSpell 91847 plays movie 22 and, through its spell_linked_spell
// rows (91847 -> 74100 / 69010, type 0, LoA world data), binds and teleports the player to
// the Lost Isles beach at once, under Near Death - the movie covers it. spell_life_saving_complete
// (zone_kezan.cpp) waits for the movie's end only to clear the screen effect, and teleports
// again only if the player is somehow still on Kezan. What a logout can still leave:
//   - a player saved on Kezan with 14126 rewarded (the near teleport not yet acknowledged when
//     the session closed, or a crash): nothing would ever move him - Kezan has no way out. He is
//     put on the 74100 landing point before he enters the map, and his hearthstone is bound
//     there if it still points at Kezan;
//   - the 91847 screen effect (permanent aura, saved before world 2026_12_11_70 made it
//     unsaveable): removed at login, since no movie can be playing then.
// A player who logs out on the yacht before the turn-in (14126 complete, not rewarded) is
// left alone. One whose session closed during Sassy's drive (marked by the car, jump included) is
// put on the yacht's deck, where the ride would have left him; nobody else is moved.
// ---------------------------------------------------------------------------
class player_kezan_life_savings : public PlayerScript
{
public:
    player_kezan_life_savings() : PlayerScript("player_kezan_life_savings") { }

    void OnLoadFromDB(Player* player) override
    {
        if (player->GetMapId() != MAP_KEZAN || !IsOnKezan(player->GetPositionX()))
            return;

        QuestStatus const status = player->GetQuestStatus(QUEST_LIFE_SAVINGS);
        if (status == QUEST_STATUS_COMPLETE)
        {
            Position const pos = player->GetPosition();
            if (!TakeRideLoggedOut(player->GetGUID()) || !IsOnRideRoute(pos))
                return;

            TC_LOG_DEBUG("scripts", "player_kezan_life_savings: %s logged in on Sassy's route at %.1f %.1f %.1f, moved to the yacht's deck",
                player->GetName().c_str(), pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ());
            player->Relocate(RideDeckExit);
            player->SetFallInformation(0, RideDeckExit.GetPositionZ());
            return;
        }

        if (status != QUEST_STATUS_REWARDED)
            return;

        SpellTargetPosition const* landing = sSpellMgr->GetSpellTargetPosition(SPELL_LIFE_SAVINGS_TELEPORT, EFFECT_0);
        if (!landing || landing->target_mapId != MAP_KEZAN)
            return;

        TC_LOG_DEBUG("scripts", "player_kezan_life_savings: %s logged in on Kezan at %.1f %.1f %.1f with Life Savings rewarded, moved to the Lost Isles landing",
            player->GetName().c_str(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ());

        Position const pos(landing->target_X, landing->target_Y, landing->target_Z, landing->target_Orientation);
        player->Relocate(pos);
        player->SetFallInformation(0, pos.GetPositionZ());

        if (player->m_homebindMapId == MAP_KEZAN && IsOnKezan(player->m_homebindX))
            player->SetHomebind(WorldLocation(MAP_KEZAN, pos), AREA_SHIPWRECK_SHORE);
    }

    void OnLogin(Player* player) override
    {
        if (player->GetMapId() == MAP_KEZAN && player->HasAura(SPELL_LIFE_SAVINGS_COMPLETE))
            player->RemoveAurasDueToSpell(SPELL_LIFE_SAVINGS_COMPLETE);
    }
};
} // namespace KezanEscape

void AddSC_kezan_escape()
{
    new KezanEscape::player_kezan_life_savings();
    new creature_script<KezanEscape::npc_life_savings_hot_rod>("npc_life_savings_hot_rod");
    new spell_script<KezanEscape::spell_life_savings_hot_rod_knockback>("spell_life_savings_hot_rod_knockback");
    new spell_script<KezanEscape::spell_life_savings_yacht_boarding>("spell_life_savings_yacht_boarding");
    new creature_script<KezanEscape::npc_bazillion_boulder_caster>("npc_bazillion_boulder_caster");
    new KezanEscape::player_kezan_bazillion_boulders();
    new spell_script<KezanEscape::spell_447_sabotage_visual>("spell_447_sabotage_visual");
}

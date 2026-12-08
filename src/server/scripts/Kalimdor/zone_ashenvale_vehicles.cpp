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
 * Ashenvale (Horde): the vehicle rides and spell scripts of the Hellscream's Watch and Thunder Peak quests.
 *
 *   13947 Blastranaar!   Thraka's gossip, the Furious Wind Rider 34433 over Astranaar, Throw Explosive / Return to Base!
 *   13888 Vortex (and the Alliance twin 13886)  the Whirling Vortex 34322 rises, circles Lord Magmathar and comes back down
 *   13880 Hot Lava       the Gift of the Earth fills a Lava Fissure
 *
 * Research: internal notes E.md (finding E1, the event brief of 13947) and F.md (F-2, F-3), plan.md "S5" and
 * the rulings R4, R8, R9; this coder's report is internal notes S5.md (the state walks and what is ours).
 * Neither TDB nor TCPP scripts any of this; the spells, the vehicle seats and the lines are 5.4.8 data. Routes, heights,
 * speeds and caps are ours (heights checked against the 5.4.8 maps and vmaps, internal notes S5\*.py) and kept in
 * the constants below so a test round can change them.
 *
 * Vehicle patterns as proven in this core (zone_northern_barrens_caravans.cpp ride 4, zone_gilneas.cpp hippogryph): a seat
 * with VEHICLE_SEAT_FLAG_CAN_CONTROL charms the vehicle, so OnCharmed is overridden (CreatureAI::OnCharmed would swap this AI
 * for PossessedAI), the client's movement control is taken away after boarding, and the route starts only after the rider is
 * seated (F-2: a point move started before the charm is dropped by Unit::SetCharmedBy without a MovementInform).
 */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellScript.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "MotionMaster.h"
#include "GameObject.h"
#include "WorldSession.h"
#include "PetDefines.h"
#include "ThreatManager.h"
#include "Map.h"
#include <type_traits>

enum AshenvaleVehicles
{
    // 13947 Blastranaar!
    QUEST_BLASTRANAAR               = 13947,
    NPC_THRAKA                      = 34429,
    NPC_FURIOUS_WIND_RIDER          = 34433,   // VehicleId 417 (ours, R9: seat 4326 CAN_CONTROL | CAN_CAST, no CAN_ENTER_OR_EXIT)
    NPC_ASTRANAAR_SENTINEL          = 34494,
    NPC_ASTRANAAR_THROWER           = 34492,
    MENU_THRAKA                     = 10510,
    OPTION_THRAKA_BOMB              = 1,       // BT 34604 "I am to bomb Astranaar! Captain Goggath's orders."
    SPELL_SUMMON_WIND_RIDER         = 65478,   // SUMMON 34433, SummonProperties 1162, dest spell_target_position
    SPELL_RIDE_WIND_RIDER           = 65469,   // CONTROL_VEHICLE on the rider, dummy + PHASE 170 on the player
    PHASE_BLASTRANAAR               = 170,     // 65469 effect 2 miscB (R8)

    // 13888 / 13886 Vortex
    QUEST_VORTEX_H                  = 13888,
    QUEST_VORTEX_A                  = 13886,
    NPC_WHIRLING_VORTEX             = 34322,   // VehicleId 406, seat 4146 CAN_CONTROL | UNCONTROLLED | HIDE_PASSENGER
    NPC_LORD_MAGMATHAR_CREDIT       = 34333,
    SPELL_LORDLY_IMMOLATE           = 65214,
    SPELL_EXTINGUISH_FLAMES         = 65232,   // spell3, DUMMY on self
    SPELL_RIDE_UP_AND_DOWN          = 65234,   // "Vortex: Whirling Vortex Ride Up & Down Aura": excludeCasterAura of 65231/65216/65233

    // 13880 Hot Lava
    QUEST_HOT_LAVA                  = 13880,
    GO_LAVA_FISSURE                 = 195002,
    GO_LAVA_FISSURE_LAVA            = 195005,
    SPELL_GIFT_OF_THE_EARTH_CAST    = 65132,

    DATA_MAGMATHAR_DIED             = 0,       // Lord Magmathar's SmartAI: On Death - Set Data 0 1 on the vortexes within 120 yd
    ACTION_RETURN                   = 1,

    POINT_FLY_OUT                   = 1,
    POINT_FLY_HOME                  = 2,
};

enum AshenvaleVehicleEvents
{
    EVENT_BOARD = 1,
    EVENT_BOARD_CHECK,
    EVENT_TAKE_OFF,
    EVENT_START_CIRCLE,
    EVENT_CHECK,
    EVENT_CAP,
    EVENT_RETURN,
    EVENT_SET_DOWN,
};

// ---------------------------------------------------------------------------------------------------------------------------
// The common part: who rides, the 500 ms check, client control, the rescue of a rider who comes off in the air
// ---------------------------------------------------------------------------------------------------------------------------

// A rider set down in the air (an early end, a vortex that gives out) is put on the ground at the ride's safe spot 500 ms
// later, never in the same tick as the exit (scripted-quest-scenes: a teleport in the exit tick leaves the view stuck). Ours.
static void RescueIfAirborne(Player* player, Position const& safeSpot, float minHeight)
{
    if (!player || !player->IsInWorld() || !player->IsAlive() || player->GetSession()->PlayerLogout() || player->IsBeingTeleported())
        return;
    uint32 const mapId = player->GetMapId();
    player->m_Events.AddLambdaEventAtOffset([player, safeSpot, minHeight, mapId]()
    {
        if (!player->IsInWorld() || !player->IsAlive() || player->IsBeingTeleported() || player->GetVehicle() || player->GetMapId() != mapId)
            return;
        float const ground = player->GetMapHeight(player->GetPositionX(), player->GetPositionY(), player->GetPositionZ(), true, 1000.0f);
        if (ground > INVALID_HEIGHT && player->GetPositionZ() - ground < minHeight)
            return;
        player->NearTeleportTo(safeSpot.GetPositionX(), safeSpot.GetPositionY(), safeSpot.GetPositionZ(), safeSpot.GetOrientation());
    }, 500);
}

// The way home from wherever the vehicle is: the route points no farther from the route's end than the vehicle itself, so a
// return pressed on the way out or low in the climb does not fly back to the route's first point first (review M3)
static void BuildHomePath(Unit* me, Position const* route, size_t count, std::vector<Position>& path)
{
    Position const& end = route[count - 1];
    float const own = me->GetExactDist(&end);
    path.push_back(me->GetPosition());
    for (size_t i = 0; i < count; ++i)
        if (i + 1 == count || route[i].GetExactDist(&end) < own)
            path.push_back(route[i]);
}

static void PrepareForRide(Player* player)
{
    player->Dismount();
    player->RemoveAurasByType(SPELL_AURA_MOUNTED);
    if (player->IsInDisallowedMountForm())
        player->RemoveAurasByType(SPELL_AURA_MOD_SHAPESHIFT);
}

// ---------------------------------------------------------------------------------------------------------------------------
// 13947 Blastranaar! - the routes (ours: no sniff, TDB or video has them; E.md unknown 2)
// Out of Hellscream's Watch westward along y -500 (the giant trees north of the camp reach z 260-395 at x 2944-3024), down
// over the cliff to Astranaar, then a ring round the town (centre east of the town hall: the trees west and south-west of it
// reach z 190-360). The ring at z 162 clears every roof and crown within 15 yd of it by 19 yd or more and keeps the
// sentinels (z 107-121) 40-55 yd below: out of their aggro reach, inside the 100 yd throw for the near side of the town.
// ---------------------------------------------------------------------------------------------------------------------------
static Position const RiderOutRoute[] =
{
    { 3035.0f, -501.0f, 214.0f, 0.0f },
    { 3005.0f, -499.0f, 220.0f, 0.0f },
    { 2965.0f, -496.0f, 218.0f, 0.0f },
    { 2930.0f, -490.0f, 207.0f, 0.0f },
    { 2880.0f, -440.0f, 185.0f, 0.0f },
    { 2840.0f, -385.0f, 168.0f, 0.0f },
    { 2820.0f, -365.0f, 162.0f, 0.0f },   // on the ring (angle 0)
};
static Position const RiderHomeRoute[] =
{
    { 2840.0f, -385.0f, 170.0f, 0.0f },
    { 2880.0f, -440.0f, 186.0f, 0.0f },
    { 2930.0f, -490.0f, 207.0f, 0.0f },
    { 2965.0f, -496.0f, 218.0f, 0.0f },
    { 3005.0f, -499.0f, 220.0f, 0.0f },
    { 3033.0f, -501.0f, 212.0f, 0.0f },
    { 3043.0f, -503.0f, 206.3f, 0.0f },   // landing beside Thraka (terrain 205.5), = 65478's summon spot
};
static Position const RiderRingCenter    = { 2745.0f, -365.0f, 162.0f, 0.0f };
static float const RiderRingRadius        = 75.0f;
static uint8 const RiderRingSteps         = 24;
static float const RiderRingSpeed         = 12.0f;   // yd/s: a lap in ~40 s
static float const RiderFlightRate        = 2.0f;    // x 7 yd/s on the way out and home (~21 s each way)
static Position const RiderSafeSpot       = { 3043.0f, -503.0f, 206.0f, 0.7f };  // where a rider who came off in the air is put
static uint32 const RiderCapMs            = 6 * MINUTE * IN_MILLISECONDS;        // auto-return after 6 min over the town
static uint32 const DoomedKillDelayMs     = 1700;    // credited at once, dies once the knock back (15/15 yd/s, ~1.56 s) has landed

// Is the player's own live rider still about (a second option click while the first is being set up)?
static bool HasOwnWindRider(Player* player)
{
    std::list<Creature*> riders;
    player->GetCreatureListWithEntryInGrid(riders, NPC_FURIOUS_WIND_RIDER, 400.0f);
    for (Creature* rider : riders)
        if (rider->IsAlive() && !rider->IsDestroyedObject())
            if (TempSummon* summon = rider->ToTempSummon())
                if (summon->GetSummonerGUID() == player->GetGUID())
                    return true;
    return false;
}

// 34429 Thraka - "I am to bomb Astranaar! Captain Goggath's orders." (wiki Notes; BT 34604; shown by conditions 15/10510/1
// while 13947 is incomplete). The player casts 65478 Summon Wind Rider; the rest is the rider's. Option 0 (the taxi) is
// left to the core.
struct npc_blastranaar_thraka : public ScriptedAI
{
    npc_blastranaar_thraka(Creature* creature) : ScriptedAI(creature) { }

    bool OnGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != MENU_THRAKA || gossipListId != OPTION_THRAKA_BOMB)
            return false;

        CloseGossipMenuFor(player);
        if (player->GetQuestStatus(QUEST_BLASTRANAAR) != QUEST_STATUS_INCOMPLETE || !player->IsAlive() || player->GetVehicle()
            || player->IsInFlight() || HasOwnWindRider(player))
            return true;

        PrepareForRide(player);
        player->CastSpell(player, SPELL_SUMMON_WIND_RIDER, true);
        return true;
    }
};

// ---------------------------------------------------------------------------------------------------------------------------
// 34433 Furious Wind Rider (13947)
// What the player sees (sourced: wiki Notes, comments 2010-07-09 [+195], 2011-01-11 [+7], 2011-07-29 [+11]): a Furious Wind
// Rider lands beside Thraka and he is seated on it; it flies him out over Astranaar and circles the town on its own; his bar
// shows 1 Throw Explosive (a circle on the ground, 100 yd, 2 s) and 3 Return to Base! (45 s); the bombs kill Astranaar
// Sentinels and destroy Throwers, which only riders see (phase 170 from 65469); Return to Base! flies him back to Hellscream's
// Watch and sets him down beside Thraka. Ours: the routes and heights, the speeds, the rider is unattackable and takes no
// harm, the 6 min cap, the return when the quest leaves the log mid-flight, the rescue of a rider who comes off in the air.
// No voluntary exit (seat 4326 has no CAN_ENTER_OR_EXIT, as the 2012-08-12 comment found); the retail strandings of the
// 2012 / 2025 comments are not reproduced.
// ---------------------------------------------------------------------------------------------------------------------------
struct npc_blastranaar_wind_rider : public ScriptedAI
{
    npc_blastranaar_wind_rider(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        if (!player)
        {
            me->DespawnOrUnsummon();
            return;
        }
        _playerGUID = player->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
        me->setActive(true, ActiveFlags::Script);   // ~300 yd out and a ring round the town, across grids
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->SetSpeed(MOVE_RUN, RiderFlightRate, true);
        me->SetSpeed(MOVE_FLIGHT, RiderFlightRate, true);
        _events.Reset();
        _events.ScheduleEvent(EVENT_BOARD, 300ms);
        _events.ScheduleEvent(EVENT_BOARD_CHECK, 2s);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }
    void DamageTaken(Unit* /*attacker*/, uint32& damage) override { damage = 0; }

    // Seat 4326 charms the rider: keep this AI (C86, as the caravan's ride 4)
    void OnCharmed(bool apply) override
    {
        if (!apply)
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_PLAYER_CONTROLLED);
    }

    Player* GetRider() const { return ObjectAccessor::GetPlayer(*me, _playerGUID); }
    bool IsRiding(Player* player) const { return player && player->GetVehicleBase() == me; }

    void Board()
    {
        Player* player = GetRider();
        if (!player || !player->IsInWorld() || !player->IsAlive() || player->GetVehicle() || player->GetExactDist(me) > 40.0f)
        {
            End(true);
            return;
        }
        PrepareForRide(player);
        // 65469's effect 0 has base points 0 ("any seat"); seat 4326 is neither enterable nor usable by override (C109), so
        // the seat is named (amount = seat + 1)
        player->CastCustomSpell(SPELL_RIDE_WIND_RIDER, SPELLVALUE_BASE_POINT0, 1, me, true);
        if (!IsRiding(player))
        {
            TC_LOG_ERROR("scripts", "npc_blastranaar_wind_rider: %s could not be seated", player->GetName().c_str());
            player->GetSession()->SendNotification("The wind rider could not take you. Speak with Thraka again.");
            End(true);
        }
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        Player* player = passenger->ToPlayer();
        if (!player || player->GetGUID() != _playerGUID)
            return;

        if (apply)
        {
            if (_boarded)
                return;
            _boarded = true;
            player->SetClientControl(me, false);
            // The bomb is the rider's spell (65489 has no SPELL_ATTR6_CAST_BY_CHARMER): the rider searches the targets, so it
            // must stand in phase 170 itself (Unit::SetPhased passes the player's phase on only if the charm came first)
            if (!me->IsPhased(PHASE_BLASTRANAAR))
                me->SetPhased(PHASE_BLASTRANAAR, true, true);
            // 65469's aura 261 also carries misc 2: PhaseMgr gives the player phaseMask 2 (PhaseMgr::RegisterPhasingAuraEffect,
            // PhaseData::SendPhaseMaskToPlayer), and the targets stand in mask 2 + phase 170. Unit::SetPhaseMask passes it on
            // only to units already controlled, so the rider takes the player's mask here too (fix round 1, item 1)
            if (me->GetPhaseMask() != player->GetPhaseMask())
                me->SetPhaseMask(player->GetPhaseMask(), true);
            _events.ScheduleEvent(EVENT_TAKE_OFF, 1500ms);
            _events.ScheduleEvent(EVENT_CHECK, 500ms);
            _events.ScheduleEvent(EVENT_CAP, Milliseconds(RiderCapMs));
            return;
        }

        // Off the seat: set down at the landing (ours), or anything else (death, logout, a teleport, a GM)
        player->SetClientControl(player, true);
        player->RemoveAurasDueToSpell(SPELL_RIDE_WIND_RIDER);
        if (!_ended && !_releasing)
            End(true);
    }

    void TakeOff()
    {
        std::vector<Position> path;
        path.push_back(me->GetPosition());
        for (Position const& point : RiderOutRoute)
            path.push_back(point);
        _takenOff = true;
        me->GetMotionMaster()->MoveSmoothPath(POINT_FLY_OUT, path.data(), path.size(), false, true);
    }

    void Return()
    {
        if (_returning || _ended)
            return;
        _returning = true;
        _circling = false;
        _events.CancelEvent(EVENT_TAKE_OFF);
        _events.CancelEvent(EVENT_START_CIRCLE);
        _events.CancelEvent(EVENT_CAP);

        // Still on the landing (Return to Base! in the first 1.5 s): set him down where he is (fix round 1, item 2)
        if (!_takenOff)
        {
            _events.ScheduleEvent(EVENT_SET_DOWN, 300ms);
            return;
        }

        std::vector<Position> path;
        BuildHomePath(me, RiderHomeRoute, std::extent<decltype(RiderHomeRoute)>::value, path);
        me->SetSpeed(MOVE_FLIGHT, RiderFlightRate, true);
        me->GetMotionMaster()->MoveSmoothPath(POINT_FLY_HOME, path.data(), path.size(), false, true);
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_RETURN && _boarded)
            Return();
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != EFFECT_MOTION_TYPE || _ended)
            return;
        // The next spline starts outside this movement generator's finalize (as the Gilneas hippogryph)
        if (id == POINT_FLY_OUT && !_returning)
            _events.ScheduleEvent(EVENT_START_CIRCLE, 100ms);
        else if (id == POINT_FLY_HOME && _returning)
            _events.ScheduleEvent(EVENT_SET_DOWN, 500ms);
    }

    // Ends the ride once. abort: the rider comes off where he is (rescued if in the air); otherwise he is on the landing.
    void End(bool abort)
    {
        if (_ended)
            return;
        _ended = true;
        _events.Reset();

        Player* player = GetRider();
        if (player)
        {
            _releasing = true;
            if (IsRiding(player))
                player->ExitVehicle();
            player->SetClientControl(player, true);
            player->RemoveAurasDueToSpell(SPELL_RIDE_WIND_RIDER);   // the phase-170 half of the ride (E.md claim 7)
            if (abort)
                RescueIfAirborne(player, RiderSafeSpot, 8.0f);
        }
        me->DespawnOrUnsummon(abort ? 0 : 1000);
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (!_ended)
            End(true);
    }

    // The player leaving the world unsummons his summons without the seat-exit order above; catch any unsummon
    void Unsummoned() override
    {
        if (!_ended)
        {
            _ended = true;
            if (Player* player = GetRider())
            {
                player->RemoveAurasDueToSpell(SPELL_RIDE_WIND_RIDER);
                RescueIfAirborne(player, RiderSafeSpot, 8.0f);
            }
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (_ended)
            return;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_BOARD:
                    Board();
                    break;
                case EVENT_BOARD_CHECK:
                    if (!_boarded)
                        End(true);
                    break;
                case EVENT_TAKE_OFF:
                    TakeOff();
                    break;
                case EVENT_START_CIRCLE:
                    _circling = true;
                    me->GetMotionMaster()->MoveCirclePath(RiderRingCenter.GetPositionX(), RiderRingCenter.GetPositionY(),
                        RiderRingCenter.GetPositionZ(), RiderRingRadius, false, RiderRingSteps, RiderRingSpeed);
                    break;
                case EVENT_CAP:
                    Return();
                    break;
                case EVENT_SET_DOWN:
                    End(false);
                    return;
                case EVENT_CHECK:
                {
                    Player* player = GetRider();
                    if (!player || !player->IsInWorld() || !player->IsAlive() || !IsRiding(player))
                    {
                        End(true);
                        return;
                    }
                    // Abandoned mid-flight: fly him home rather than drop him (ours). Completed: he flies on until he
                    // chooses Return to Base! (the sources make the return manual) or the cap.
                    if (player->GetQuestStatus(QUEST_BLASTRANAAR) == QUEST_STATUS_NONE)
                        Return();
                    _events.ScheduleEvent(EVENT_CHECK, 500ms);
                    break;
                }
                default:
                    break;
            }
            if (_ended)
                return;
        }
    }

private:
    EventMap _events;
    ObjectGuid _playerGUID;
    bool _boarded = false;
    bool _circling = false;
    bool _takenOff = false;
    bool _returning = false;
    bool _releasing = false;
    bool _ended = false;
};

// 28888 Blastranaar Explosive Impact (the missile of 65489 Throw Explosive): DUMMY + KNOCK_BACK_DEST on sentinels and throwers
// within 10 yd (conditions 13/3/28888). Each one struck counts for the rider (KILL_CREDIT 65530 / 65537 are the DBC's credit
// spells; the credit is given directly, as their effect does) and dies a second later by its own hand: no XP and no loot
// from level-40 sentinels, and a kill by the player would not add a second credit anyway. A target already struck is not
// struck again while it falls (marked NOT_SELECTABLE; a respawn resets the template flags).
class spell_blastranaar_explosive_impact : public SpellScript
{
    PrepareSpellScript(spell_blastranaar_explosive_impact);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* object)
        {
            Creature* target = object->ToCreature();
            return !target || !target->IsAlive() || target->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE)
                || (target->GetEntry() != NPC_ASTRANAAR_SENTINEL && target->GetEntry() != NPC_ASTRANAAR_THROWER);
        });
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Creature* target = GetHitCreature();
        Unit* caster = GetCaster();
        if (!target || !caster || !target->IsAlive() || target->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE))
            return;

        if (Player* player = caster->GetCharmerOrOwnerPlayerOrPlayerItself())
            if (player->GetQuestStatus(QUEST_BLASTRANAAR) == QUEST_STATUS_INCOMPLETE)
                player->KilledMonsterCredit(target->GetEntry());

        target->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        target->m_Events.AddLambdaEventAtOffset([target]()
        {
            if (target->IsAlive())
                target->Kill(target);
        }, DoomedKillDelayMs);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_blastranaar_explosive_impact::FilterTargets, EFFECT_ALL, TARGET_UNIT_DEST_AREA_ENTRY);
        OnEffectHitTarget += SpellEffectFn(spell_blastranaar_explosive_impact::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 65481 Return to Base! (spell 3 of the rider, DUMMY on self): "Instructs the Wind Rider to return to Hellscream's Watch" (wiki)
class spell_blastranaar_return_to_base : public SpellScript
{
    PrepareSpellScript(spell_blastranaar_return_to_base);

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        if (Creature* rider = GetCaster() ? GetCaster()->ToCreature() : nullptr)
            if (rider->GetEntry() == NPC_FURIOUS_WIND_RIDER && rider->IsAIEnabled)
                rider->AI()->DoAction(ACTION_RETURN);
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_blastranaar_return_to_base::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// ---------------------------------------------------------------------------------------------------------------------------
// 34322 Whirling Vortex (13888 / 13886)
// What the player sees (sourced: quest text, wiki Notes, comments 2010-11-24 / 2010-11-28 / 2011-03-20 quoted in F.md): he is
// "one with the whirling vortex", it carries him up to the skies over Thunder Peak and circles Lord Magmathar; his bar is 1
// Sky Lightning, 2 Vortex Vengeance, 3 Extinguish Flames (takes Lordly Immolate off), 5 Return to The Vortex; when Magmathar
// dies he is credited, and the vortex brings him back down to the southern edge, where he is set down at the sniffed "Teleport
// to Safety" spot (65235, both TDBs). The ascent and descent follow LoA's waypoint path 34322 (points 2-8 / 16-21), the circle
// its points 9-15 (centre and radius fitted). Ours: the credit on Magmathar's death by any of the rider's spells (the
// Lightning-only rule of 2011 is a retail bug, F.md), every vortex within 120 yd of Magmathar credited (retail 65236 hit the
// vortexes within 100 yd), the 4 min cap, a vortex that would die takes its rider home instead, the rescue of a rider who comes
// off in the air. Replaces the vortex's SmartAI (F-2: its path started before the charm and never moved).
// ---------------------------------------------------------------------------------------------------------------------------
static Position const VortexAscent[] =
{
    { 2563.00f, -1267.04f, 164.266f, 0.0f },
    { 2672.86f, -1172.51f, 219.757f, 0.0f },
    { 2837.34f, -1102.63f, 313.604f, 0.0f },
    { 3011.31f, -1046.85f, 435.522f, 0.0f },
    { 3099.62f, -1034.36f, 544.151f, 0.0f },
    { 3129.09f, -1119.99f, 628.206f, 0.0f },
    { 3158.91f, -1141.88f, 659.205f, 0.0f },
};
static Position const VortexDescent[] =
{
    { 3099.62f, -1034.36f, 544.151f, 0.0f },
    { 3011.31f, -1046.85f, 435.522f, 0.0f },
    { 2837.34f, -1102.63f, 313.604f, 0.0f },
    { 2672.86f, -1172.51f, 219.757f, 0.0f },
    { 2563.00f, -1267.04f, 164.266f, 0.0f },
    { 2502.28f, -1304.61f, 140.949f, 0.0f },
};
// Round Magmathar's own x,y (3165.5,-1076.1, z 629.2): at r 45 / z 660 the vortex stays 55 yd (3D) from his home, inside
// ThreatRadius 60, so a pause in the casting does not reset him (fix round 1; review M6, walk V3). Peak tops under the circle
// reach z 649 (internal notes ringcheck.py), 11 yd below.
static Position const VortexCircleCenter = { 3165.5f, -1076.1f, 660.0f, 0.0f };
static float const VortexCircleRadius    = 45.0f;
static uint8 const VortexCircleSteps     = 24;
static float const VortexCircleSpeed     = 8.0f;     // yd/s: a lap in ~35 s
static float const VortexFlightRate      = 3.0f;     // x 7 yd/s up and down (~40 s each way; template run speed 3)
static Position const VortexSafeSpot     = { 2495.64f, -1311.38f, 135.033f, 0.0f };   // 65235 Teleport to Safety (both TDBs)
static uint32 const VortexCapMs          = 7 * MINUTE * IN_MILLISECONDS;              // from boarding: ~50 s up + more than
                                                                                      // Magmathar's 300 s respawn, then home

struct npc_vortex_whirling_vortex : public ScriptedAI
{
    npc_vortex_whirling_vortex(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        if (!player)
        {
            me->DespawnOrUnsummon();
            return;
        }
        _playerGUID = player->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->setActive(true, ActiveFlags::Script);   // ~850 yd up to Magmathar
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->SetSpeed(MOVE_RUN, VortexFlightRate, true);
        me->SetSpeed(MOVE_FLIGHT, VortexFlightRate, true);
        _events.Reset();
        // 65186's vehicle summon makes the player cast 65187 at once (Spell::EffectSummonType): seated, or gone
        _events.ScheduleEvent(EVENT_BOARD_CHECK, 2s);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }       // never chase: the rider's spells start fights, the vortex keeps its course
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void OnCharmed(bool apply) override
    {
        if (!apply)
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_PLAYER_CONTROLLED);
    }

    // It can be worn down by Magmathar's fire, but it never falls out of the sky with its rider: it takes him home (ours)
    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (damage >= me->GetHealth())
        {
            damage = me->GetHealth() > 1 ? me->GetHealth() - 1 : 0;
            if (_boarded)
                Return();
        }
    }

    void SpellHit(Unit* /*caster*/, SpellInfo const* spell) override
    {
        if (spell->Id != SPELL_EXTINGUISH_FLAMES)
            return;
        me->RemoveAurasDueToSpell(SPELL_LORDLY_IMMOLATE);
        if (Player* player = GetRider())
            player->RemoveAurasDueToSpell(SPELL_LORDLY_IMMOLATE);
    }

    Player* GetRider() const { return ObjectAccessor::GetPlayer(*me, _playerGUID); }
    bool IsRiding(Player* player) const { return player && player->GetVehicleBase() == me; }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        Player* player = passenger->ToPlayer();
        if (!player || player->GetGUID() != _playerGUID)
            return;

        if (apply)
        {
            if (_boarded)
                return;
            _boarded = true;
            player->SetClientControl(me, false);
            // The bar is dead on the way up and down (65231 / 65216 / 65233 exclude this aura on their caster; wiki: Return
            // "only if you are already circling Lord Magmathar")
            me->CastSpell(me, SPELL_RIDE_UP_AND_DOWN, true);
            _events.ScheduleEvent(EVENT_TAKE_OFF, 1s);
            _events.ScheduleEvent(EVENT_CHECK, 500ms);
            _events.ScheduleEvent(EVENT_CAP, Milliseconds(VortexCapMs));
            return;
        }

        player->SetClientControl(player, true);
        if (!_ended && !_releasing)
            End(true);
    }

    void TakeOff()
    {
        std::vector<Position> path;
        path.push_back(me->GetPosition());
        for (Position const& point : VortexAscent)
            path.push_back(point);
        _takenOff = true;
        me->GetMotionMaster()->MoveSmoothPath(POINT_FLY_OUT, path.data(), path.size(), false, true);
    }

    void Return()
    {
        if (_returning || _ended)
            return;
        _returning = true;
        _events.CancelEvent(EVENT_TAKE_OFF);
        _events.CancelEvent(EVENT_START_CIRCLE);
        _events.CancelEvent(EVENT_CAP);
        _events.CancelEvent(EVENT_RETURN);

        // Not yet in the air: set down where he is (fix round 1, item 2)
        if (!_takenOff)
        {
            _events.ScheduleEvent(EVENT_SET_DOWN, 300ms);
            return;
        }

        me->CastSpell(me, SPELL_RIDE_UP_AND_DOWN, true);
        std::vector<Position> path;
        BuildHomePath(me, VortexDescent, std::extent<decltype(VortexDescent)>::value, path);
        me->SetSpeed(MOVE_FLIGHT, VortexFlightRate, true);
        me->GetMotionMaster()->MoveSmoothPath(POINT_FLY_HOME, path.data(), path.size(), false, true);
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_RETURN && _boarded)
            Return();
    }

    // Lord Magmathar died within 120 yd: the rider is credited and brought down 3 s later
    void SetData(uint32 id, uint32 value) override
    {
        if (id != DATA_MAGMATHAR_DIED || value != 1 || !_boarded || _ended || _credited)
            return;
        _credited = true;
        if (Player* player = GetRider())
            if (player->GetQuestStatus(QUEST_VORTEX_H) == QUEST_STATUS_INCOMPLETE || player->GetQuestStatus(QUEST_VORTEX_A) == QUEST_STATUS_INCOMPLETE)
                player->KilledMonsterCredit(NPC_LORD_MAGMATHAR_CREDIT);
        if (!_returning)
            _events.ScheduleEvent(EVENT_RETURN, 3s);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != EFFECT_MOTION_TYPE || _ended)
            return;
        if (id == POINT_FLY_OUT && !_returning)
            _events.ScheduleEvent(EVENT_START_CIRCLE, 100ms);
        else if (id == POINT_FLY_HOME && _returning)
            _events.ScheduleEvent(EVENT_SET_DOWN, 300ms);
    }

    void End(bool abort)
    {
        if (_ended)
            return;
        _ended = true;
        _events.Reset();

        if (Player* player = GetRider())
        {
            _releasing = true;
            if (IsRiding(player))
                player->ExitVehicle();
            player->SetClientControl(player, true);
            player->RemoveAurasDueToSpell(SPELL_LORDLY_IMMOLATE);
            // At the end of the descent: the sniffed safe spot (65235) a few yards away; on an early end only if in the air
            RescueIfAirborne(player, VortexSafeSpot, abort ? 10.0f : 0.0f);
        }
        me->DespawnOrUnsummon(abort ? 0 : 1000);
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (!_ended)
            End(true);
    }

    void Unsummoned() override
    {
        if (!_ended)
        {
            _ended = true;
            RescueIfAirborne(GetRider(), VortexSafeSpot, 10.0f);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (_ended)
            return;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_BOARD_CHECK:
                    if (!_boarded)
                        End(true);
                    break;
                case EVENT_TAKE_OFF:
                    TakeOff();
                    break;
                case EVENT_START_CIRCLE:
                    me->RemoveAurasDueToSpell(SPELL_RIDE_UP_AND_DOWN);
                    me->GetMotionMaster()->MoveCirclePath(VortexCircleCenter.GetPositionX(), VortexCircleCenter.GetPositionY(),
                        VortexCircleCenter.GetPositionZ(), VortexCircleRadius, false, VortexCircleSteps, VortexCircleSpeed);
                    break;
                case EVENT_CAP:
                case EVENT_RETURN:
                    Return();
                    break;
                case EVENT_SET_DOWN:
                    End(false);
                    return;
                case EVENT_CHECK:
                {
                    Player* player = GetRider();
                    if (!player || !player->IsInWorld() || !player->IsAlive() || !IsRiding(player))
                    {
                        End(true);
                        return;
                    }
                    _events.ScheduleEvent(EVENT_CHECK, 500ms);
                    break;
                }
                default:
                    break;
            }
            if (_ended)
                return;
        }
    }

private:
    EventMap _events;
    ObjectGuid _playerGUID;
    bool _boarded = false;
    bool _takenOff = false;
    bool _returning = false;
    bool _releasing = false;
    bool _credited = false;
    bool _ended = false;
};

// 65233 Return to The Vortex (spell 5 of the vortex, DUMMY on self): "Return to The Vortex at the southern edge" (wiki)
class spell_vortex_return_to_the_vortex : public SpellScript
{
    PrepareSpellScript(spell_vortex_return_to_the_vortex);

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        if (Creature* vortex = GetCaster() ? GetCaster()->ToCreature() : nullptr)
            if (vortex->GetEntry() == NPC_WHIRLING_VORTEX && vortex->IsAIEnabled)
                vortex->AI()->DoAction(ACTION_RETURN);
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_vortex_return_to_the_vortex::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// ---------------------------------------------------------------------------------------------------------------------------
// 34317 Freezing Surger (13884 Put Out The Fire; summoned by the owner's 65171 at Arctanus' option, SummonProperties 1801:
// ally guardian, slot 6)
// What the player sees (sourced: wiki buff tooltip of 65178 "You must stay within the bounds of Thunder Peak or you will lose
// your freezing surger"; reply 2010-07-09 "the ragers must attack you before the surger will fight"; 2011-06-12 "does very
// little damage"): the surger follows him, fights what fights him (and what he fights), casts Frostbolt (65172) and Chains of
// Ice (65173), and is gone when he leaves Thunder Peak, abandons the quest or hands it in. Replaces its SmartAI (fix round 1,
// item 5): it started aggressive (guardian of a player, TemporarySummon.cpp ~470) and pulled elites on its own; it stayed
// after abandon or outside Thunder Peak; and Arctanus' reward row despawned the surger closest to him, maybe someone else's.
// Ours: the 1 s owner check, the spell timers (as its SmartAI: Frostbolt 3 s then every 7 s, Chains 6 s then every 15 s).
// ---------------------------------------------------------------------------------------------------------------------------
enum FreezingSurger
{
    QUEST_PUT_OUT_THE_FIRE          = 13884,
    AREA_THUNDER_PEAK               = 4690,
    SPELL_FREEZING_SURGER_BUFF      = 65178,   // area aura on the owner (the tooltip)
    SPELL_SURGER_FROSTBOLT          = 65172,
    SPELL_SURGER_CHAINS_OF_ICE      = 65173,

    EVENT_SURGER_CHECK              = 1,
    EVENT_SURGER_FROSTBOLT,
    EVENT_SURGER_CHAINS,
};

struct npc_put_out_the_fire_freezing_surger : public ScriptedAI
{
    npc_put_out_the_fire_freezing_surger(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _ownerGUID = summoner->GetGUID();
        me->SetReactState(REACT_DEFENSIVE);
        DoCastSelf(SPELL_FREEZING_SURGER_BUFF, true);
        _events.Reset();
        _events.ScheduleEvent(EVENT_SURGER_CHECK, 1s);
    }

    Player* GetOwnerPlayer() const { return ObjectAccessor::GetPlayer(*me, _ownerGUID); }

    void JustEngagedWith(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_SURGER_FROSTBOLT, 3s);
        _events.ScheduleEvent(EVENT_SURGER_CHAINS, 6s);
    }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        me->RemoveAllAuras();
        me->CombatStop(true);
        me->GetThreatManager().ClearAllThreat();
        _events.CancelEvent(EVENT_SURGER_FROSTBOLT);
        _events.CancelEvent(EVENT_SURGER_CHAINS);
        DoCastSelf(SPELL_FREEZING_SURGER_BUFF, true);
        if (Player* owner = GetOwnerPlayer())
            me->GetMotionMaster()->MoveFollow(owner, PET_FOLLOW_DIST, PET_FOLLOW_ANGLE);
    }

    // Leaves when its reason goes: the owner gone, dead, outside Thunder Peak, or 13884 no longer in his log (abandoned or
    // handed in); otherwise helps him against what he fights or what fights him
    void Check()
    {
        Player* owner = GetOwnerPlayer();
        QuestStatus const status = owner ? owner->GetQuestStatus(QUEST_PUT_OUT_THE_FIRE) : QUEST_STATUS_NONE;
        if (!owner || !owner->IsInWorld() || !owner->IsAlive() || owner->GetMapId() != me->GetMapId()
            || owner->GetAreaId() != AREA_THUNDER_PEAK
            || (status != QUEST_STATUS_INCOMPLETE && status != QUEST_STATUS_COMPLETE))
        {
            me->DespawnOrUnsummon();
            return;
        }

        if (!me->IsInCombat() && owner->IsInCombat())
        {
            Unit* target = owner->GetVictim();
            if (!target || !target->IsAlive() || !me->IsValidAttackTarget(target))
                target = owner->getAttackerForHelper();
            if (target && target->IsAlive() && me->IsValidAttackTarget(target))
                AttackStart(target);
        }
        _events.ScheduleEvent(EVENT_SURGER_CHECK, 1s);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SURGER_CHECK:
                    Check();
                    if (!me->IsAlive() || me->IsDestroyedObject())
                        return;
                    break;
                case EVENT_SURGER_FROSTBOLT:
                    if (me->GetVictim())
                    {
                        DoCastVictim(SPELL_SURGER_FROSTBOLT);
                        _events.ScheduleEvent(EVENT_SURGER_FROSTBOLT, 7s);
                    }
                    break;
                case EVENT_SURGER_CHAINS:
                    if (me->GetVictim())
                    {
                        DoCastVictim(SPELL_SURGER_CHAINS_OF_ICE);
                        _events.ScheduleEvent(EVENT_SURGER_CHAINS, 15s);
                    }
                    break;
                default:
                    break;
            }
        }

        if (!UpdateVictim())
            return;
        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
    ObjectGuid _ownerGUID;
};

// ---------------------------------------------------------------------------------------------------------------------------
// 65115 Gift of the Earth (13880 Hot Lava; item 46352): DUMMY on gameobjects within 5 yd of the clicked spot (conditions
// 13/1/65115: 195002 / 195005), range 20, Thunder Peak only (AreaGroup 1423). Its base points name 65132 Gift of the Earth
// (3 s cast, ACTIVATE_OBJECT on gameobjects within 5 yd, same AreaGroup): the item starts that cast on the fissure.
// What the player sees (sourced: the quest text "Use the Gift of the Earth to fill 8 Lava Fissures"; comments 2011-12-16: a
// cast that can be cancelled, F.md F-3): he aims the item at a fissure, casts for 3 s, the fissure is filled and counts
// ("Lava fissures filled"). Ours: one fissure per use (the nearest to the spot); "filled" = the fissure and its lava (the
// linked trap 195005 beside it) vanish until their respawn (300 s), so a filled fissure can't be used again (65132's own
// activate action is not used). The fissures themselves can no longer be clicked: 195002 carries the TDB 4.4.2 lock 1835
// again (SQL of the same commit). Never ship that lock without this script.
// ---------------------------------------------------------------------------------------------------------------------------
static void KeepNearestFissure(std::list<WorldObject*>& targets, WorldLocation const* dest)
{
    targets.remove_if([](WorldObject* object)
    {
        GameObject* go = object->ToGameObject();
        return !go || go->GetEntry() != GO_LAVA_FISSURE || !go->isSpawned();
    });
    if (targets.size() < 2 || !dest)
        return;
    WorldObject* nearest = nullptr;
    for (WorldObject* target : targets)
        if (!nearest || target->GetExactDist(dest) < nearest->GetExactDist(dest))
            nearest = target;
    targets.clear();
    targets.push_back(nearest);
}

class spell_hot_lava_gift_of_the_earth : public SpellScript
{
    PrepareSpellScript(spell_hot_lava_gift_of_the_earth);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        KeepNearestFissure(targets, GetExplTargetDest());
    }

    // The 3 s cast starts after this instant spell has finished (a cast from inside its hit would meet it in progress)
    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        GameObject* fissure = GetHitGObj();
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!fissure || !player || player->GetQuestStatus(QUEST_HOT_LAVA) != QUEST_STATUS_INCOMPLETE)
            return;
        Position const spot = fissure->GetPosition();
        player->m_Events.AddLambdaEventAtOffset([player, spot]()
        {
            if (player->IsInWorld() && player->IsAlive() && player->GetQuestStatus(QUEST_HOT_LAVA) == QUEST_STATUS_INCOMPLETE)
                player->CastSpell(spot.GetPositionX(), spot.GetPositionY(), spot.GetPositionZ(), SPELL_GIFT_OF_THE_EARTH_CAST, false);
        }, 100);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_hot_lava_gift_of_the_earth::FilterTargets, EFFECT_0, TARGET_GAMEOBJECT_DEST_AREA);
        OnEffectHitTarget += SpellEffectFn(spell_hot_lava_gift_of_the_earth::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 65132 Gift of the Earth (the 3 s cast): the fissure is filled when the cast lands
class spell_hot_lava_gift_of_the_earth_cast : public SpellScript
{
    PrepareSpellScript(spell_hot_lava_gift_of_the_earth_cast);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        KeepNearestFissure(targets, GetExplTargetDest());
    }

    void HandleActivate(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        GameObject* fissure = GetHitGObj();
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!fissure || !player || fissure->GetEntry() != GO_LAVA_FISSURE || !fissure->isSpawned())
            return;
        if (player->GetQuestStatus(QUEST_HOT_LAVA) != QUEST_STATUS_INCOMPLETE)
            return;

        player->KillCreditGO(GO_LAVA_FISSURE, fissure->GetGUID());
        if (GameObject* lava = fissure->FindNearestGameObject(GO_LAVA_FISSURE_LAVA, 3.0f))
            if (lava->isSpawned())
                lava->SetLootState(GO_JUST_DEACTIVATED);
        fissure->SetLootState(GO_JUST_DEACTIVATED);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_hot_lava_gift_of_the_earth_cast::FilterTargets, EFFECT_0, TARGET_GAMEOBJECT_DEST_AREA);
        OnEffectHitTarget += SpellEffectFn(spell_hot_lava_gift_of_the_earth_cast::HandleActivate, EFFECT_0, SPELL_EFFECT_ACTIVATE_OBJECT);
    }
};

// ---------------------------------------------------------------------------------------------------------------------------
// A player who logged out on the wind rider or the vortex was saved where it flew (WorldSession::LogoutPlayer saves before the
// seat is left) and would log in high in the air. With the ride's quest in his log and well above the ground inside the
// ride's box, he is put at the ride's safe spot (ours; retail dropped him at a graveyard, 2025 comment).
// ---------------------------------------------------------------------------------------------------------------------------
struct RideBox
{
    float MinX, MaxX, MinY, MaxY;
    float MinHeight;
    Position const* SafeSpot;
};
static RideBox const BlastranaarBox = { 2600.0f, 3080.0f, -560.0f, -220.0f, 20.0f, &RiderSafeSpot };
static RideBox const VortexBox      = { 2470.0f, 3260.0f, -1330.0f, -980.0f, 25.0f, &VortexSafeSpot };

class player_ashenvale_vehicles_login : public PlayerScript
{
public:
    player_ashenvale_vehicles_login() : PlayerScript("player_ashenvale_vehicles_login") { }

    static bool HasInLog(Player* player, uint32 questId)
    {
        QuestStatus const status = player->GetQuestStatus(questId);
        return status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE;
    }

    void OnLogin(Player* player) override
    {
        if (player->GetMapId() != 1 || !player->IsAlive())
            return;

        RideBox const* box = nullptr;
        if (HasInLog(player, QUEST_BLASTRANAAR))
            box = &BlastranaarBox;
        else if (HasInLog(player, QUEST_VORTEX_H) || HasInLog(player, QUEST_VORTEX_A))
            box = &VortexBox;
        if (!box)
            return;
        float const x = player->GetPositionX(), y = player->GetPositionY();
        if (x < box->MinX || x > box->MaxX || y < box->MinY || y > box->MaxY)
            return;

        Position const safe = *box->SafeSpot;
        float const minHeight = box->MinHeight;
        player->m_Events.AddLambdaEventAtOffset([player, safe, minHeight]()
        {
            if (!player->IsInWorld() || !player->IsAlive() || player->IsBeingTeleported() || player->GetVehicle() || player->GetMapId() != 1)
                return;
            float const ground = player->GetMapHeight(player->GetPositionX(), player->GetPositionY(), player->GetPositionZ(), true, 1000.0f);
            if (ground <= INVALID_HEIGHT || player->GetPositionZ() - ground < minHeight)
                return;
            player->NearTeleportTo(safe.GetPositionX(), safe.GetPositionY(), safe.GetPositionZ(), safe.GetOrientation());
        }, 1000);
    }
};

void AddSC_ashenvale_vehicles()
{
    new creature_script<npc_blastranaar_thraka>("npc_blastranaar_thraka");
    new creature_script<npc_blastranaar_wind_rider>("npc_blastranaar_wind_rider");
    new spell_script<spell_blastranaar_explosive_impact>("spell_blastranaar_explosive_impact");
    new spell_script<spell_blastranaar_return_to_base>("spell_blastranaar_return_to_base");
    new creature_script<npc_vortex_whirling_vortex>("npc_vortex_whirling_vortex");
    new spell_script<spell_vortex_return_to_the_vortex>("spell_vortex_return_to_the_vortex");
    new creature_script<npc_put_out_the_fire_freezing_surger>("npc_put_out_the_fire_freezing_surger");
    new spell_script<spell_hot_lava_gift_of_the_earth>("spell_hot_lava_gift_of_the_earth");
    new spell_script<spell_hot_lava_gift_of_the_earth_cast>("spell_hot_lava_gift_of_the_earth_cast");
    new player_ashenvale_vehicles_login();
}

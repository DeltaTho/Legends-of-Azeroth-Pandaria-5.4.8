/*
 * Booty Bay attack events (The Cape of Stranglethorn, the Bloodsail arc II)
 *  - The Final Voyage of the Brashtide 26697: Kebok's Bold Wind Rider 43777 (free flight over Blackwater Cove), Throw Handbombs
 *    81886 -> 81885 on Brashtide Crewmen 43717 and Brashtide Attack Boats 43790, Return to Booty Bay 81887
 *  - Bloodsail's End 26703: Kebok's Brave Wind Rider 43855 to the relocated Crimson Veil; what follows Fleet Master Firallon's
 *    death (the cannon barrage, the knock-out, the wake-up in the inn) through Bloodsail's End: Spacer Aura 81986
 *  - The Damsel's (Bad) Luck 26700: the two ropes (43721 to the Damsel's Luck, 43722 back to Seahorn's ledge)
 *  - a player saved in the air over the cove, or on the Crimson Veil after Firallon, is set down safely at his next login
 *
 * Research: internal notes F2.md (event briefs EB1-EB3, M2-M4), plan.md section S8, tmp\gate\SP-2-notes.md.
 * What is sourced and what is ours is said at each script.
 */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "CombatAI.h"
#include "Vehicle.h"
#include "Player.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "TemporarySummon.h"
#include "WorldSession.h"
#include "Map.h"
#include "MapManager.h"
#include "PhaseMgr.h"

enum BootyBayBrashtide
{
    QUEST_FINAL_VOYAGE_OF_THE_BRASHTIDE = 26697,
    QUEST_BLOODSAILS_END                = 26703,
    QUEST_DOUBLERUM                     = 26678,   // its reward starts the attack phase (phase_definitions 5287/1)

    NPC_BRASHTIDE_CREWMAN               = 43717,
    NPC_BRASHTIDE_ATTACK_BOAT           = 43790,
    NPC_ROPE_BOARDING                   = 43721,   // 81783, the Blackwater Rope's (204585) rider: to the Damsel's Luck
    NPC_ROPE_DISEMBARKING               = 43722,   // 81784, the Bloodsail Rope's (204586) rider: back to Seahorn's ledge

    SPELL_EXPLOSIVES_EFFECT             = 81895,   // "Final Voyage of the Brashtide: Explosives Effect": INSTAKILL on self
    SPELL_WYVERN_EXIT                   = 81896,   // "Wyvern Exit Spell": TELEPORT, spell_target_position = Kebok's platform

    SPELL_BE_SUMMON_YELL                = 82026,   // summons the Booty Bay Cannoneer 43846 (private, 10 s): "All cannons!  Open fire..."
    SPELL_BE_SUMMON_EXPLOSION_SELF      = 81963,   // an Explosion Bunny 43798 at the player
    SPELL_BE_STUN_SELF                  = 81981,   // 5 s
    SPELL_BE_TELEPORT                   = 81991,   // to the bed beside the rogue trainer (spell_target_position)
    SPELL_BE_SLEEPING                   = 82054,   // 60 s
    SPELL_BE_SPACER                     = 81986,   // 6 s (+3 s loot window, ours)
    SPELL_ROPE_VISUAL                   = 81787,   // the rope's visual and 6 s stun

    TALK_BOLD_RIDER_RETURN              = 0,       // creature_text 43777 g0 (ours, no broadcast text): the leash warning

    EVENT_RIDER_BOARD                   = 1,
    EVENT_RIDER_NO_RIDER,
    EVENT_RIDER_CHECK,
    EVENT_BRAVE_TAKE_OFF,
    EVENT_BRAVE_DROP,
    EVENT_ROPE_SWING,
    EVENT_ROPE_LET_GO,
    EVENT_ROPE_NO_RIDER,

    POINT_BRAVE_DECK                    = 1,
    POINT_ROPE_LANDING                  = 2,
};

// 81909 81916 81918 81920-81926 "Bloodsail's End: Summon Explosion 01-10" (DB destinations on and around the relocated ship)
static uint32 const BloodsailsEndExplosions[] = { 81909, 81916, 81918, 81920, 81921, 81922, 81923, 81924, 81925, 81926 };

static uint32 const PhaseMaskBootyBayAttack     = 2;      // phase_definitions (5287, 1): the attack layer
static uint32 const PhaseMaskBootyBayCalm       = 4;      // phase_definitions (5287, 2): the level-85 bruisers, the Wild Shore fleet
static int32  const BarrageLootWindowMs         = 3000;   // after Firallon's death, before the cannons knock him out (ours)
static uint32 const AREA_BOOTY_BAY              = 35;
static uint32 const AREA_BLACKWATER_COVE        = 1578;

// Kebok's platform: where 81883 / 82051 put the wind riders (the UWOW/Legion row's spot beside Kebok, ours) and where 81896 sets
// a rider down
static Position const KebokPlatform             = { -14438.6f, 522.559f, 26.579f, 0.58f };
// The relocated Crimson Veil (ship GO 204567, phaseMask 2) and the reach that covers it from bow to stern (the hull runs about
// 40 yd each way from its centre; the phase-2 Firallon, guid 3157200, stands in its stern cabin: ours pending Q10)
static Position const CrimsonVeilCentre         = { -14249.1f, 671.25f, 7.868f };
static float    const CrimsonVeilRange          = 50.0f;
// The bed beside the rogue trainer Ian Strom (mop's old teleport target; spell_target_position 81991)
static Position const InnBed                    = { -14451.7f, 508.069f, 21.7682f, 0.0f };

// Blackwater Cove as the Bold Wind Rider's leash (ours: the harbour with every attack boat's path and every crewman inside)
static float const CoveMinX = -14520.0f, CoveMaxX = -13780.0f, CoveMinY = 360.0f, CoveMaxY = 960.0f;
static uint32 const RiderLeashSeconds           = 10;
static uint32 const RiderQuestDoneSeconds       = 3;
static float  const BoldRiderFlightSpeed        = 2.5f;   // x7 yd/s (ours)
static float  const BraveRiderFlightSpeed       = 2.0f;   // x7 yd/s: about 20 s to the ship (ours)
static float  const InTheAirYd                  = 10.0f;

// The Brave Wind Rider's flight from Kebok's platform to the main deck of the relocated Crimson Veil (ours: every leg under 100 yd,
// above the tavern roofs; the drop 2 yd above the deck amidships, from where the cabin is one deck down at the stern)
static Position const BraveRiderPath[] =
{
    { -14432.0f, 530.0f, 40.0f },
    { -14392.0f, 574.0f, 46.0f },
    { -14330.0f, 628.0f, 40.0f },
    { -14284.0f, 664.0f, 26.0f },
};
static Position const CrimsonVeilDeckHover      = { -14256.24f, 680.90f, 15.37f };

// The ropes of The Damsel's (Bad) Luck (ours: the Damsel's main deck beside the Bloodsail Rope 204586, mapped from the ship GO
// 204565; back to the Blackwater Rope 204585 on Seahorn's ledge)
static Position const DamselsLuckDeck           = { -14380.76f, 485.53f, 12.95f };
static Position const SeahornsLedge             = { -14436.6f, 472.639f, 15.3363f };
static float  const RopeSwingSpeedXY            = 25.0f;
static float  const RopeSwingSpeedZ             = 15.0f;

static bool InBlackwaterCove(WorldObject const* obj)
{
    return obj->GetMapId() == 0 && obj->GetPositionX() >= CoveMinX && obj->GetPositionX() <= CoveMaxX
        && obj->GetPositionY() >= CoveMinY && obj->GetPositionY() <= CoveMaxY;
}

static bool InTheAir(Unit const* unit)
{
    float const below = unit->GetMap()->GetWaterOrGroundLevel(unit->GetPhaseMask(), unit->GetPositionX(), unit->GetPositionY(), unit->GetPositionZ());
    return below <= INVALID_HEIGHT || unit->GetPositionZ() - below > InTheAirYd;
}

// Gravity back once the player is set down: sent twice, as his own movement packets replace the server's flags (as
// zone_burning_steppes_assault.cpp RestoreGravityLater). Not while he rides or flies on his own
static void RestoreGravityLater(Player* player)
{
    for (uint32 delay : { 100, 1500 })
        player->m_Events.AddLambdaEventAtOffset([player]()
        {
            if (!player->IsInWorld() || player->GetVehicle() || player->IsInFlight() || player->HasAuraType(SPELL_AURA_FLY)
                || player->HasAuraType(SPELL_AURA_MOD_INCREASE_MOUNTED_FLIGHT_SPEED))
                return;

            if (!player->SetDisableGravity(false))
                player->SetDisableGravity(false, true);
        }, delay);
}

// Off the wind rider and back on Kebok's platform (81896 "Wyvern Exit Spell"). The player is taken off first and held hovering:
// a teleport in the tick of a vehicle exit leaves the client's view in the vehicle (zone_burning_steppes_assault.cpp
// SendBackToCamp); the teleport follows 300 ms later. The rider is his minion and goes 1 ms after he leaves it (Unit::_ExitVehicle).
// The exit calls the rider's PassengerBoarded(false), which would send him a second time: not while this one runs
static thread_local bool SendingToKebok = false;

static void SendToKebok(Player* player)
{
    if (SendingToKebok || !player->IsAlive() || !player->IsInWorld())
        return;

    if (player->GetVehicle())
    {
        SendingToKebok = true;
        player->ExitVehicle();
        SendingToKebok = false;
    }

    player->SetDisableGravity(true);
    player->m_Events.AddLambdaEventAtOffset([player]()
    {
        if (!player->IsInWorld() || player->GetSession()->PlayerLogout())
            return;

        if (player->IsAlive() && !player->GetVehicle() && !player->IsBeingTeleported() && player->GetMapId() == 0)
            player->CastSpell(player, SPELL_WYVERN_EXIT, true);
        player->RemoveAurasDueToSpell(VEHICLE_SPELL_PARACHUTE);
        RestoreGravityLater(player);
    }, 300);
}

// The vehicle summons (81883 / 82051, SummonProperties 161) seat the caster with the hardcoded ride on "any seat"
// (46598 base points 0 -> seat -1, AuraEffect::HandleAuraControlVehicle), which only takes a seat with CAN_ENTER_OR_EXIT or a
// forced-use flag (Vehicle::AddPassenger). Seats 8272 (vehicle 991) and 8316 (vehicle 1000) have neither, so nobody would be
// seated: the stale ride aura is taken off and the player is put in seat 0 by name
static void SeatSummoner(Creature* vehicle, Player* player)
{
    if (player->GetVehicleBase() == vehicle || !player->IsAlive())
        return;

    vehicle->RemoveAurasDueToSpell(VEHICLE_SPELL_RIDE_HARDCODED, player->GetGUID());
    player->EnterVehicle(vehicle, 0, true);
}

/*######
## 43777 Bold Wind Rider (vehicle 991, seat 8272: CAN_CONTROL + CAN_CAST; summoned by 81883 from Kebok's gossip option 0)
## What the player sees (sources: quest text "you can attack from the skies ... Kebok ... his bravest wind rider. Bring a couple
## armloads of handbombs"; comments 2011-03-17 [+31] "he will fly you around so that you can sink the boats", 2014-08-27 [+3] "I flew
## around for 5 minutes trying to chuck as many bombs"; Wowhead 43777 abilities 81886 / 81887; DBC): a wind rider appears on
## Kebok's platform with him on its back; he flies it freely over Blackwater Cove (user question Q9, default free flight with a
## harbour leash; the DBC seat is player-steered) with an action bar of Throw Handbombs (81886: a missile at the point he aims,
## 81885 on the crewmen and attack boats in 10 yd, spell_booty_bay_explosives_impact) and Return to Booty Bay (81887).
## Ours: the flight speed, the leash box and its warning text, the return 3 s after the quest is complete or dropped, the rider's
## health (his own maximum, so a stray hit does not drop him into the sea).
## Ends: Return, the leash, the quest done or dropped (all: set down on Kebok's platform, SendToKebok), his death or logout (the
## rider is his minion: Unit::_ExitVehicle / the summon goes with him). A logout in the air is caught at the next login
## (player_booty_bay_brashtide_login).
######*/
struct npc_booty_bay_bold_wind_rider : public VehicleAI
{
    npc_booty_bay_bold_wind_rider(Creature* creature) : VehicleAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner ? summoner->ToPlayer() : nullptr;
        if (!player)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _playerGUID = player->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetLevel(player->GetLevel());
        me->SetMaxHealth(std::max<uint32>(player->GetMaxHealth(), 1));
        me->SetHealth(me->GetMaxHealth());
        me->SetSpeed(MOVE_FLIGHT, BoldRiderFlightSpeed);
        me->SetSpeed(MOVE_RUN, BoldRiderFlightSpeed);
        me->SetFlying(true);
        me->SetCanFly(true);

        _events.ScheduleEvent(EVENT_RIDER_BOARD, 200ms);
        _events.ScheduleEvent(EVENT_RIDER_NO_RIDER, 3s);
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (passenger->GetGUID() != _playerGUID)
            return;

        Player* player = passenger->ToPlayer();
        if (!player)
            return;

        if (apply)
        {
            _seated = true;
            _events.CancelEvent(EVENT_RIDER_BOARD);
            _events.CancelEvent(EVENT_RIDER_NO_RIDER);
            _events.ScheduleEvent(EVENT_RIDER_CHECK, 1s);

            // Flight for the controlling client: CAN_FLY is sent again now that his client moves the rider (Unit::SetCanFly then
            // also sends ALWAYS_ALLOW_PITCHING), as zone_burning_steppes_assault.cpp does with its flight aura
            me->SetFlying(true);
            me->RemoveUnitMovementFlag(MOVEMENTFLAG_CAN_FLY);
            me->SetCanFly(true);
            me->SetAlwaysAllowPitching(true);
            return;
        }

        if (!_seated)
            return;
        _seated = false;
        _events.Reset();

        // Off by some other way than SendToKebok (which teleports him): not into the sea, or onto a roof, from 50 yd up
        if (!player->IsInWorld() || player->GetSession()->PlayerLogout() || !player->IsAlive() || player->IsBeingTeleported())
            return;
        if (InTheAir(player))
            SendToKebok(player);
    }

    // VehicleAIBase::OnCharmed(false) hides the vehicle and despawns it 5 s after its controller leaves; the rider is his minion and
    // goes with him anyway (Unit::_ExitVehicle)
    void OnCharmed(bool /*apply*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
            if (!player || !player->IsInWorld())
            {
                me->DespawnOrUnsummon();
                return;
            }

            switch (eventId)
            {
                case EVENT_RIDER_BOARD:
                    SeatSummoner(me, player);
                    break;
                case EVENT_RIDER_NO_RIDER:
                    if (!_seated)
                    {
                        TC_LOG_ERROR("scripts", "npc_booty_bay_bold_wind_rider: %s could not be seated; the rider goes", player->GetName().c_str());
                        me->DespawnOrUnsummon();
                        return;
                    }
                    break;
                case EVENT_RIDER_CHECK:
                    if (Check(player))
                        _events.ScheduleEvent(EVENT_RIDER_CHECK, 1s);
                    break;
                default:
                    break;
            }
        }
    }

private:
    // Once a second while he rides: the quest done or dropped, then the leash
    bool Check(Player* player)
    {
        if (player->GetVehicleBase() != me)
            return false;

        if (player->GetQuestStatus(QUEST_FINAL_VOYAGE_OF_THE_BRASHTIDE) != QUEST_STATUS_INCOMPLETE)
        {
            if (++_questDoneSeconds >= RiderQuestDoneSeconds)
            {
                SendToKebok(player);
                return false;
            }
            return true;
        }
        _questDoneSeconds = 0;

        // The cove's own areas: over area 5287 itself the zone resolves to 5339 (Map::GetZoneId), where no attack phase definition
        // applies and every crewman and boat would vanish
        uint32 const area = me->GetAreaId();
        if (InBlackwaterCove(me) && (area == AREA_BOOTY_BAY || area == AREA_BLACKWATER_COVE))
        {
            _warned = false;
            _outsideSeconds = 0;
            return true;
        }

        if (!_warned)
        {
            _warned = true;
            _outsideSeconds = 0;
            Talk(TALK_BOLD_RIDER_RETURN, player);
            return true;
        }

        if (++_outsideSeconds >= RiderLeashSeconds)
        {
            SendToKebok(player);
            return false;
        }
        return true;
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    uint32 _outsideSeconds = 0;
    uint32 _questDoneSeconds = 0;
    bool _seated = false;
    bool _warned = false;
};

// 81885 - Final Voyage of the Brashtide: Explosives Impact (from Throw Handbombs 81886; caster = the Bold Wind Rider). Targets: the
// Brashtide Crewmen and Attack Boats within 10 yd of the impact (conditions source 13: effects 0 and 2 on 43717 / 43790, the
// knock-back effect 1 on 43717 only). Each one hit counts for the rider's quest and dies in the explosion (81895, its own
// "Explosives Effect"). The credit is given here, not by the kill: the rider flies far above the core's group-reward distance, and
// the kill is the target's own. A crewman sitting in an attack boat is not thrown out of it (he dies with the boat or by the bomb).
// Sourced: the objectives (85 crewmen, 6 boats), the bombs, the knock-back (DBC). Ours: one bomb = one credit per target, at once.
class spell_booty_bay_explosives_impact : public SpellScript
{
    PrepareSpellScript(spell_booty_bay_explosives_impact);

    void HandleCredit(SpellEffIndex /*effIndex*/)
    {
        Creature* target = GetHitCreature();
        if (!target || !target->IsAlive())
            return;

        uint32 const entry = target->GetEntry();
        if (entry != NPC_BRASHTIDE_CREWMAN && entry != NPC_BRASHTIDE_ATTACK_BOAT)
            return;

        Player* rider = GetCaster()->GetCharmerOrOwnerPlayerOrPlayerItself();

        // A boat goes down with its crew (Unit::_ExitVehicle kills its accessories): the crewmen seated in it count first, or a
        // boat hit before them (the targets come in no fixed order) would leave them dead without credit
        if (entry == NPC_BRASHTIDE_ATTACK_BOAT)
            if (Vehicle* boat = target->GetVehicleKit())
                for (auto const& seat : boat->Seats)
                    if (Creature* crewman = ObjectAccessor::GetCreature(*target, seat.second.Passenger.Guid))
                        if (crewman->IsAlive() && crewman->GetEntry() == NPC_BRASHTIDE_CREWMAN)
                            Explode(rider, crewman);

        Explode(rider, target);
    }

    static void Explode(Player* rider, Creature* target)
    {
        if (rider && rider->GetQuestStatus(QUEST_FINAL_VOYAGE_OF_THE_BRASHTIDE) == QUEST_STATUS_INCOMPLETE)
            rider->KilledMonsterCredit(target->GetEntry(), target->GetGUID());

        target->CastSpell(target, SPELL_EXPLOSIVES_EFFECT, true);
    }

    void HandleKnockBack(SpellEffIndex effIndex)
    {
        if (Unit* target = GetHitUnit())
            if (target->GetVehicle())
                PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_booty_bay_explosives_impact::HandleCredit, EFFECT_0, SPELL_EFFECT_DUMMY);
        OnEffectHitTarget += SpellEffectFn(spell_booty_bay_explosives_impact::HandleKnockBack, EFFECT_1, SPELL_EFFECT_KNOCK_BACK_DEST);
    }
};

// 81887 - Return to Booty Bay (the Bold Wind Rider's second button). Its one effect aims at target 105, which this core does not
// select (TARGET_SELECT_CATEGORY_NYI), so the spell itself does nothing: the return is done in its cast check, which runs whenever
// the button is pressed, and the cast is then dropped silently - it does not depend on the spell going off. The rider's rider is
// set down on Kebok's platform (Wowhead 43777 abilities; the destination ours)
class spell_booty_bay_return_to_booty_bay : public SpellScript
{
    PrepareSpellScript(spell_booty_bay_return_to_booty_bay);

    SpellCastResult CheckReturn()
    {
        Unit* caster = GetCaster();
        Player* rider = caster->GetCharmerOrOwnerPlayerOrPlayerItself();
        if (rider && rider->GetVehicleBase() == caster)
            SendToKebok(rider);
        return SPELL_FAILED_DONT_REPORT;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_booty_bay_return_to_booty_bay::CheckReturn);
    }
};

/*######
## 43855 Brave Wind Rider (vehicle 1000, seat 8316: a passenger seat; summoned by 82051 from Kebok's gossip option 1)
## What the player sees (sources: quest text "Speak with Kebok again to get a wind rider. I'll try to hold off the cannonfire while
## you're on board"; comments 2013-09-29 "When I take the windrider and arrive on the Crimson Veil", 2011-03-05 "when I was
## dismounted from the windrider"; DBC 82051): a wind rider appears on Kebok's platform with him on its back and carries him over
## the cove to the Crimson Veil in the bay, where it sets him down on the deck and flies off (despawns).
## Ours: the route, the speed and the drop point (BraveRiderPath, CrimsonVeilDeckHover). He cannot steer or leave it; if he is
## taken off before the ship (not a logout, death or teleport), he is set down on Kebok's platform instead of falling.
######*/
struct npc_booty_bay_brave_wind_rider : public VehicleAI
{
    npc_booty_bay_brave_wind_rider(Creature* creature) : VehicleAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner ? summoner->ToPlayer() : nullptr;
        if (!player)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _playerGUID = player->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetSpeed(MOVE_FLIGHT, BraveRiderFlightSpeed);
        me->SetSpeed(MOVE_RUN, BraveRiderFlightSpeed);
        me->SetFlying(true);
        me->SetCanFly(true);

        _events.ScheduleEvent(EVENT_RIDER_BOARD, 200ms);
        _events.ScheduleEvent(EVENT_RIDER_NO_RIDER, 3s);
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (passenger->GetGUID() != _playerGUID)
            return;

        Player* player = passenger->ToPlayer();
        if (!player)
            return;

        if (apply)
        {
            if (_seated)
                return;
            _seated = true;
            _events.CancelEvent(EVENT_RIDER_BOARD);
            _events.CancelEvent(EVENT_RIDER_NO_RIDER);
            _events.ScheduleEvent(EVENT_BRAVE_TAKE_OFF, 1500ms);
            return;
        }

        _events.Reset();
        if (_dropped)
            return;
        _dropped = true;

        if (!player->IsInWorld() || player->GetSession()->PlayerLogout() || !player->IsAlive() || player->IsBeingTeleported())
            return;
        if (InTheAir(player))
            SendToKebok(player);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == EFFECT_MOTION_TYPE && id == POINT_BRAVE_DECK && !_dropped)
            _events.ScheduleEvent(EVENT_BRAVE_DROP, 500ms);
    }

    void OnCharmed(bool /*apply*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
            if (!player || !player->IsInWorld())
            {
                me->DespawnOrUnsummon();
                return;
            }

            switch (eventId)
            {
                case EVENT_RIDER_BOARD:
                    SeatSummoner(me, player);
                    break;
                case EVENT_RIDER_NO_RIDER:
                    if (!_seated)
                    {
                        TC_LOG_ERROR("scripts", "npc_booty_bay_brave_wind_rider: %s could not be seated; the rider goes", player->GetName().c_str());
                        me->DespawnOrUnsummon();
                        return;
                    }
                    break;
                case EVENT_BRAVE_TAKE_OFF:
                {
                    std::vector<Position> path;
                    path.push_back(me->GetPosition());
                    for (Position const& point : BraveRiderPath)
                        path.push_back(point);
                    path.push_back(CrimsonVeilDeckHover);
                    me->GetMotionMaster()->Clear();
                    me->GetMotionMaster()->MoveSmoothPath(POINT_BRAVE_DECK, path.data(), path.size(), false, true);
                    break;
                }
                case EVENT_BRAVE_DROP:
                    // He gets off over the deck and drops the last 2 yd onto it; the rider (his minion) goes with that
                    _dropped = true;
                    if (player->GetVehicleBase() == me)
                        player->ExitVehicle();
                    me->DespawnOrUnsummon(1000);
                    return;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
    ObjectGuid _playerGUID;
    bool _seated = false;
    bool _dropped = false;
};

/*######
## 81986 - Bloodsail's End: Spacer Aura (6 s): what follows Fleet Master Firallon's death
## What the player sees (sources: comments 2011-04-05 [+28] "When he dies, Revilgaz orders the cannons to let loose at the ship,
## which knocks you down and out. The game then ports you to standing on a bed beside the rogue trainer", 2011-03-23 reply "shortly
## after you've killed firallon ... there's an explosion that teleports you ... If you don't act fast, you can't loot firallon",
## 2012-01-26 [+18] the phase ends "the moment Firallion is killed and you are teleported back"; completion text "We found you
## bobbing in the harbor"; the DBC block 81909-82054): a cannoneer yells "All cannons!  Open fire on the Crimson Veil!" (82026,
## the Booty Bay Cannoneer 43846, a private summon), explosions burst on the ship (81909-81926, 81963: Explosion Bunnies 43798
## casting 81912 Huge Explosion), he is stunned (81981, 5 s); after the 6 s spacer he wakes in a bed beside the rogue trainer
## (81991) and sleeps on for a minute (82054). The cannons open 3 s after the death, so the killer can loot Firallon first ("If you
## don't act fast, you can't loot firallon"; the spacer is lengthened by those 3 s, ours); once he is ported he never sees this
## Firallon again (mask 2), so what he did not loot is lost. The ship and the attack stay in sight until he is ported, though the quest is
## complete at the credit and the attack phase ends with it (F2-E, condition type 28): his phase mask keeps the attack layer for
## these 6 s and is recalculated after the port.
## Who: the phase-2 Firallon's (guid 3157200) death row casts it from every player of his loot group (SmartAI 2546 id 2, cross
## cast); it takes only for one who has Bloodsail's End complete and stands on the ship (within 50 yd of its centre): a friend
## elsewhere or a rep farmer is neither ported nor knocked out (the old row teleported the whole party, anywhere on the map).
## Ours: the 50 yd, the explosion spots, the phase hold (the attack mask he had: 3, not 7 with the calm layer), the 3 s, the order.
######*/
class spell_booty_bay_bloodsails_end_spacer : public SpellScript
{
    PrepareSpellScript(spell_booty_bay_bloodsails_end_spacer);

    SpellCastResult CheckCast()
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player || player->GetMapId() != 0 || player->GetQuestStatus(QUEST_BLOODSAILS_END) != QUEST_STATUS_COMPLETE
            || player->GetExactDist2d(CrimsonVeilCentre.GetPositionX(), CrimsonVeilCentre.GetPositionY()) > CrimsonVeilRange)
            return SPELL_FAILED_DONT_REPORT;
        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_booty_bay_bloodsails_end_spacer::CheckCast);
    }
};

class spell_booty_bay_bloodsails_end_spacer_aura : public AuraScript
{
    PrepareAuraScript(spell_booty_bay_bloodsails_end_spacer_aura);

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;

        // The credit has just ended the attack phase for him (PhaseMgr, on the quest change): the attack mask he had comes back until
        // the port (the attack layer on, the calm layer - level-85 bruisers, the fleet - off again)
        uint32 const held = (player->GetPhaseMask() & ~PhaseMaskBootyBayCalm) | PhaseMaskBootyBayAttack;
        if (held != player->GetPhaseMask())
            player->SetPhaseMask(held, true);

        // A loot window first, then the cannons
        GetAura()->SetMaxDuration(GetAura()->GetMaxDuration() + BarrageLootWindowMs);
        GetAura()->SetDuration(GetAura()->GetMaxDuration());
        player->m_Events.AddLambdaEventAtOffset([player]()
        {
            if (!player->IsInWorld() || !player->IsAlive() || !player->HasAura(SPELL_BE_SPACER))
                return;

            player->CastSpell(player, SPELL_BE_SUMMON_YELL, true);
            player->CastSpell(player, SPELL_BE_SUMMON_EXPLOSION_SELF, true);
            for (uint32 spellId : BloodsailsEndExplosions)
                player->CastSpell(player, spellId, true);
            player->CastSpell(player, SPELL_BE_STUN_SELF, true);
        }, BarrageLootWindowMs);
    }

    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsInWorld() || player->GetSession()->PlayerLogout())
            return;

        if (GetTargetApplication()->GetRemoveMode() == AURA_REMOVE_BY_DEATH || !player->IsAlive())
        {
            player->GetPhaseMgr().NotifyStoresReloaded();
            return;
        }

        // Expired, or cancelled by hand: ported to the inn either way, so nobody is left on a ship that is about to vanish
        player->RemoveAurasDueToSpell(SPELL_BE_STUN_SELF);
        player->CastSpell(player, SPELL_BE_TELEPORT, true);
        player->CastSpell(player, SPELL_BE_SLEEPING, true);

        // The phase mask of definitions and auras again (the attack layer goes, F2-E), once the near teleport is done
        player->m_Events.AddLambdaEventAtOffset([player]()
        {
            if (player->IsInWorld())
                player->GetPhaseMgr().NotifyStoresReloaded();
        }, 1000);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_booty_bay_bloodsails_end_spacer_aura::HandleApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_booty_bay_bloodsails_end_spacer_aura::HandleRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

/*######
## 43721 / 43722 Rope (vehicle 985, seat 8261: a passenger seat with a forced-use flag, so the summon's hardcoded ride takes it)
## What the player sees (sources: quest text; comments 2010-11-25 [+30] "Use the ropes on the ground next to Fleet Master Seahorn to
## swing over. When you want to leave the boat, use the ropes on the deck to swing back", 2010-11-27 [+17] "click on the rope on
## the deck and you will swing over like Tarzan"; DBC 81785 / 81786 -> 81783 / 81784 + 81787): a click on the Blackwater Rope on
## Seahorn's ledge (204585, only in the attack: F2-L) seats him on a rope (43721) that swings him across onto the deck of the
## Damsel's Luck and lets go; the Bloodsail Rope on the deck (204586) swings him back the same way (43722). 81787 stuns him for its
## 6 s with the rope visual, as the DBC has it.
## Ours: the landing points, the arc (a jump of the rope with him on it), 43722 made a vehicle (985, as 43721; mop's has none).
######*/
struct npc_booty_bay_damsel_rope : public VehicleAI
{
    npc_booty_bay_damsel_rope(Creature* creature) : VehicleAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner ? summoner->ToPlayer() : nullptr;
        if (!player)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _playerGUID = player->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        _events.ScheduleEvent(EVENT_ROPE_NO_RIDER, 3s);
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (passenger->GetGUID() != _playerGUID)
            return;

        if (apply)
        {
            if (_seated)
                return;
            _seated = true;
            _events.CancelEvent(EVENT_ROPE_NO_RIDER);
            _events.ScheduleEvent(EVENT_ROPE_SWING, 300ms);
            return;
        }

        // Off the rope (landed, or a logout, death or teleport on the way): it goes (his minion)
        _events.Reset();
        _done = true;
        me->DespawnOrUnsummon(500);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == EFFECT_MOTION_TYPE && id == POINT_ROPE_LANDING && !_done)
            _events.ScheduleEvent(EVENT_ROPE_LET_GO, 200ms);
    }

    void OnCharmed(bool /*apply*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
            if (!player || !player->IsInWorld())
            {
                me->DespawnOrUnsummon();
                return;
            }

            switch (eventId)
            {
                case EVENT_ROPE_NO_RIDER:
                    if (!_seated)
                    {
                        me->DespawnOrUnsummon();
                        return;
                    }
                    break;
                case EVENT_ROPE_SWING:
                {
                    Position const& dest = me->GetEntry() == NPC_ROPE_BOARDING ? DamselsLuckDeck : SeahornsLedge;
                    me->GetMotionMaster()->Clear();
                    me->GetMotionMaster()->MoveJump(dest, RopeSwingSpeedXY, RopeSwingSpeedZ, POINT_ROPE_LANDING);
                    break;
                }
                case EVENT_ROPE_LET_GO:
                    _done = true;
                    if (player->GetVehicleBase() == me)
                        player->ExitVehicle();
                    // 81787's 6 s outlast the ~2.3 s swing: not frozen on landing among the corsairs
                    player->RemoveAurasDueToSpell(SPELL_ROPE_VISUAL);
                    me->DespawnOrUnsummon(500);
                    return;
                default:
                    break;
            }
        }
    }

private:
    EventMap _events;
    ObjectGuid _playerGUID;
    bool _seated = false;
    bool _done = false;
};

// A player saved in the air over Blackwater Cove (on either wind rider: both go at the logout, his summons) would fall at the next
// login, onto the roofs of Booty Bay as easily as into the sea; one saved on the Crimson Veil during Bloodsail's End's six seconds
// (the spacer is not saved) would stand in the sea with the ship gone. Before he enters the world he is moved: from the air over
// the cove (more than 10 yd above ground or water) to Kebok's platform when The Final Voyage or Bloodsail's End is in his log; from
// the ship (within 50 yd of its centre) to the inn bed when Bloodsail's End is complete. Not one on his own mount or flight form.
// The attack's ships (phaseMask 2) count as ground for a player in the attack (Doublerum rewarded, Bloodsail's End not complete or
// rewarded), so one who logged out on the Damsel's Luck or the Crimson Veil stays there.
// As player_searing_gorge_cauldron_flight. Ours.
class player_booty_bay_brashtide_login : public PlayerScript
{
public:
    player_booty_bay_brashtide_login() : PlayerScript("player_booty_bay_brashtide_login") { }

    void OnLoadFromDB(Player* player) override
    {
        if (player->GetMapId() != 0 || !InBlackwaterCove(player))
            return;

        QuestStatus const voyage = player->GetQuestStatus(QUEST_FINAL_VOYAGE_OF_THE_BRASHTIDE);
        QuestStatus const end = player->GetQuestStatus(QUEST_BLOODSAILS_END);
        if (voyage != QUEST_STATUS_INCOMPLETE && voyage != QUEST_STATUS_COMPLETE && end != QUEST_STATUS_INCOMPLETE && end != QUEST_STATUS_COMPLETE)
            return;

        if (player->HasAuraType(SPELL_AURA_MOUNTED) || player->HasAuraType(SPELL_AURA_FLY)
            || player->HasAuraType(SPELL_AURA_MOD_INCREASE_MOUNTED_FLIGHT_SPEED))
            return;

        Position const pos = player->GetPosition();
        if (end == QUEST_STATUS_COMPLETE && pos.GetExactDist2d(CrimsonVeilCentre.GetPositionX(), CrimsonVeilCentre.GetPositionY()) <= CrimsonVeilRange)
        {
            TC_LOG_DEBUG("scripts", "player_booty_bay_brashtide_login: %s logged in on the Crimson Veil after Firallon, moved to the inn",
                player->GetName().c_str());
            player->Relocate(InnBed);
            player->SetFallInformation(0, InnBed.GetPositionZ());
            return;
        }

        Map* map = sMapMgr->FindBaseNonInstanceMap(0);
        if (!map)
            return;
        bool const inAttack = player->GetQuestRewardStatus(QUEST_DOUBLERUM) && end != QUEST_STATUS_COMPLETE
            && !player->GetQuestRewardStatus(QUEST_BLOODSAILS_END);
        uint32 const phaseMask = inAttack ? (PHASEMASK_NORMAL | PhaseMaskBootyBayAttack) : PHASEMASK_NORMAL;
        float const below = map->GetWaterOrGroundLevel(phaseMask, pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ());
        if (below > INVALID_HEIGHT && pos.GetPositionZ() < below + InTheAirYd)
            return;

        TC_LOG_DEBUG("scripts", "player_booty_bay_brashtide_login: %s logged in over Blackwater Cove at %.1f %.1f %.1f, moved to Kebok's platform",
            player->GetName().c_str(), pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ());
        player->Relocate(KebokPlatform);
        player->SetFallInformation(0, KebokPlatform.GetPositionZ());
    }
};

void AddSC_booty_bay_brashtide()
{
    new creature_script<npc_booty_bay_bold_wind_rider>("npc_booty_bay_bold_wind_rider");
    new spell_script<spell_booty_bay_explosives_impact>("spell_booty_bay_explosives_impact");
    new spell_script<spell_booty_bay_return_to_booty_bay>("spell_booty_bay_return_to_booty_bay");
    new creature_script<npc_booty_bay_brave_wind_rider>("npc_booty_bay_brave_wind_rider");
    new spell_script<spell_booty_bay_bloodsails_end_spacer>("spell_booty_bay_bloodsails_end_spacer");
    new aura_script<spell_booty_bay_bloodsails_end_spacer_aura>("spell_booty_bay_bloodsails_end_spacer_aura");
    new creature_script<npc_booty_bay_damsel_rope>("npc_booty_bay_damsel_rope");
    new player_booty_bay_brashtide_login();
}

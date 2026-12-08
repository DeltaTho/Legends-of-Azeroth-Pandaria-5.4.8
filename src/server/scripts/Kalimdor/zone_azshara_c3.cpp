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

/* Azshara: the Valormok offensive
 *
 * Blacken the Skies (24430)   the Valormok Wind Rider the player flies over Talrendis Point to bomb the glaive throwers
 *                             and the command center
 *
 * The rest of Azshara's scripts are in zone_azshara.cpp and the other zone_azshara_*.cpp files.
 */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "CombatAI.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "Group.h"
#include "Vehicle.h"
#include "Map.h"
#include "Log.h"
#include <vector>

namespace
{

enum BlackenTheSkies
{
    QUEST_BLACKEN_THE_SKIES         = 24430,

    NPC_TALRENDIS_GLAIVE_THROWER    = 36890,
    NPC_EXPLOSION_BUNNY             = 36654,    // Dave's Big Giant Industrial Light and Magic Bunny (command center, towers)

    SPELL_FLYING_A_WIND_RIDER       = 69329,    // flight + 260 % flight speed, on the wind rider
    SPELL_PARACHUTE                 = 45472,    // slow fall; once falling it turns into the chute, 44795
    SPELL_PARACHUTE_BUFF            = 44795,

    AREA_TALRENDIS_POINT            = 3137,
    AREA_VALORMOK                   = 1237,

    SEAT_PILOT                      = 0,        // VehicleSeat 6448: steers, casts Bomb Toss, may leave
    // Seat 1 (VehicleSeat 6466) is the bombardier's ("One of my bombardier buddies will ride with you"). No source names
    // the creature that sat there (no accessory row in any database, no spell), so the seat stays empty.

    SAY_STAY_IN_ATTACK_AREA         = 0,        // 44533 "You must stay within the Talrendis Point attack area!", to the rider

    WIND_RIDER_BOARD_TIME           = 3000,     // a wind rider nobody mounted leaves after this (ours)
    WIND_RIDER_CHECK_TIME           = 1000,
    WIND_RIDER_OUTSIDE_TIME         = 120000,   // time outside the attack area before the wind rider leaves (ours)
    WIND_RIDER_WARN_TIME            = 30000,    // the warning is repeated this often while outside (ours)
};

// The middle of Talrendis Point. Within this distance of it the rider is in the attack area whatever the map calls the
// ground below (ours: the southernmost Glaive Thrower stands on a strip that belongs to no sub-area)
Position const TalrendisPointMiddle = { 2785.0f, -4095.0f, 0.0f, 0.0f };
float const TalrendisPointRadius    = 300.0f;
// Further from the middle than this the wind rider leaves at once (ours); also the bound of the login parachute
float const WindRiderHardLimit      = 1500.0f;

// The floor below the player, or the water surface where that floor is under water. INVALID_HEIGHT or less: none found
float FloorBelow(Player* player)
{
    Map* map = player->GetMap();
    float ground = map->GetHeight(player->GetPhaseMask(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ(), true, 2000.0f);
    if (ground <= INVALID_HEIGHT)
        return ground;

    return std::max(ground, map->GetWaterOrGroundLevel(player->GetPhaseMask(), player->GetPositionX(), player->GetPositionY(), ground));
}

float HeightAboveGround(Player* player)
{
    return player->GetPositionZ() - FloorBelow(player);     // no floor found: a very large number
}

// The parachute is 60 s long and nothing takes it off on the ground or in the water
void WatchLanding(Player* player, uint32 checksLeft)
{
    player->m_Events.Schedule(1000, [player, checksLeft]()
    {
        if (!checksLeft || !player->IsAlive() || player->IsInWater() || (!player->IsFalling() && HeightAboveGround(player) < 3.0f))
        {
            player->RemoveAurasDueToSpell(SPELL_PARACHUTE);
            player->RemoveAurasDueToSpell(SPELL_PARACHUTE_BUFF);
            return;
        }
        WatchLanding(player, checksLeft - 1);
    });
}

// A pilot who is off his wind rider through no choice of his own: under a parachute if he is in the air and alive, and
// his body on the ground or the water below if he is dead (a corpse made by a release in mid-fall would stay in the air)
void SetDownSafely(Player* player)
{
    if (player->IsAlive())
    {
        if (player->GetVehicle() || HeightAboveGround(player) < 5.0f)
            return;

        player->CastSpell(player, SPELL_PARACHUTE, true);
        WatchLanding(player, 120);
        return;
    }

    player->m_Events.Schedule(1, [player]()
    {
        if (player->IsAlive() || player->GetVehicle() || player->HasFlag(PLAYER_FIELD_PLAYER_FLAGS, PLAYER_FLAGS_GHOST))
            return;

        float ground = FloorBelow(player);
        if (ground > INVALID_HEIGHT && player->GetPositionZ() - ground > 5.0f)
            player->NearTeleportTo(player->GetPositionX(), player->GetPositionY(), ground + 0.5f, player->GetOrientation());
    });
}

// 36793 - Valormok Wind Rider
// Summoned by Mounting 69328 when a player with Blacken the Skies clicks the Grounded Wind Rider beside Jr. Bombardier
// Hackel; that spell also seats the player (SUMMON_CATEGORY_VEHICLE in Spell::EffectSummonType) and makes the wind rider
// the player's minion, so the core unsummons it the moment its owner leaves the seat.
//
// What the player sees: he is on the wind rider at once and can fly it (Space up, X down); button 1 is Bomb Toss, a bomb
// that falls on the white circle ahead and takes out glaive throwers and the command center. A glaive thrower shoots at
// a pilot who passes low and close (about 20 yd, under about 10 yd above it); the wind rider stands one glaive, heals
// out of combat and dies to the second, which sets the pilot down under a parachute.
//
// Flying out of the attack area brings the red warning "You must stay within the Talrendis Point attack area!", again
// every 30 s; after two minutes outside, or 1500 yd from the middle of Talrendis Point, the wind rider is gone ("your plane disappears if you
// stray from the target area too long", Wowhead 2011-01-12; other pilots flew it as far as Gallywix's Pleasure Palace,
// 2010-11-24 and 2011-01-17, which two minutes allow). Coming back in time cancels it.
//
// How a ride ends:
//   leave button                              where he is; in the air he falls ("Quickest way to return is to jump off
//                                             the lion and fall to the ground. The graveyard is right next to the
//                                             quest-giver", Wowhead 2012-05-16)
//   two minutes outside, 1500 yd away,
//   quest abandoned or handed in, mount killed  parachute if he is in the air, taken off again when he lands
//   pilot killed                              the body is put on the ground below
//   logout in the seat                        the character is saved where he was; back in the air within 1500 yd (not on a
//                                             transport, not mounted) with the quest in his log he gets the
//                                             parachute at login
//
// A seat that can steer charms the vehicle, and a charmed creature loses its own AI unless that AI is a VehicleAI: hence
// no SmartAI here.
//
// Ours: the two minutes and the repeated warning, the shape of the attack area beyond the two named sub-areas (AreaGroup
// 2706 lists exactly Talrendis Point and Valormok), every parachute, the body put on the ground.
struct npc_azshara_valormok_wind_rider : public VehicleAI
{
    npc_azshara_valormok_wind_rider(Creature* creature) : VehicleAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner->GetTypeId() == TYPEID_PLAYER)
            _riderGUID = summoner->GetGUID();

        me->SetReactState(REACT_PASSIVE);
    }

    void PassengerBoarded(Unit* passenger, int8 seatId, bool apply) override
    {
        if (!apply)
        {
            // The core unsummons the wind rider behind its owner (Unit::_ExitVehicle); UpdateAI covers every other case
            if (passenger->GetGUID() == _riderGUID)
            {
                // Still his own doing unless he died in the seat
                if (!_ended && !passenger->IsAlive())
                    SetDownSafely(passenger->ToPlayer());
                _ended = true;
            }
            return;
        }

        if (seatId != SEAT_PILOT || passenger->GetGUID() != _riderGUID)
        {
            // Nobody but the summoner rides (ours). Not from inside the boarding call: on the next update
            _strangers = true;
            return;
        }

        _seated = true;
        DoCast(me, SPELL_FLYING_A_WIND_RIDER, true);
        // The free bombardier seat would keep the wind rider clickable
        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
    }

    // The explosion is cast by the wind rider when the bomb lands, up to ten seconds after the toss, and a creature only
    // "sees" 50 yd (2D): a rider who bombs from the side or has flown on would hit neither thrower nor building
    bool CanSeeAlways(WorldObject const* obj) override
    {
        return obj->GetTypeId() == TYPEID_UNIT && (obj->GetEntry() == NPC_TALRENDIS_GLAIVE_THROWER || obj->GetEntry() == NPC_EXPLOSION_BUNNY);
    }

    // The core hands a kill to whoever tapped the thrower, and to a grouped player only within the group reward distance
    // of his victim (KillRewarder::RewardGroup -> Player::IsAtGroupRewardDistance, 74 yd), while the sources bomb from as
    // high as the wind rider goes. So the pilot whose bomb killed is credited here whenever the core will not: the tap is
    // another pilot's, or he is grouped and too far. The pilot who holds the tap from a group and is too far himself is
    // credited as well. A solo pilot with the tap keeps the core's credit, and nobody on foot gets one from here.
    void KilledUnit(Unit* victim) override
    {
        Creature* thrower = victim->ToCreature();
        if (!thrower || thrower->GetEntry() != NPC_TALRENDIS_GLAIVE_THROWER)
            return;

        Player* rider = GetRider();
        if (!rider)
            return;

        if (!thrower->IsTappedBy(rider) || (rider->GetGroup() && !rider->IsAtGroupRewardDistance(thrower)))
            rider->KilledMonsterCredit(NPC_TALRENDIS_GLAIVE_THROWER);

        Player* tapper = thrower->GetLootRecipient();
        if (tapper && tapper != rider && tapper->GetGroup() && !tapper->IsAtGroupRewardDistance(thrower))
            if (Unit* mount = tapper->GetVehicleBase())
                if (mount->GetEntry() == me->GetEntry())
                    tapper->KilledMonsterCredit(NPC_TALRENDIS_GLAIVE_THROWER);
    }

    // A glaive thrower can kill the wind rider (two glaives). Its death empties the seat before this is called; the pilot
    // gets the parachute of the other forced exits (ours: nothing says how the fall ended)
    void JustDied(Unit* /*killer*/) override
    {
        _ended = true;
        if (Player* rider = ObjectAccessor::GetPlayer(*me, _riderGUID))
            SetDownSafely(rider);
    }

    // Nothing resets a wind rider in flight (an evade would strip the flight aura)
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);

        if (_ended)
            return;

        if (_strangers)
        {
            _strangers = false;
            EjectStrangers();
        }

        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _elapsed += WIND_RIDER_CHECK_TIME;
        _checkTimer = WIND_RIDER_CHECK_TIME;

        Player* rider = GetRider();
        if (!rider)
        {
            // Never mounted (the ride spell failed), or the seat emptied without the core unsummoning us
            if (_seated || _elapsed >= WIND_RIDER_BOARD_TIME)
                End(nullptr);
            return;
        }

        QuestStatus status = rider->GetQuestStatus(QUEST_BLACKEN_THE_SKIES);
        if (status != QUEST_STATUS_INCOMPLETE && status != QUEST_STATUS_COMPLETE)
        {
            End(rider);
            return;
        }

        if (IsInAttackArea())
        {
            _outsideTime = 0;
            return;
        }

        if (_outsideTime % WIND_RIDER_WARN_TIME == 0)
            Talk(SAY_STAY_IN_ATTACK_AREA, rider);

        _outsideTime += WIND_RIDER_CHECK_TIME;
        if (_outsideTime > WIND_RIDER_OUTSIDE_TIME || me->GetMapId() != 1 || me->GetExactDist2d(&TalrendisPointMiddle) > WindRiderHardLimit)
            End(rider);
    }

private:
    Player* GetRider() const
    {
        Vehicle* kit = me->GetVehicleKit();
        if (!kit)
            return nullptr;

        Unit* passenger = kit->GetPassenger(SEAT_PILOT);
        if (!passenger || passenger->GetGUID() != _riderGUID)
            return nullptr;

        return passenger->ToPlayer();
    }

    bool IsInAttackArea() const
    {
        if (me->GetMapId() != 1)
            return false;

        if (me->GetExactDist2d(&TalrendisPointMiddle) <= TalrendisPointRadius)
            return true;

        uint32 area = me->GetAreaId();
        return area == AREA_TALRENDIS_POINT || area == AREA_VALORMOK;
    }

    void EjectStrangers()
    {
        Vehicle* kit = me->GetVehicleKit();
        if (!kit)
            return;

        std::vector<Unit*> strangers;
        for (auto&& seat : kit->Seats)
            if (Unit* passenger = ObjectAccessor::GetUnit(*me, seat.second.Passenger.Guid))
                if (passenger->GetGUID() != _riderGUID)
                    strangers.push_back(passenger);

        for (Unit* passenger : strangers)
        {
            passenger->ExitVehicle();
            if (Player* player = passenger->ToPlayer())
                SetDownSafely(player);
        }
    }

    void End(Player* rider)
    {
        if (_ended)
            return;

        _ended = true;
        if (rider)
        {
            // Leaving the seat unsummons the wind rider: the rider is its owner (Unit::_ExitVehicle). Should that ever
            // not happen, VehicleAI dismisses a vehicle 5 s after its pilot left. The core gives no parachute here
            // (Vehicle::RemovePassenger tests the passenger's own flight flag, which a seated pilot does not have)
            rider->ExitVehicle();
            SetDownSafely(rider);
            return;
        }

        me->DespawnOrUnsummon();
    }

    ObjectGuid _riderGUID;
    uint32 _checkTimer = WIND_RIDER_CHECK_TIME;
    uint32 _elapsed = 0;
    uint32 _outsideTime = 0;
    bool _seated = false;
    bool _strangers = false;
    bool _ended = false;
};

// A pilot who logged out in the seat was saved where he was, and the wind rider left with him
class player_azshara_blacken_the_skies_login : public PlayerScript
{
public:
    player_azshara_blacken_the_skies_login() : PlayerScript("player_azshara_blacken_the_skies_login") { }

    void OnLogin(Player* player) override
    {
        // Nothing is kept of the seat itself. In the air without a transport, a mount or a flight path under him, inside
        // the distance a wind rider can be flown to, with the quest in his log: he was on one
        if (!player->IsInWorld() || player->GetMapId() != 1 || player->IsInFlight() || player->GetTransport() || player->IsMounted()
            || player->HasAuraType(SPELL_AURA_FLY) || player->HasAuraType(SPELL_AURA_FEATHER_FALL))
            return;

        QuestStatus status = player->GetQuestStatus(QUEST_BLACKEN_THE_SKIES);
        if (status != QUEST_STATUS_INCOMPLETE && status != QUEST_STATUS_COMPLETE)
            return;

        if (player->GetExactDist2d(&TalrendisPointMiddle) <= WindRiderHardLimit)
            SetDownSafely(player);
    }
};

} // namespace

void AddSC_azshara_c3()
{
    new creature_script<npc_azshara_valormok_wind_rider>("npc_azshara_valormok_wind_rider");
    new player_azshara_blacken_the_skies_login();
}

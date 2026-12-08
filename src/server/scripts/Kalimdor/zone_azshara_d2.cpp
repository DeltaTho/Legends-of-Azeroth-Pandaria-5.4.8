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

/* Azshara: Twilight Skies (26388), the flight of the Spear of Durotar from the Southern Rocketway Terminus to the
 * Twilight Highlands.
 *
 * transport_azshara_spear_of_durotar          the zeppelin 203626: phase 236 for whoever is aboard, the crew's lines,
 *                                             the fleet, the attack, the parachutes and the end of the flight
 * npc_azshara_spear_loudspeaker               47206: the countdown to the Spear's arrival and the pre-flight demonstration
 * npc_azshara_deck_parachute                  42603: a mounted passenger's click works too
 * npc_azshara_rampless_debarkation_device     50368, the parachute a passenger rides down to Admiral Stonefist's ship
 * spell_azshara_parachute_fling               79418 / 94154: the jumper leaves the zeppelin and the device appears beside him
 *
 * The path's last node on Eastern Kingdoms (119, "50 s stop" above Admiral Stonefist's ship) is its teleport frame:
 * TransportMgr::GeneratePath flags the last key frame of a map segment and Transport::Update teleports on arriving at
 * it, so the Spear never holds there; it changes continent the moment it gets there. Everything of the end therefore
 * happens on the approach (nodes 101 .. 118), and nobody who is to bail out is aboard when node 119 is reached.
 * spell_azshara_transport_phase_aura          85287 / 85297: the area's own phases come back when the aura goes
 * spell_azshara_transport_phase_aura_aboard   85287: the party area aura reaches only group members who are aboard
 *
 * The data is in sql/updates/world/2026_12_17_20 .. 2026_12_17_23. The rest of Azshara's scripts are in zone_azshara.cpp
 * and the other zone_azshara_*.cpp files.
 */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "CreatureTextMgr.h"
#include "Group.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "TemporarySummon.h"
#include "Transport.h"
#include "TransportMgr.h"
#include "Vehicle.h"
#include "MoveSpline.h"
#include "MoveSplineInit.h"
#include "Timer.h"
#include <atomic>
#include <algorithm>
#include <cmath>
#include <mutex>
#include <vector>

namespace
{
    enum TwilightSkies
    {
        QUEST_TWILIGHT_SKIES            = 26388,
        NPC_TWILIGHT_SKIES_CREDIT       = 42977,
        GO_THE_SPEAR_OF_DUROTAR         = 203626,
        NPC_RAMPLESS_DEBARKATION_DEVICE = 50368,
        PHASE_SPEAR_OF_DUROTAR          = 236,

        // the Spear's crew: creature rows on map 741, loaded as its static passengers
        NPC_CAPTAIN_KRAZZ               = 42195,
        NPC_FERGUS_GEARCHUM             = 42243,
        NPC_KORKRON_AIR_MARINE          = 42300,
        NPC_AIR_DEFENSE_CANNON          = 42314,
        NPC_FORMATION_BUNNY_02          = 42245,    // vehicle 878: The Indomitable, The Impervious
        NPC_FORMATION_BUNNY_03          = 42246,    // vehicle 879: The Skyshredder
        NPC_FORMATION_BUNNY_04          = 42247,    // vehicle 880: Heart of Orgrimmar
        NPC_AIR_SUPPORT_BUNNY           = 42255,    // vehicle 881: the air support squadrons
        NPC_GARROSH_FORMATION_BUNNY     = 42267,    // vehicle 883: Garrosh's Airship
        NPC_DRAKE_RIGGING_BUNNY         = 42576,    // vehicle 905: the drakes that board the Spear
        NPC_DEATHWING_RIDE_VEHICLE      = 51033,    // vehicle 1435: Deathwing
        NPC_EXPLOSION_BUNNY             = 43868,
        NPC_EXPLOSION_BUNNY_LARGE       = 43869,
        NPC_SOUND_BUNNY                 = 51137,

        // summoned for the flight
        NPC_THE_INDOMITABLE             = 42204,    // vehicle 902
        NPC_THE_IMPERVIOUS              = 42205,    // vehicle 889
        NPC_THE_SKYSHREDDER             = 42206,
        NPC_HEART_OF_ORGRIMMAR          = 42207,
        NPC_MAIN_AIR_SUPPORT_FLEET      = 42254,
        NPC_AIR_SUPPORT_FLEET_LEFT      = 42257,
        NPC_AIR_SUPPORT_FLEET_RIGHT     = 42258,
        NPC_GARROSHS_AIRSHIP            = 42268,    // vehicle 884
        NPC_GARROSH_HELLSCREAM          = 42277,
        NPC_ZEPPELIN_EATER              = 42320,
        NPC_ZEPPELIN_EATER_2            = 42519,
        NPC_ZEPPELIN_EATER_3A           = 42561,
        NPC_ZEPPELIN_EATER_3B           = 42566,
        NPC_ZEPPELIN_EATER_3C           = 42567,
        NPC_ZEPPELIN_EATER_3D           = 42568,
        NPC_TWILIGHT_DRAKE_SWARMER      = 42577,
        NPC_DEATHWING                   = 50369,
        NPC_DECK_PARACHUTE              = 42603,
        NPC_KRAZZWORKS_SKY_MARSHALL     = 48535,    // the gunner of each deck cannon (vehicle 1431 seat 0)

        SPELL_TRANSPORT_PHASE_AURA      = 85287,    // party area aura, phase 236, 2 s
        SPELL_LOAD_SCREEN_PHASE_AURA    = 85297,    // phase 236, 70 s
        SPELL_PARACHUTE_FLING           = 79418,
        SPELL_PARACHUTE_FLING_AUTO      = 94154,
        SPELL_EXPLOSION_FIRE_ENORMOUS   = 94174,    // unsourced for this flight: the spell between the flight's own in Spell.dbc
        SPELL_PARACHUTE                 = 45472,
        SPELL_FLAK_BARRAGE              = 87985,
        SPELL_LARGE_AIR_FLEET_FX        = 78843,
        SPELL_SMALL_AIR_FLEET_FX_LEFT   = 78844,
        SPELL_SMALL_AIR_FLEET_FX_RIGHT  = 78860,
        SPELL_GARROSH_AIRSHIP_FX        = 78865,
        SPELL_AIR_FLEET_VEERS_OFF       = 78911,
        SPELL_SPINNING_OUT_OF_CONTROL   = 78905,
        SPELL_SOUND_ENGINE_STARTUP      = 94206,
        SPELL_SOUND_ENGINE_LOOP         = 94209,
        SPELL_SOUND_ENGINE_LOOP_ZEP_2   = 94212,
        SPELL_SOUND_ENGINE_LOOP_ZEP_3   = 94213,
        SPELL_SOUND_MAIN_SQUADRON       = 94217,
        SPELL_SOUND_SQUADRON_VEER_AWAY  = 94219,
        SPELL_SOUND_LEFT_SQUADRON       = 94220,
        SPELL_SOUND_RIGHT_SQUADRON      = 94221,
        SPELL_SOUND_ZEP_AMBIENT         = 94225,
        SPELL_SOUND_OUT_OF_CONTROL      = 94268,
        SPELL_SOUND_EXPLOSION           = 94274,
        SPELL_SOUND_OUT_OF_CONTROL_LOOP = 94277,
        SPELL_SOUND_KLAXON_LOOP         = 94278,
        SPELL_SOUND_DRAGON_ATTACK       = 94290,
        SPELL_SOUND_DEATHWING_AGGRO     = 94292,
        SPELL_SOUND_DRAGON_ON_ZEPPELIN  = 94308,
        SPELL_SOUND_DRAGON_BREATH       = 94309,

        // TaxiPathNode 2265
        NODE_TERMINUS                   = 15,       // map 1, 40 s stop
        NODE_BEFORE_THE_SEA             = 23,
        NODE_BARADIN_BAY                = 27,       // map 0, 30 s stop
        NODE_THANDOL_SPAN               = 56,       // the Heart of Orgrimmar goes down
        NODE_HIGHLANDS_COAST            = 85,       // the air guard leaves
        NODE_WARCHIEF                   = 99,       // Garrosh's Airship goes down
        NODE_BREAKING_UP                = 101,
        NODE_PARACHUTES                 = 109,      // 817 yd of path before the last node
        NODE_LAST                       = 119,      // above Admiral Stonefist's ship; the continent change happens on arrival

        BARADIN_WAIT                    = 20 * IN_MILLISECONDS,   // for the first passenger to come out of the loading screen
        BAIL_OUT_BEFORE_LAST_NODE       = 7 * IN_MILLISECONDS,    // the automatic fling, counted back from the arrival at node 119

        SUMMON_LIFETIME                 = 10 * MINUTE * IN_MILLISECONDS    // backstop; the script despawns its summons itself
    };

    // When the Spear next docks at the terminus (getMSTime clock), for the Loudspeaker's countdown. The transport is
    // updated by the map it is on, the Loudspeaker by Kalimdor: an atomic is all they share.
    std::atomic<uint32> SpearDockAt{ 0 };
    std::atomic<bool> SpearDockKnown{ false };

    // The groups of those who left the Spear by parachute on this flight (written by spell_azshara_parachute_fling, read
    // and cleared by the transport script; the same map thread as long as the ship is on the jumper's map).
    std::mutex JumpedGroupsLock;
    std::vector<ObjectGuid> JumpedGroups;

    // riding the Debarkation Device (and not, say, the back seat of somebody's mount)
    bool IsOnTheDevice(Unit const* unit)
    {
        Unit const* base = unit->GetVehicleBase();
        return base && base->GetEntry() == NPC_RAMPLESS_DEBARKATION_DEVICE;
    }

    enum StepKind
    {
        STEP_TALK,      // a = entry, b = text group, side
        STEP_CAST,      // a = entry, b = spell, side: the crew member casts it on itself
        STEP_DO         // a = action
    };

    enum StepAction
    {
        DO_LOAD_SCREEN,
        DO_FLEET,
        DO_HEART_TOO_LOW,
        DO_HEART_CRASH,
        DO_AIR_SUPPORT_VEERS_OFF,
        DO_AIR_SUPPORT_GONE,
        DO_DRAGONS_ATTACK,
        DO_CANNONS_FIRE,
        DO_WARCHIEF_BOARDED,
        DO_WARCHIEF_DOWN,
        DO_DEATHWING,
        DO_DEATHWING_MOVES,
        DO_DEATHWING_LEAVES,
        DO_DRAKES_BOARD,
        DO_OUT_OF_CONTROL,
        DO_PARACHUTES
    };

    // side: which of two crew members of one entry, by its place on the deck. 0 = any, 1 = fore (offset x > 0), -1 = aft
    struct Step
    {
        uint32 node;
        uint32 delay;
        StepKind kind;
        uint32 a;
        uint32 b;
        int8 side;
    };

    // The order of the lines is the sniffed order of their text groups and of the players' accounts; which path node
    // each sits on and the seconds between them are ours. Delays count from the arrival at the node.
    Step const Steps[] =
    {
        // leaving the terminus (the stop is 40 s)
        { NODE_TERMINUS,       40500, STEP_TALK, NPC_CAPTAIN_KRAZZ,        0, 0 },   // Take us out, Mister Gearchum.
        { NODE_TERMINUS,       43500, STEP_TALK, NPC_FERGUS_GEARCHUM,      0, 0 },   // Aye aye, sir.
        { NODE_TERMINUS,       44000, STEP_CAST, NPC_SOUND_BUNNY,          SPELL_SOUND_ENGINE_STARTUP, -1 },
        { NODE_TERMINUS,       45000, STEP_CAST, NPC_SOUND_BUNNY,          SPELL_SOUND_ZEP_AMBIENT, -1 },
        { NODE_TERMINUS,       48500, STEP_TALK, NPC_CAPTAIN_KRAZZ,        1, 0 },   // Chart a course east ...
        { NODE_BEFORE_THE_SEA,     0, STEP_DO,   DO_LOAD_SCREEN,           0, 0 },

        // Baradin Bay: the fleet and the Warchief's speech (30 s stop)
        { NODE_BARADIN_BAY,     6000, STEP_DO,   DO_FLEET,                 0, 0 },
        { NODE_BARADIN_BAY,     9000, STEP_TALK, NPC_CAPTAIN_KRAZZ,        2, 0 },   // Signal the fleet to fall into formation.
        { NODE_BARADIN_BAY,    13000, STEP_TALK, NPC_GARROSH_HELLSCREAM,   0, 0 },
        { NODE_BARADIN_BAY,    18000, STEP_TALK, NPC_GARROSH_HELLSCREAM,   1, 0 },
        { NODE_BARADIN_BAY,    24000, STEP_TALK, NPC_GARROSH_HELLSCREAM,   2, 0 },
        { NODE_BARADIN_BAY,    30000, STEP_TALK, NPC_GARROSH_HELLSCREAM,   3, 0 },
        { NODE_BARADIN_BAY,    31500, STEP_TALK, NPC_CAPTAIN_KRAZZ,        3, 0 },   // Order the fleet into close formation.
        { NODE_BARADIN_BAY,    36000, STEP_TALK, NPC_GARROSH_HELLSCREAM,   4, 0 },
        { NODE_BARADIN_BAY,    42000, STEP_TALK, NPC_GARROSH_HELLSCREAM,   5, 0 },
        { NODE_BARADIN_BAY,    47000, STEP_TALK, NPC_GARROSH_HELLSCREAM,   6, 0 },
        { NODE_BARADIN_BAY,    53000, STEP_TALK, NPC_GARROSH_HELLSCREAM,   7, 0 },   // FOR THE HORDE!

        // the Thandol Span: the Heart of Orgrimmar goes down
        { 49,                      0, STEP_TALK, NPC_KORKRON_AIR_MARINE,   0, 1 },   // Look - dwarves.
        { 52,                      0, STEP_TALK, NPC_FERGUS_GEARCHUM,      1, 0 },   // Approaching the Thandol Span, sir.
        { 56,                      0, STEP_TALK, NPC_CAPTAIN_KRAZZ,        4, 0 },   // Heart of Orgrimmar, you're coming in too low.
        { 56,                   1000, STEP_DO,   DO_HEART_TOO_LOW,         0, 0 },
        { 56,                   3500, STEP_TALK, NPC_CAPTAIN_KRAZZ,        5, 0 },   // Pull up! Pull down! PULL SOMETHING!
        { 56,                   6000, STEP_DO,   DO_HEART_CRASH,           0, 0 },
        { 56,                   8000, STEP_TALK, NPC_FERGUS_GEARCHUM,      2, 0 },   // Oh, the Goblinity!
        // groups 6 and 7 in their sniffed order; no account places either line
        { 56,                  13000, STEP_TALK, NPC_CAPTAIN_KRAZZ,        6, 0 },   // The valley should mask our movements.
        { 73,                      0, STEP_TALK, NPC_CAPTAIN_KRAZZ,        7, 0 },   // I don't want to see any more mistakes!

        // the Highlands coast: the air guard leaves
        { 81,                      0, STEP_TALK, NPC_FERGUS_GEARCHUM,      3, 0 },   // Coming up on the Twilight Highlands, Captain.
        { 85,                      0, STEP_TALK, NPC_FERGUS_GEARCHUM,      4, 0 },   // Alliance naval fleet sighted ...
        { 85,                   4000, STEP_TALK, NPC_GARROSH_HELLSCREAM,   8, 0 },
        { 85,                   8000, STEP_TALK, NPC_GARROSH_HELLSCREAM,   9, 0 },   // Air guard, attack!!
        { 85,                   9500, STEP_DO,   DO_AIR_SUPPORT_VEERS_OFF, 0, 0 },
        { 85,                  12000, STEP_TALK, NPC_CAPTAIN_KRAZZ,        8, 0 },   // What - WHAT!?
        { 85,                  17000, STEP_TALK, NPC_CAPTAIN_KRAZZ,        9, 0 },
        { 85,                  21000, STEP_TALK, NPC_KORKRON_AIR_MARINE,   1, -1 },  // A winner.
        { 85,                  22000, STEP_DO,   DO_AIR_SUPPORT_GONE,      0, 0 },
        { 85,                  23500, STEP_TALK, NPC_CAPTAIN_KRAZZ,        10, 0 },  // Defensive formations!

        // the attack
        { 92,                      0, STEP_TALK, NPC_CAPTAIN_KRAZZ,        11, 0 },  // interlocking fields of fire
        { 92,                   5000, STEP_TALK, NPC_CAPTAIN_KRAZZ,        12, 0 },  // What the WHAT!?
        { 92,                   5500, STEP_CAST, NPC_SOUND_BUNNY,          SPELL_SOUND_DRAGON_ATTACK, -1 },
        { 92,                   6000, STEP_DO,   DO_DRAGONS_ATTACK,        0, 0 },
        { 92,                   8000, STEP_TALK, NPC_KORKRON_AIR_MARINE,   2, 1 },   // It's an attack!
        { 92,                  10500, STEP_TALK, NPC_CAPTAIN_KRAZZ,        13, 0 },  // The guns, man the guns!
        { 92,                  12500, STEP_DO,   DO_CANNONS_FIRE,          0, 0 },
        { 92,                  16500, STEP_DO,   DO_CANNONS_FIRE,          0, 0 },
        { 92,                  20500, STEP_DO,   DO_CANNONS_FIRE,          0, 0 },
        { 92,                  26500, STEP_DO,   DO_CANNONS_FIRE,          0, 0 },
        { 92,                  32500, STEP_DO,   DO_CANNONS_FIRE,          0, 0 },
        { 99,                      0, STEP_TALK, NPC_KORKRON_AIR_MARINE,   3, -1 },  // They're after the Warchief -
        { 99,                    500, STEP_DO,   DO_WARCHIEF_BOARDED,      0, 0 },
        { 99,                   2500, STEP_TALK, NPC_GARROSH_HELLSCREAM,   10, 0 },  // GET!
        { 99,                   3700, STEP_TALK, NPC_GARROSH_HELLSCREAM,   11, 0 },  // OFF!
        { 99,                   4900, STEP_TALK, NPC_GARROSH_HELLSCREAM,   12, 0 },  // MY!
        { 99,                   6100, STEP_TALK, NPC_GARROSH_HELLSCREAM,   13, 0 },  // SHIP!
        { 99,                   6500, STEP_DO,   DO_DEATHWING,             0, 0 },
        { 99,                   8500, STEP_TALK, NPC_KORKRON_AIR_MARINE,   4, 1 },   // The Warchief's zeppelin is in flames!
        { 99,                   9000, STEP_DO,   DO_WARCHIEF_DOWN,         0, 0 },
        { NODE_BREAKING_UP,        0, STEP_DO,   DO_DRAKES_BOARD,          0, 0 },
        { NODE_BREAKING_UP,     1500, STEP_CAST, NPC_SOUND_BUNNY,          SPELL_SOUND_DRAGON_BREATH, -1 },
        { NODE_BREAKING_UP,     2500, STEP_TALK, NPC_FERGUS_GEARCHUM,      5, 0 },   // It's tangled up in the rigging.
        { NODE_BREAKING_UP,     4000, STEP_DO,   DO_DEATHWING_MOVES,       0, 0 },
        { NODE_BREAKING_UP,     6000, STEP_TALK, NPC_CAPTAIN_KRAZZ,        14, 0 },  // One's aboard. Shoot it! Kill it!
        { NODE_BREAKING_UP,    12000, STEP_TALK, NPC_CAPTAIN_KRAZZ,        15, 0 },  // Somebody, DO SOMETHING!
        { NODE_BREAKING_UP,    15000, STEP_DO,   DO_CANNONS_FIRE,          0, 0 },
        { NODE_BREAKING_UP,    18000, STEP_DO,   DO_DEATHWING_MOVES,       0, 0 },

        // the Spear breaks up (still on the leg 101 -> 109, about 35 s long)
        { NODE_BREAKING_UP,    21000, STEP_CAST, NPC_SOUND_BUNNY,          SPELL_SOUND_OUT_OF_CONTROL, -1 },
        { NODE_BREAKING_UP,    22500, STEP_DO,   DO_OUT_OF_CONTROL,        0, 0 },
        { NODE_BREAKING_UP,    24000, STEP_TALK, NPC_CAPTAIN_KRAZZ,        16, 0 },  // Rudder for the shore.
        { NODE_BREAKING_UP,    29500, STEP_TALK, NPC_FERGUS_GEARCHUM,      6, 0 },   // She's breaking up, sir!

        // The bail-out: parachutes along the railings from node 109 on. The automatic fling is not a step: it goes by
        // the transport's own clock, BAIL_OUT_BEFORE_LAST_NODE before the arrival at node 119 (see Pulse).
        { NODE_PARACHUTES,         0, STEP_TALK, NPC_CAPTAIN_KRAZZ,        17, 0 },  // Everyone, to the parachutes!
        { NODE_PARACHUTES,         0, STEP_DO,   DO_PARACHUTES,            0, 0 },
        { NODE_PARACHUTES,      2000, STEP_TALK, NPC_EXPLOSION_BUNNY_LARGE, 0, 0 },  // She's going to blow! Get a parachute and jump!
        { NODE_PARACHUTES,      3000, STEP_DO,   DO_DEATHWING_LEAVES,      0, 0 },
        { NODE_PARACHUTES,      6000, STEP_TALK, NPC_CAPTAIN_KRAZZ,        18, 0 },  // Mayday! ... BAIL!
        { NODE_PARACHUTES,     12000, STEP_TALK, NPC_EXPLOSION_BUNNY_LARGE, 0, 0 }
    };

    // the deck parachutes, as the six passenger rows of map 741 in both TDBs
    Position const ParachuteOffsets[] =
    {
        { -11.8241f, -14.34f,    -17.0428f, 1.23918f },
        { -11.8937f,  -1.48265f, -16.8544f, 4.85202f },
        {   9.70767f, -15.2628f, -17.4463f, 1.5708f  },
        {   9.84694f,  -0.555471f, -17.5018f, 4.66003f },
        {  -5.21494f, -15.6542f, -17.6817f, 1.39626f },
        {  -5.51011f,  -0.325175f, -17.5899f, 4.7822f }
    };

    // Admiral Stonefist's deck (he stands at -3907.5 -6785.8 10.0), where the Emergency Rampless Debarkation Device lands
    Position const StonefistDeck = { -3909.7f, -6782.5f, 10.6f, 5.2f };

    class transport_azshara_spear_of_durotar : public TransportScript
    {
    public:
        transport_azshara_spear_of_durotar() : TransportScript("transport_azshara_spear_of_durotar") { }

        void OnRelocate(Transport* transport, uint32 waypointId, uint32 /*mapId*/, float /*x*/, float /*y*/, float /*z*/) override
        {
            _node = waypointId;

            switch (waypointId)
            {
                case NODE_LAST:
                    // Called on arrival, before Transport::Update starts the continent change. Whoever was not flung
                    // by the clock (a login in these seconds) goes now; then the flight is over.
                    BailOut(transport);
                    DropVehicleRiders(transport);
                    Cleanup(transport);
                    return;
                case 1:
                    // first key frame of a round (node 0 is a spline control point and never arrives)
                    Cleanup(transport);
                    break;
                case NODE_BARADIN_BAY:
                    // First frame after the continent change: the passengers are in a loading screen, and the summoned
                    // gunners went with the old map. The stop's steps start when the first passenger is back (Pulse).
                    _gunners = false;
                    _baradinWait = BARADIN_WAIT;
                    return;
                default:
                    break;
            }

            Queue(waypointId);
        }

        void OnUpdate(Transport* transport, uint32 diff) override
        {
            if (_pulse <= diff)
            {
                _pulse = 1000;
                Pulse(transport);
            }
            else
                _pulse -= diff;

            for (size_t i = 0; i < _queue.size();)
            {
                if (_queue[i].delay > diff)
                {
                    _queue[i].delay -= diff;
                    ++i;
                    continue;
                }

                Step const* step = _queue[i].step;
                _queue.erase(_queue.begin() + i);
                Run(transport, *step);
            }
        }

    private:
        struct Pending
        {
            uint32 delay;
            Step const* step;
        };

        typedef std::vector<Player*> Riders;

        void Queue(uint32 node)
        {
            for (Step const& step : Steps)
                if (step.node == node)
                    _queue.push_back({ step.delay, &step });
        }

        // The players standing on the deck. Not one in a loading screen (the continent change), and not one riding a
        // parachute down (spell_azshara_parachute_fling takes those off the transport; a late movement packet can put
        // one back for a moment, see DropVehicleRiders).
        static void GetRiders(Transport* transport, Riders& riders)
        {
            for (WorldObject* passenger : transport->GetPassengers())
                if (Player* player = passenger->ToPlayer())
                    if (player->IsInWorld() && !player->IsBeingTeleported() && player->FindMap() == transport->GetMap() && !IsOnTheDevice(player))
                        riders.push_back(player);
        }

        // A player riding the Debarkation Device does not belong to its passengers:
        // WorldSession::HandleMovementOpcode re-adds a player whose packet still names the transport, whatever he rides,
        // and DelayedTeleportTransport would take him to Kalimdor.
        static void DropVehicleRiders(Transport* transport)
        {
            std::vector<Player*> gone;
            for (WorldObject* passenger : transport->GetPassengers())
                if (Player* player = passenger->ToPlayer())
                    if (IsOnTheDevice(player))
                        gone.push_back(player);

            for (Player* player : gone)
                transport->RemovePassenger(player);
        }

        // The automatic Parachute Fling 94154 (the second, later spell of that name): the device, and the credit for
        // those who still need it (the spell's condition).
        static void Fling(Player* rider)
        {
            if (rider->IsMounted())
            {
                rider->Dismount();
                rider->RemoveAurasByType(SPELL_AURA_MOUNTED);
            }
            if (rider->GetVehicle())
                rider->ExitVehicle();       // somebody's passenger seat
            rider->CastSpell(rider, SPELL_PARACHUTE_FLING_AUTO, true);
        }

        // When one of a group jumps, the rest of the group aboard follows within a second: party bots do not click
        // parachutes, and a friend without the quest came for the quester.
        void FlingFollowers(Transport* transport)
        {
            std::vector<ObjectGuid> groups;
            {
                std::lock_guard<std::mutex> guard(JumpedGroupsLock);
                groups = JumpedGroups;
            }
            if (groups.empty())
                return;

            Riders riders;
            GetRiders(transport, riders);
            for (Player* rider : riders)
                if (Group const* group = rider->GetGroup())
                    if (rider->IsAlive() && std::find(groups.begin(), groups.end(), group->GetGUID()) != groups.end())
                        Fling(rider);
        }

        // Nobody rides through the continent change at node 119 (the ship then hangs 50 s over open sea on Kalimdor):
        // every living passenger is flung, with the quest or without, and a dead one is laid on Admiral Stonefist's
        // deck, body or ghost, where he can be raised or release to the Highlands' graveyard.
        void BailOut(Transport* transport)
        {
            Riders riders;
            GetRiders(transport, riders);
            if (riders.empty())
                return;

            if (!_exploded)
            {
                _exploded = true;
                if (Creature* bunny = GetCrew(transport, NPC_EXPLOSION_BUNNY_LARGE))
                {
                    bunny->CastSpell(bunny, SPELL_SOUND_EXPLOSION, true);
                    bunny->CastSpell(bunny, SPELL_EXPLOSION_FIRE_ENORMOUS, true);
                }
            }

            for (Player* rider : riders)
            {
                if (rider->IsAlive())
                    Fling(rider);
                else
                {
                    transport->RemovePassenger(rider);
                    rider->TeleportTo(rider->GetMapId(), StonefistDeck.GetPositionX(), StonefistDeck.GetPositionY(), StonefistDeck.GetPositionZ(), StonefistDeck.GetOrientation());
                }
            }
        }

        static Creature* GetCrew(Transport* transport, uint32 entry, int8 side = 0)
        {
            for (WorldObject* passenger : transport->GetStaticPassengers())
                if (Creature* creature = passenger->ToCreature())
                    if (creature->GetEntry() == entry && creature->IsAlive())
                    {
                        float const x = creature->m_movementInfo.transport.pos.GetPositionX();
                        if (!side || (side > 0) == (x > 0.0f))
                            return creature;
                    }

            return nullptr;
        }

        void GetSummons(Transport* transport, uint32 entry, std::vector<Creature*>& out) const
        {
            for (ObjectGuid const& guid : _summons)
                if (Creature* creature = ObjectAccessor::GetCreature(*transport, guid))
                    if (creature->GetEntry() == entry && creature->IsAlive())
                        out.push_back(creature);
        }

        Creature* GetSummon(Transport* transport, uint32 entry) const
        {
            std::vector<Creature*> found;
            GetSummons(transport, entry, found);
            return found.empty() ? nullptr : found.front();
        }

        // Every line of the flight goes to the passengers only, one by one. A creature's text is sent by phase mask, not
        // by phase id, so a plain say would also reach players outside phase 236 who cannot see the speaker.
        static void Talk(Creature* speaker, uint8 group, Riders const& riders)
        {
            for (Player* rider : riders)
                sCreatureTextMgr->SendChat(speaker, group, rider, CHAT_MSG_ADDON, LANG_ADDON, TEXT_RANGE_PERSONAL);
        }

        // Puts a summoned rider on a seat of a vehicle that travels with the Spear. Returns nullptr (and leaves nothing
        // behind) when it could not board.
        Creature* Board(Unit* vehicle, uint32 entry, int8 seat)
        {
            if (!vehicle || !vehicle->IsVehicle() || !vehicle->GetVehicleKit()->HasEmptySeat(seat))
                return nullptr;

            TempSummon* rider = vehicle->SummonCreature(entry, *vehicle, TEMPSUMMON_TIMED_DESPAWN, Milliseconds(SUMMON_LIFETIME));
            if (!rider)
                return nullptr;

            rider->SetPhased(PHASE_SPEAR_OF_DUROTAR, true, true);
            rider->SetReactState(REACT_PASSIVE);
            rider->EnterVehicle(vehicle, seat, true);
            if (rider->GetVehicleBase() != vehicle)
            {
                TC_LOG_ERROR("scripts", "Twilight Skies: creature %u could not board seat %d of vehicle %u", entry, int32(seat), vehicle->GetEntry());
                rider->DespawnOrUnsummon();
                return nullptr;
            }

            _summons.push_back(rider->GetGUID());
            return rider;
        }

        // Every second: phase 236 for whoever is aboard, the docking time for the Loudspeaker, and the fleet for
        // passengers who were not there when it formed up (a long loading screen, a login aboard).
        void Pulse(Transport* transport)
        {
            PublishDockTime(transport);

            Riders riders;
            GetRiders(transport, riders);

            // Retail's source is Aura Generator Bunny 45749 with 85358, which casts 85287 every second: a party area
            // aura, and a creature's only reaches units grouped with it. Each passenger carries it instead (AddAura: no
            // target selection, 85287's implicit target is an area). It lasts 2 s, so whoever leaves the deck loses the
            // fleet at once, as the era's accounts describe.
            for (Player* rider : riders)
                if (rider->IsAlive())
                    rider->AddAura(SPELL_TRANSPORT_PHASE_AURA, rider);

            DropVehicleRiders(transport);

            // Baradin Bay: the stop's steps wait for the first passenger out of the loading screen (the stop is 30 s)
            if (_baradinWait)
            {
                if (!riders.empty() || _baradinWait <= 1000)
                {
                    _baradinWait = 0;
                    Queue(NODE_BARADIN_BAY);
                }
                else
                    _baradinWait -= 1000;
            }

            if (riders.empty())
                return;

            // both TDBs: vehicle_template_accessory 42314 -> 48535 seat 0. Boarded here for the same reason as the fleet.
            if (!_gunners)
            {
                _gunners = true;
                for (int8 side : { int8(1), int8(-1) })
                    Board(GetCrew(transport, NPC_AIR_DEFENSE_CANNON, side), NPC_KRAZZWORKS_SKY_MARSHALL, 0);
            }

            if (!_fleet && !_baradinPending && !_baradinWait && transport->GetMapId() == 0 && _node >= NODE_BARADIN_BAY && _node < NODE_PARACHUTES)
                SummonFleet(transport);

            if (_node >= NODE_PARACHUTES && _node < NODE_LAST)
                FlingFollowers(transport);

            // The bail-out, by the transport's clock: the Spear must be empty before it arrives at node 119.
            // Checked every second from then on, so a passenger who was in a loading screen is caught the next time.
            if (_node >= NODE_PARACHUTES && _node < NODE_LAST && transport->GetMapId() == 0)
                if (uint32 const period = transport->GetTransportPeriod())
                    if (transport->GetTimer() % period + BAIL_OUT_BEFORE_LAST_NODE >= LastNodeArrival(transport))
                        BailOut(transport);
        }

        static uint32 LastNodeArrival(Transport* transport)
        {
            for (KeyFrame const& frame : transport->GetKeyFrames())
                if (frame.Node->NodeIndex == NODE_LAST)
                    return frame.ArriveTime;

            return 0;       // not found: bail out at once
        }

        static void PublishDockTime(Transport* transport)
        {
            uint32 const period = transport->GetTransportPeriod();
            if (!period)
                return;

            for (KeyFrame const& frame : transport->GetKeyFrames())
                if (frame.Node->NodeIndex == NODE_TERMINUS)
                {
                    uint32 const timer = transport->GetTimer() % period;
                    SpearDockAt.store(getMSTime() + (frame.ArriveTime + period - timer) % period);
                    SpearDockKnown.store(true);
                    return;
                }
        }

        void SummonFleet(Transport* transport)
        {
            _fleet = true;

            // Zeppelins. The two TDBs seat The Skyshredder and the Heart of Orgrimmar on formation bunnies 03 and 04
            // and name the summon spells of The Indomitable and The Impervious (78787 / 78818 "Summon Zep 1 / 2");
            // bunny 02 is the passenger without a rider, so it carries those two (ours).
            if (Creature* ship = Board(GetCrew(transport, NPC_FORMATION_BUNNY_03), NPC_THE_SKYSHREDDER, 0))
                ship->AddAura(SPELL_SOUND_ENGINE_LOOP_ZEP_3, ship);
            // (a fleet summoned late, for a passenger who logged in aboard, comes without what has already gone)
            if (_node < NODE_THANDOL_SPAN)
                if (Creature* ship = Board(GetCrew(transport, NPC_FORMATION_BUNNY_04), NPC_HEART_OF_ORGRIMMAR, 0))
                    ship->AddAura(SPELL_SOUND_ENGINE_LOOP, ship);

            Creature* bunny = GetCrew(transport, NPC_FORMATION_BUNNY_02);
            if (Creature* ship = Board(bunny, NPC_THE_INDOMITABLE, 0))
            {
                ship->AddAura(SPELL_SOUND_ENGINE_LOOP, ship);
                // the dragons wait in the hidden seats (VehicleSeat flag 0x200) 0, 2, 4, 6 of vehicle 902
                Board(ship, NPC_ZEPPELIN_EATER_3A, 0);
                Board(ship, NPC_ZEPPELIN_EATER_3B, 2);
                Board(ship, NPC_ZEPPELIN_EATER_3C, 4);
                Board(ship, NPC_ZEPPELIN_EATER_3D, 6);
            }
            if (Creature* ship = Board(bunny, NPC_THE_IMPERVIOUS, 1))
            {
                ship->AddAura(SPELL_SOUND_ENGINE_LOOP_ZEP_2, ship);
                Board(ship, NPC_ZEPPELIN_EATER, 0);        // hidden seat of vehicle 889
            }

            // The air support (seats as both TDBs); the squadrons' looks are their FX auras
            bunny = _node < NODE_HIGHLANDS_COAST ? GetCrew(transport, NPC_AIR_SUPPORT_BUNNY) : nullptr;
            for (int8 seat : { 1, 6 })
                if (Creature* squadron = Board(bunny, NPC_MAIN_AIR_SUPPORT_FLEET, seat))
                {
                    squadron->AddAura(SPELL_LARGE_AIR_FLEET_FX, squadron);
                    squadron->AddAura(SPELL_SOUND_MAIN_SQUADRON, squadron);
                }
            for (int8 seat : { 2, 3 })
                if (Creature* squadron = Board(bunny, NPC_AIR_SUPPORT_FLEET_LEFT, seat))
                {
                    squadron->AddAura(SPELL_SMALL_AIR_FLEET_FX_LEFT, squadron);
                    squadron->AddAura(SPELL_SOUND_LEFT_SQUADRON, squadron);
                }
            for (int8 seat : { 4, 5 })
                if (Creature* squadron = Board(bunny, NPC_AIR_SUPPORT_FLEET_RIGHT, seat))
                {
                    squadron->AddAura(SPELL_SMALL_AIR_FLEET_FX_RIGHT, squadron);
                    squadron->AddAura(SPELL_SOUND_RIGHT_SQUADRON, squadron);
                }

            // Garrosh's Airship with the Warchief and, in its hidden seat, the dragon that will board it. That the
            // Garrosh Formation Bunny carries it is ours (no TDB row).
            if (_node >= NODE_WARCHIEF)
                return;
            if (Creature* airship = Board(GetCrew(transport, NPC_GARROSH_FORMATION_BUNNY), NPC_GARROSHS_AIRSHIP, 1))
            {
                airship->AddAura(SPELL_GARROSH_AIRSHIP_FX, airship);
                Board(airship, NPC_GARROSH_HELLSCREAM, 0);
                Board(airship, NPC_ZEPPELIN_EATER_2, 1);
            }
        }

        void Despawn(Transport* transport, uint32 entry, uint32 delay = 0)
        {
            std::vector<Creature*> found;
            GetSummons(transport, entry, found);
            for (Creature* creature : found)
                creature->DespawnOrUnsummon(delay);
        }

        void ChangeSeat(Transport* transport, uint32 entry, int8 seat)
        {
            if (Creature* creature = GetSummon(transport, entry))
                if (creature->GetVehicle())
                    creature->ChangeSeat(seat, false);
        }

        void Run(Transport* transport, Step const& step)
        {
            Riders riders;
            GetRiders(transport, riders);

            switch (step.kind)
            {
                case STEP_TALK:
                {
                    Creature* speaker = GetCrew(transport, step.a, step.side);
                    if (!speaker)
                        speaker = GetSummon(transport, step.a);
                    if (speaker)
                        Talk(speaker, uint8(step.b), riders);
                    return;
                }
                case STEP_CAST:
                    if (Creature* caster = GetCrew(transport, step.a, step.side))
                        caster->CastSpell(caster, step.b, true);
                    return;
                default:
                    break;
            }

            switch (step.a)
            {
                case DO_LOAD_SCREEN:
                    // keeps phase 236 through the loading screen of the continent change (no pulse reaches a player there)
                    for (Player* rider : riders)
                        rider->AddAura(SPELL_LOAD_SCREEN_PHASE_AURA, rider);
                    _baradinPending = true;
                    break;
                case DO_FLEET:
                    _baradinPending = false;
                    if (!riders.empty() && !_fleet)
                        SummonFleet(transport);
                    break;
                case DO_HEART_TOO_LOW:
                    ChangeSeat(transport, NPC_HEART_OF_ORGRIMMAR, 2);      // vehicle 880: from seat 0 (z +8.5) to seat 2 (z -4)
                    break;
                case DO_HEART_CRASH:
                    if (Creature* heart = GetSummon(transport, NPC_HEART_OF_ORGRIMMAR))
                    {
                        heart->RemoveAurasDueToSpell(SPELL_SOUND_ENGINE_LOOP);
                        heart->AddAura(SPELL_SPINNING_OUT_OF_CONTROL, heart);
                        heart->CastSpell(heart, SPELL_SOUND_EXPLOSION, true);
                        heart->DespawnOrUnsummon(2500);
                    }
                    break;
                case DO_AIR_SUPPORT_VEERS_OFF:
                {
                    std::vector<Creature*> squadrons;
                    GetSummons(transport, NPC_MAIN_AIR_SUPPORT_FLEET, squadrons);
                    for (Creature* squadron : squadrons)
                    {
                        squadron->RemoveAurasDueToSpell(SPELL_LARGE_AIR_FLEET_FX);
                        squadron->RemoveAurasDueToSpell(SPELL_SOUND_MAIN_SQUADRON);
                        squadron->AddAura(SPELL_AIR_FLEET_VEERS_OFF, squadron);
                        squadron->CastSpell(squadron, SPELL_SOUND_SQUADRON_VEER_AWAY, true);
                    }
                    squadrons.clear();
                    GetSummons(transport, NPC_AIR_SUPPORT_FLEET_LEFT, squadrons);
                    GetSummons(transport, NPC_AIR_SUPPORT_FLEET_RIGHT, squadrons);
                    for (Creature* squadron : squadrons)
                        squadron->AddAura(SPELL_AIR_FLEET_VEERS_OFF, squadron);
                    break;
                }
                case DO_AIR_SUPPORT_GONE:
                    Despawn(transport, NPC_MAIN_AIR_SUPPORT_FLEET);
                    Despawn(transport, NPC_AIR_SUPPORT_FLEET_LEFT);
                    Despawn(transport, NPC_AIR_SUPPORT_FLEET_RIGHT);
                    break;
                case DO_DRAGONS_ATTACK:
                    // out of the hidden seats onto the open ones beside them
                    ChangeSeat(transport, NPC_ZEPPELIN_EATER_3A, 1);
                    ChangeSeat(transport, NPC_ZEPPELIN_EATER_3B, 3);
                    ChangeSeat(transport, NPC_ZEPPELIN_EATER_3C, 5);
                    ChangeSeat(transport, NPC_ZEPPELIN_EATER_3D, 7);
                    ChangeSeat(transport, NPC_ZEPPELIN_EATER, 1);
                    break;
                case DO_CANNONS_FIRE:
                    if (riders.empty())
                        break;
                    // Flak Barrage 87985 sends its missile at a channel's destination; the cannons have none, so each
                    // gets a point off its own side of the ship. The impact 79266 only hurts the caster's enemies and
                    // the cannons (faction 35) have none.
                    for (int8 side : { int8(1), int8(-1) })
                        if (Creature* cannon = GetCrew(transport, NPC_AIR_DEFENSE_CANNON, side))
                        {
                            float const angle = cannon->GetOrientation() + frand(-0.5f, 0.5f);
                            float const dist = frand(45.0f, 70.0f);
                            cannon->CastSpell(cannon->GetPositionX() + dist * std::cos(angle), cannon->GetPositionY() + dist * std::sin(angle),
                                cannon->GetPositionZ() + frand(10.0f, 30.0f), SPELL_FLAK_BARRAGE, true);
                        }
                    break;
                case DO_WARCHIEF_BOARDED:
                    ChangeSeat(transport, NPC_ZEPPELIN_EATER_2, 2);
                    break;
                case DO_WARCHIEF_DOWN:
                    if (Creature* airship = GetSummon(transport, NPC_GARROSHS_AIRSHIP))
                    {
                        airship->AddAura(SPELL_SPINNING_OUT_OF_CONTROL, airship);
                        airship->CastSpell(airship, SPELL_SOUND_EXPLOSION, true);
                    }
                    Despawn(transport, NPC_GARROSH_HELLSCREAM, 4000);
                    Despawn(transport, NPC_ZEPPELIN_EATER_2, 4000);
                    Despawn(transport, NPC_GARROSHS_AIRSHIP, 4000);
                    break;
                case DO_DEATHWING:
                    if (riders.empty())
                        break;
                    if (Creature* bunny = GetCrew(transport, NPC_DEATHWING_RIDE_VEHICLE))
                        if (Board(bunny, NPC_DEATHWING, 1))
                            bunny->CastSpell(bunny, SPELL_SOUND_DEATHWING_AGGRO, true);
                    break;
                case DO_DEATHWING_MOVES:
                    // both TDBs list him on seats 1, 2 and 3 of vehicle 1435: one rider seen on each
                    if (Creature* deathwing = GetSummon(transport, NPC_DEATHWING))
                        ChangeSeat(transport, NPC_DEATHWING, deathwing->GetTransSeat() == 1 ? 2 : 3);
                    break;
                case DO_DEATHWING_LEAVES:
                    Despawn(transport, NPC_DEATHWING);
                    break;
                case DO_DRAKES_BOARD:
                    if (riders.empty())
                        break;
                    if (Creature* bunny = GetCrew(transport, NPC_DRAKE_RIGGING_BUNNY))
                    {
                        // seats as both TDBs; they fight whoever comes close (their own SmartAI: Twilight Breath)
                        for (int8 seat : { 1, 2 })
                            if (Creature* drake = Board(bunny, NPC_TWILIGHT_DRAKE_SWARMER, seat))
                                drake->SetReactState(REACT_AGGRESSIVE);
                        bunny->CastSpell(bunny, SPELL_SOUND_DRAGON_ON_ZEPPELIN, true);
                    }
                    break;
                case DO_OUT_OF_CONTROL:
                    if (Creature* bunny = GetCrew(transport, NPC_SOUND_BUNNY, -1))
                    {
                        bunny->RemoveAurasDueToSpell(SPELL_SOUND_ZEP_AMBIENT);
                        bunny->AddAura(SPELL_SOUND_OUT_OF_CONTROL_LOOP, bunny);
                        bunny->AddAura(SPELL_SOUND_KLAXON_LOOP, bunny);
                    }
                    if (Creature* bunny = GetCrew(transport, NPC_EXPLOSION_BUNNY))
                        bunny->AddAura(SPELL_SPINNING_OUT_OF_CONTROL, bunny);
                    break;
                case DO_PARACHUTES:
                    if (riders.empty() || _parachutes)
                        break;
                    _parachutes = true;
                    for (Position const& offset : ParachuteOffsets)
                        if (TempSummon* parachute = transport->SummonPassenger(NPC_DECK_PARACHUTE, offset, TEMPSUMMON_TIMED_DESPAWN, nullptr, MINUTE * IN_MILLISECONDS))
                        {
                            parachute->SetPhased(PHASE_SPEAR_OF_DUROTAR, true, true);
                            _summons.push_back(parachute->GetGUID());
                        }
                    break;
                default:
                    break;
            }
        }

        void Cleanup(Transport* transport)
        {
            for (ObjectGuid const& guid : _summons)
                if (Creature* creature = ObjectAccessor::GetCreature(*transport, guid))
                    creature->DespawnOrUnsummon();
            _summons.clear();
            _queue.clear();
            {
                std::lock_guard<std::mutex> guard(JumpedGroupsLock);
                JumpedGroups.clear();
            }

            if (Creature* bunny = GetCrew(transport, NPC_SOUND_BUNNY, -1))
            {
                bunny->RemoveAurasDueToSpell(SPELL_SOUND_ZEP_AMBIENT);
                bunny->RemoveAurasDueToSpell(SPELL_SOUND_OUT_OF_CONTROL_LOOP);
                bunny->RemoveAurasDueToSpell(SPELL_SOUND_KLAXON_LOOP);
            }
            if (Creature* bunny = GetCrew(transport, NPC_EXPLOSION_BUNNY))
                bunny->RemoveAurasDueToSpell(SPELL_SPINNING_OUT_OF_CONTROL);

            _fleet = false;
            _gunners = false;
            _parachutes = false;
            _exploded = false;
            _baradinPending = false;
            _baradinWait = 0;
        }

        // one transport, one script object: the Spear of Durotar is the only user (transports guid 12)
        std::vector<Pending> _queue;
        std::vector<ObjectGuid> _summons;
        uint32 _pulse = 1000;
        uint32 _node = 0;
        uint32 _baradinWait = 0;           // > 0: Baradin Bay's steps are waiting for the first passenger
        bool _fleet = false;
        bool _gunners = false;
        bool _parachutes = false;
        bool _exploded = false;
        bool _baradinPending = false;      // between the load screen and the fleet's own step at Baradin Bay
    };

    // Emergency Rampless Debarkation Device 50368: Parachute Fling summons it beside the jumper and seats him on it
    // (SummonProperties 161, a vehicle). It has no path in any source: it glides from wherever the jump was made to
    // Admiral Stonefist's deck, where Twilight Skies is handed in, and lets the rider off (ours).
    struct npc_azshara_rampless_debarkation_device : public ScriptedAI
    {
        // its one seat (9426, flags 0x0200800F) does not give control, so the rider does not charm it
        npc_azshara_rampless_debarkation_device(Creature* creature) : ScriptedAI(creature) { }

        void Reset() override
        {
            me->SetReactState(REACT_PASSIVE);
            if (!me->IsSummon())
                return;     // a world spawn of the entry (guid 372556 in the Twilight Highlands) is not a jump: left alone

            me->SetCanFly(true);
            me->SetDisableGravity(true);
        }

        void PassengerBoarded(Unit* who, int8 /*seat*/, bool apply) override
        {
            if (!me->IsSummon())
                return;

            Player* player = who->ToPlayer();
            if (!apply)
            {
                // Left early (a dismount in mid-air, death, a logout): the device goes, the jumper keeps a parachute
                if (!_landed && player && player->IsAlive())
                    player->CastSpell(player, SPELL_PARACHUTE, true);
                me->DespawnOrUnsummon(1);
                return;
            }

            if (!player || _started)
                return;
            _started = true;
            LeaveTransport(player);
            player->CombatStop(true);       // the drakes in the rigging stay behind

            // The credit is the spell's own second effect (an area around the jumper, players with the quest open); this
            // only makes sure the jumper is not missed by it.
            if (player->GetQuestStatus(QUEST_TWILIGHT_SKIES) == QUEST_STATUS_INCOMPLETE)
                player->KilledMonsterCredit(NPC_TWILIGHT_SKIES_CREDIT);

            // One smooth curve, flying and uncompressed (the drop is some 240 yd, a packed linear path cannot hold it).
            // The jump can be made anywhere on the last 800 yd of the Spear's path: two thirds of the way in a shallow
            // glide, then down to a point above the deck from the side the jumper comes from. The speed grows with the
            // distance so that no descent takes longer than about 18 s.
            float const dx = me->GetPositionX() - StonefistDeck.GetPositionX();
            float const dy = me->GetPositionY() - StonefistDeck.GetPositionY();
            float const dz = std::max(me->GetPositionZ() - StonefistDeck.GetPositionZ(), 0.0f);
            float const flat = std::sqrt(dx * dx + dy * dy);
            float const ux = flat > 1.0f ? dx / flat : 1.0f;
            float const uy = flat > 1.0f ? dy / flat : 0.0f;
            float const close = std::min(flat * 0.5f, 12.0f);

            Movement::MoveSplineInit init(me);
            init.Path().push_back(G3D::Vector3(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ()));
            init.Path().push_back(G3D::Vector3(StonefistDeck.GetPositionX() + dx * 0.33f, StonefistDeck.GetPositionY() + dy * 0.33f, StonefistDeck.GetPositionZ() + dz * 0.6f));
            init.Path().push_back(G3D::Vector3(StonefistDeck.GetPositionX() + ux * close, StonefistDeck.GetPositionY() + uy * close, StonefistDeck.GetPositionZ() + std::min(dz * 0.5f, 30.0f)));
            init.Path().push_back(G3D::Vector3(StonefistDeck.GetPositionX(), StonefistDeck.GetPositionY(), StonefistDeck.GetPositionZ()));
            init.SetFly();
            init.SetUncompressed();
            init.SetSmooth();
            init.SetVelocity(std::min(std::max(std::sqrt(flat * flat + dz * dz) / 16.0f, 16.0f), 50.0f));
            init.Launch();
            _timer = 250;
        }

        void UpdateAI(uint32 diff) override
        {
            if (!_started || _landed)
                return;

            if (_timer > diff)
            {
                _timer -= diff;
                return;
            }
            _timer = 250;

            Vehicle* kit = me->GetVehicleKit();
            Unit* rider = kit ? kit->GetPassenger(0) : nullptr;

            // the whole way down, not only at the landing: the Spear changes continent a few seconds after the jump and
            // takes along every player it counts among its passengers
            if (rider)
                LeaveTransport(rider);

            if (!me->movespline->Finalized())
                return;

            _landed = true;
            if (rider)
                rider->ExitVehicle();       // -> PassengerBoarded(false): despawn
            else
                me->DespawnOrUnsummon(1);
        }

    private:
        // A movement packet the client sent before it knew of the jump still names the Spear, and
        // WorldSession::HandleMovementOpcode puts a player without a transport back on the one the packet names.
        static void LeaveTransport(Unit* rider)
        {
            if (Transport* transport = rider->GetTransport())
                transport->RemovePassenger(rider);
        }

        uint32 _timer = 0;
        bool _started = false;
        bool _landed = false;
    };

    // Deck parachute 42603. Its click makes the clicker cast 79418 untriggered, which a mounted player cannot ("You are
    // mounted"). Unit::HandleSpellClick calls this after the cast: a mounted clicker who is still not on the device is
    // taken off his mount and casts it again.
    struct npc_azshara_deck_parachute : public ScriptedAI
    {
        npc_azshara_deck_parachute(Creature* creature) : ScriptedAI(creature) { }

        void OnSpellClick(Unit* clicker, bool& /*result*/) override
        {
            Player* player = clicker->ToPlayer();
            if (!player || !player->IsAlive() || !player->IsMounted() || IsOnTheDevice(player))
                return;

            player->Dismount();
            player->RemoveAurasByType(SPELL_AURA_MOUNTED);
            player->CastSpell(player, SPELL_PARACHUTE_FLING, true);
        }

        void UpdateAI(uint32 /*diff*/) override { }
    };

    // 79418 / 94154 Parachute Fling. Map::SummonCreature makes the summon a passenger of its summoner's transport, and
    // Vehicle::AddPassenger leaves a boarding unit among its transport's passengers: the device would fly on with the
    // Spear, and the Spear would take the jumper back to Azshara at its next map change. So the jumper leaves the
    // zeppelin before the effects run.
    //
    // The device appears beside the jumper, not at the spell_target_position point: that point (sniffed) lies beside
    // node 119, where retail's ship hung for 50 s; ours changes continent on arriving there, so the jump is made up to
    // 800 yd earlier and a summon at the point would snatch the jumper across the sky.
    class spell_azshara_parachute_fling : public SpellScript
    {
        PrepareSpellScript(spell_azshara_parachute_fling);

        void BesideTheJumper(SpellDestination& dest)
        {
            if (Unit* caster = GetCaster())
                dest.Relocate(*caster);
        }

        void LeaveTransport()
        {
            Unit* caster = GetCaster();
            Transport* transport = caster ? caster->GetTransport() : nullptr;
            if (!transport)
                return;

            transport->RemovePassenger(caster);

            // the jumper's group follows him (the transport script, within a second)
            if (transport->GetEntry() == GO_THE_SPEAR_OF_DUROTAR)
                if (Player* player = caster->ToPlayer())
                    if (Group const* group = player->GetGroup())
                    {
                        std::lock_guard<std::mutex> guard(JumpedGroupsLock);
                        if (std::find(JumpedGroups.begin(), JumpedGroups.end(), group->GetGUID()) == JumpedGroups.end())
                            JumpedGroups.push_back(group->GetGUID());
                    }
        }

        void Register() override
        {
            BeforeCast += SpellCastFn(spell_azshara_parachute_fling::LeaveTransport);
            OnDestinationTargetSelect += SpellDestinationTargetSelectFn(spell_azshara_parachute_fling::BesideTheJumper, EFFECT_0, TARGET_DEST_DB);
        }
    };

    // 85287 Transport Phase Aura / 85297 Load Screen Phase Aura. AuraEffect::HandlePhase takes phase 236 from a player
    // when the aura goes, also when the area grants the same phase (the terminus, while the flight is open) or the other
    // of the two auras is still up. Evaluating the area again puts back what is still due.
    class spell_azshara_transport_phase_aura : public AuraScript
    {
        PrepareAuraScript(spell_azshara_transport_phase_aura);

        void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
        {
            if (Player* player = GetTarget()->ToPlayer())
                if (player->IsInWorld())
                    player->UpdateAreaAndZonePhase();
        }

        void Register() override
        {
            AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_transport_phase_aura::HandleRemove, EFFECT_0, SPELL_AURA_PHASE, AURA_EFFECT_HANDLE_REAL);
        }
    };

    // 85287 Transport Phase Aura is a party area aura (100 yd): carried by a passenger it would also give phase 236, and
    // with it the fleet, to a group member flying alongside. Only who stands on the Spear keeps it.
    class spell_azshara_transport_phase_aura_aboard : public AuraScript
    {
        PrepareAuraScript(spell_azshara_transport_phase_aura_aboard);

        bool Aboard(Unit* target)
        {
            Transport const* transport = target->GetTransport();
            return transport && transport->GetEntry() == GO_THE_SPEAR_OF_DUROTAR;
        }

        void Register() override
        {
            DoCheckAreaTarget += AuraCheckAreaTargetFn(spell_azshara_transport_phase_aura_aboard::Aboard);
        }
    };

    // Loudspeaker 47206 on the roof of the Southern Rocketway Terminus: "Zeppelin arrival in six minutes" down to one,
    // and between the announcements Hobart Grapplehammer and Assistant Greely show off the Spear of Durotar.
    enum PreFlight
    {
        NPC_HOBART_GRAPPLEHAMMER    = 47209,
        NPC_ASSISTANT_GREELY        = 47208,
        NPC_TERMINUS_CANNON         = 47210,

        WHO_LOUDSPEAKER             = 0,
        WHO_HOBART,
        WHO_GREELY,
        WHO_CANNON,

        COUNTDOWN_LENGTH            = 6 * MINUTE * IN_MILLISECONDS,
        COUNTDOWN_LATE              = 4 * IN_MILLISECONDS      // a line older than this is not said any more
    };

    struct PreFlightLine
    {
        uint8 minute;       // 0 = "arrival in six minutes" .. 5 = "in one minute"
        uint8 who;
        uint8 group;        // creature_text group = broadcast_text id - 47302 / 47308 / 47336
        bool together;      // said with the line before it
    };

    // broadcast_text 47302-47356: each speaker's lines in id order, interleaved as the players of 2010 wrote the
    // scene down. The first line of a minute is the Loudspeaker's; the others share the rest of the minute evenly (ours).
    PreFlightLine const PreFlightLines[] =
    {
        { 0, WHO_LOUDSPEAKER, 0, false }, { 0, WHO_HOBART, 0, false }, { 0, WHO_HOBART, 1, false }, { 0, WHO_HOBART, 2, false },
        { 0, WHO_GREELY, 0, false }, { 0, WHO_HOBART, 3, false },

        { 1, WHO_LOUDSPEAKER, 1, false }, { 1, WHO_HOBART, 4, false }, { 1, WHO_GREELY, 1, false }, { 1, WHO_HOBART, 5, false },
        { 1, WHO_HOBART, 6, false }, { 1, WHO_GREELY, 2, false }, { 1, WHO_HOBART, 7, false }, { 1, WHO_HOBART, 8, false },
        { 1, WHO_GREELY, 3, false },

        { 2, WHO_LOUDSPEAKER, 2, false }, { 2, WHO_GREELY, 4, false }, { 2, WHO_HOBART, 9, false }, { 2, WHO_GREELY, 5, false },
        { 2, WHO_HOBART, 10, false }, { 2, WHO_GREELY, 6, false }, { 2, WHO_HOBART, 11, false }, { 2, WHO_GREELY, 7, false },

        { 3, WHO_LOUDSPEAKER, 3, false }, { 3, WHO_HOBART, 12, false }, { 3, WHO_HOBART, 13, false }, { 3, WHO_GREELY, 8, false },
        { 3, WHO_HOBART, 14, false }, { 3, WHO_GREELY, 9, false }, { 3, WHO_HOBART, 15, false }, { 3, WHO_GREELY, 10, false },

        { 4, WHO_LOUDSPEAKER, 4, false }, { 4, WHO_HOBART, 16, false }, { 4, WHO_HOBART, 17, false }, { 4, WHO_GREELY, 11, false },
        { 4, WHO_HOBART, 18, false }, { 4, WHO_GREELY, 12, false }, { 4, WHO_HOBART, 19, false }, { 4, WHO_GREELY, 13, false },
        { 4, WHO_CANNON, 0, false }, { 4, WHO_CANNON, 0, true }, { 4, WHO_CANNON, 0, true }, { 4, WHO_HOBART, 20, false }, { 4, WHO_GREELY, 14, false }, { 4, WHO_GREELY, 15, false },
        { 4, WHO_GREELY, 16, false },

        { 5, WHO_LOUDSPEAKER, 5, false }, { 5, WHO_HOBART, 21, false }, { 5, WHO_HOBART, 22, false }, { 5, WHO_GREELY, 17, false },
        { 5, WHO_HOBART, 23, false }, { 5, WHO_HOBART, 24, false }, { 5, WHO_GREELY, 18, false }, { 5, WHO_HOBART, 25, false },
        { 5, WHO_HOBART, 26, false }, { 5, WHO_GREELY, 19, false }, { 5, WHO_HOBART, 27, false }, { 5, WHO_GREELY, 20, true }
    };

    uint32 const PreFlightLineCount = sizeof(PreFlightLines) / sizeof(PreFlightLines[0]);

    struct npc_azshara_spear_loudspeaker : public ScriptedAI
    {
        npc_azshara_spear_loudspeaker(Creature* creature) : ScriptedAI(creature)
        {
            // when each line is said, in ms from "arrival in six minutes"
            uint32 perMinute[6] = { };
            for (PreFlightLine const& line : PreFlightLines)
                if (line.who != WHO_LOUDSPEAKER && !line.together)
                    ++perMinute[line.minute];

            uint32 slot = 0;
            for (uint32 i = 0; i < PreFlightLineCount; ++i)
            {
                PreFlightLine const& line = PreFlightLines[i];
                uint32 const start = line.minute * MINUTE * IN_MILLISECONDS;
                if (line.who == WHO_LOUDSPEAKER)
                {
                    slot = 0;
                    _at[i] = start;
                }
                else if (line.together)
                    _at[i] = _at[i - 1] + 1500;
                else
                    _at[i] = start + 6000 + slot++ * (51000 / perMinute[line.minute]);
            }
        }

        void Reset() override
        {
            me->SetReactState(REACT_PASSIVE);
        }

        void UpdateAI(uint32 diff) override
        {
            if (_timer > diff)
            {
                _timer -= diff;
                return;
            }
            _timer = 1000;

            if (!SpearDockKnown.load())
                return;

            // The Spear's script publishes its next arrival every second. A wrapped difference is "far away".
            uint32 const toDock = SpearDockAt.load() - getMSTime();
            if (toDock > COUNTDOWN_LENGTH)
            {
                _next = 0;      // docked, or more than six minutes out
                return;
            }

            uint32 const elapsed = COUNTDOWN_LENGTH - toDock;
            for (; _next < PreFlightLineCount && _at[_next] <= elapsed; ++_next)
                if (elapsed - _at[_next] <= COUNTDOWN_LATE)
                    Say(PreFlightLines[_next]);
        }

    private:
        void Say(PreFlightLine const& line)
        {
            Creature* speaker = me;
            switch (line.who)
            {
                case WHO_HOBART: speaker = me->FindNearestCreature(NPC_HOBART_GRAPPLEHAMMER, 40.0f); break;
                case WHO_GREELY: speaker = me->FindNearestCreature(NPC_ASSISTANT_GREELY, 40.0f); break;
                case WHO_CANNON: speaker = me->FindNearestCreature(NPC_TERMINUS_CANNON, 40.0f); break;
                default: break;
            }
            if (!speaker)
                return;

            if (line.who == WHO_CANNON)
            {
                // "Observe!": Flak Barrage over the sea, at a point of its own (see the Spear's cannons)
                float const angle = speaker->GetOrientation() + frand(-0.3f, 0.3f);
                speaker->CastSpell(speaker->GetPositionX() + 55.0f * std::cos(angle), speaker->GetPositionY() + 55.0f * std::sin(angle),
                    speaker->GetPositionZ() + 30.0f, SPELL_FLAK_BARRAGE, true);
                return;
            }

            // one by one to the players who can see the speaker: a creature's text is sent by phase mask, and these
            // actors are due to move into the flight's phase id
            std::list<Player*> players;
            me->GetPlayerListInGrid(players, 60.0f);
            for (Player* player : players)
                if (player->InSamePhase(speaker))
                    sCreatureTextMgr->SendChat(speaker, line.group, player, CHAT_MSG_ADDON, LANG_ADDON, TEXT_RANGE_PERSONAL);
        }

        uint32 _at[sizeof(PreFlightLines) / sizeof(PreFlightLines[0])] = { };
        uint32 _timer = 1000;
        uint32 _next = 0;
    };
}

void AddSC_azshara_d2()
{
    new transport_azshara_spear_of_durotar();
    new creature_script<npc_azshara_rampless_debarkation_device>("npc_azshara_rampless_debarkation_device");
    new creature_script<npc_azshara_spear_loudspeaker>("npc_azshara_spear_loudspeaker");
    new creature_script<npc_azshara_deck_parachute>("npc_azshara_deck_parachute");
    new aura_script<spell_azshara_transport_phase_aura_aboard>("spell_azshara_transport_phase_aura_aboard");
    new spell_script<spell_azshara_parachute_fling>("spell_azshara_parachute_fling");
    new aura_script<spell_azshara_transport_phase_aura>("spell_azshara_transport_phase_aura");
}

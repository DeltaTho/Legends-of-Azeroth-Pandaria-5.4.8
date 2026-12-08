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
 * Stonetalon Mountains (Horde): Jibbly Rakit's balloons, the Battlescar and the Cliffwalker Post events.
 *
 *   26074 Beginning of the End / 26077 Final Delivery   the Rope Ladder summons a personal Krom'gar Hot Air Balloon
 *   26076 Spy Infestation   Jibbly's Gas Bomb uncloaks the Cloaked Alliance Spies
 *   26082 To Battlescar!    a parked Krom'gar Demolisher gives the player his own to drive in Battlescar Valley
 *   26099 Is This Justice?  Cliffwalker calls General Grebo out of his tent; Grebo and two guards attack
 *   26115 To Be Horde...    Krom'gar bombs Thal'darah Grove; Garrosh comes through a portal and dismisses him
 *
 * Research: internal notes E.md (event briefs E-1, E-2, E-3, E-5, E-6), plan.md "S4 Battlescar,
 * no phase"; this coder's report is internal notes S4.md (state walks, what is ours). Neither TDB
 * nor TCPP scripts any of this; the spells, vehicles and lines are 5.4.8 data. Routes, heights, speeds and timings are
 * ours (heights checked against the 5.4.8 maps and vmaps, internal notes route.py / grid.py) and
 * kept in the constants below so a test round can change them.
 *
 * Every Cliffwalker Post event is a summoned scene that leaves the static spawns alone. The post's story states are
 * phase ids on the statics (SQL 2026_12_01_92, internal notes S6.md): the statics the 26099
 * director uses are found by spawn id, never by a grid search, because a grid search only finds what the searcher's
 * phases share.
 */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "MotionMaster.h"
#include "MoveSpline.h"
#include "WorldSession.h"
#include "Map.h"
#include "GridNotifiers.h"
#include "GridNotifiersImpl.h"
#include "CellImpl.h"
#include <type_traits>

enum StonetalonBattlescar
{
    // 26074 / 26077 balloon rides
    QUEST_BEGINNING_OF_THE_END      = 26074,
    QUEST_FINAL_DELIVERY            = 26077,
    NPC_PERSONAL_BALLOON_FORTRESS   = 42030,   // 78347 Summon Personal Hot Air Balloon (SummonProperties 3112: vehicle, personal)
    NPC_PERSONAL_BALLOON_LAKE       = 42037,   // 78352
    SPELL_RIDE_BALLOON_FORTRESS     = 76646,   // the summon's ride spell: CONTROL_VEHICLE + invisibility 7 + phase 175
    SPELL_RIDE_BALLOON_LAKE         = 95187,   // the same with phase 176

    POINT_BALLOON_ARRIVED           = 1,

    // 26076 Spy Infestation
    NPC_CLOAKED_ALLIANCE_SPY        = 42035,
    NPC_ALLIANCE_SPY                = 42034,   // the kill objective (x8), faction 1097: hostile to Horde players and every goblin
    NPC_GOBLIN_PUMP_CONTROLLER      = 41437,
    NPC_LUMBERING_OAF               = 40906,
    NPC_SLUDGEWERKS_ENFORCER        = 42032,

    // 26082 To Battlescar!
    AREA_CLIFFWALKER_POST           = 4936,    // the parked demolishers wait at the foot of its lift
    AREA_BATTLESCAR_VALLEY          = 4938,
    QUEST_TO_BATTLESCAR             = 26082,
    TEXT_DEMOLISHER_LEAVING         = 0,       // creature_text 42055: BT 41910 "You will be removed from the Krom'gar Demolisher..."

    // 26099 Is This Justice?
    QUEST_IS_THIS_JUSTICE           = 26099,
    NPC_HIGH_CHIEFTAIN_CLIFFWALKER  = 42039,
    NPC_MASHA_CLIFFWALKER           = 42047,
    NPC_GENERAL_GREBO               = 42050,
    NPC_GREBO_ENFORCER              = 42105,   // Krom'gar Enforcer, faction 29, no AI
    FACTION_GREBO_HOSTILE           = 108,     // see npc_stonetalon_cliffwalker
    SPELL_CLIFFWALKER_WRATH         = 21807,
    SPELL_CLIFFWALKER_MOONFIRE      = 15798,
    SPELL_CLIFFWALKER_REJUVENATION  = 32131,

    // creature_text 42039 High Chieftain Cliffwalker
    TEXT_CLIFFWALKER_SIGHS          = 0,       // BT 41959 "%s sighs."
    TEXT_CLIFFWALKER_OH_MASHA       = 1,       // BT 41960
    TEXT_CLIFFWALKER_GENERAL        = 2,       // BT 41963 yell "GENERAL! Come out from your tent and face me!"
    TEXT_CLIFFWALKER_LOSE_THIS      = 3,       // BT 41970
    TEXT_CLIFFWALKER_FOUND_IT       = 4,       // BT 41972 "$n found it."
    TEXT_CLIFFWALKER_CORPSE         = 5,       // BT 41973
    TEXT_CLIFFWALKER_FOR_MY_SON     = 6,       // BT 41978
    TEXT_CLIFFWALKER_RUN            = 7,       // BT 41979
    // creature_text 42050 General Grebo
    TEXT_GREBO_FOOLISH              = 0,       // BT 41968
    TEXT_GREBO_MEANING              = 1,       // BT 41969
    TEXT_GREBO_INSIGNIA             = 2,       // BT 41971
    TEXT_GREBO_LAUGHS               = 3,       // BT 41974 "%s laughs."
    TEXT_GREBO_WEAK                 = 4,       // BT 41975
    TEXT_GREBO_DISGRACE             = 5,       // BT 41976 "$n"
    TEXT_GREBO_DEATH                = 6,       // BT 41977 "The punishment for you all is DEATH!"

    // 26077 arrival argument and 26098 turn-in (no phase needed)
    QUEST_BETRAYAL_AT_THE_GROVE     = 26098,
    FACTION_CLIFFWALKERS_FIGHT      = 473,     // Ravenholdt: enemy of the Syndicate (108), neutral to everyone else
    DATA_BALLOON_ARRIVED            = 1,
    TEXT_CLIFFWALKER_HIDE           = 8,       // BT 41957
    TEXT_CLIFFWALKER_OUTRAGEOUS     = 13,      // BT 41940
    TEXT_CLIFFWALKER_DRUIDS         = 14,      // BT 41941
    TEXT_CLIFFWALKER_PROOF          = 15,      // BT 41946
    TEXT_GREBO_TREASON              = 10,      // BT 41942
    TEXT_GREBO_SCOUTS               = 11,      // BT 41944
    TEXT_GREBO_AUTHORITY            = 12,      // BT 41945
    TEXT_MASHA_MY_BABY              = 0,       // creature_text 42047: BT 41956
    TEXT_MASHA_HUNTRESS             = 1,       // BT 41958
};

enum StonetalonBattlescarEvents
{
    EVENT_BALLOON_BOARD_CHECK = 1,
    EVENT_BALLOON_TAKE_OFF,
    EVENT_BALLOON_CHECK,
    EVENT_BALLOON_SET_DOWN,

    EVENT_DEMOLISHER_CHECK,

    EVENT_JUSTICE_STEP,
    EVENT_JUSTICE_FIGHT_CHECK,
    EVENT_JUSTICE_PROXIMITY,
    EVENT_CLIFFWALKER_WRATH,
    EVENT_CLIFFWALKER_MOONFIRE,
    EVENT_CLIFFWALKER_REJUVENATION,
    EVENT_ARGUMENT_STEP,
    EVENT_GRIEF_STEP,
};

// ---------------------------------------------------------------------------------------------------------------------------
// Common helpers
// ---------------------------------------------------------------------------------------------------------------------------

static bool HasQuestInLog(Player* player, uint32 questId)
{
    QuestStatus const status = player->GetQuestStatus(questId);
    return status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE;
}

// Scene actors are seen by the player the scene is for, whatever phase the static director stands in: a summon copies its
// summoner's phases (Map::SummonCreature), so they are replaced by the player's (review W2, for the phase design)
static void GiveActorPhasesOf(Creature* actor, WorldObject const* hero)
{
    if (!actor || !hero)
        return;
    std::set<uint32> const inherited = actor->GetPhases();
    for (uint32 phaseId : inherited)
        if (!hero->IsPhased(phaseId))
            actor->SetPhased(phaseId, false, false);
    for (uint32 phaseId : hero->GetPhases())
        actor->SetPhased(phaseId, false, true);
    actor->SetPhaseMask(hero->GetPhaseMask(), true);
}

// A player set down in the air (an early end of a ride) is put on the ground at the ride's safe spot 500 ms later, never in
// the same tick as the exit (scripted-quest-scenes: a teleport in the exit tick leaves the view stuck). Ours.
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

// ---------------------------------------------------------------------------------------------------------------------------
// E-1: 26074 Beginning of the End and 26077 Final Delivery - the personal balloon rides
//
// What the player sees (sourced: comments 2010-11-30 [+13], 2011-04-18 [+3], 2012-07-21 [+17], wiki notes; the DBC spells):
// he right-clicks the Rope Ladder under the balloon (at Krom'gar Fortress beside the inn for 26074, on the platform in
// Mirkfallon Lake for 26077); his own Krom'gar Hot Air Balloon appears where the parked one hangs (78347 / 78352, target
// spell_target_position as the Alliance twin 76645 in both TDBs) and he is seated in its basket (76646 / 95187); it carries
// a bomb under it (the parked balloons' layout) and floats him to the Sludgewerks beside Jibbly Rakit (26074) or to the
// balloon dock on the lift bridge at Cliffwalker Post (26077), where the quest is credited and he is set down.
// Ours: the routes, heights and speed, the landing spots, the vehicle ids (no source has one, dossier U-1), the bomb as an
// accessory, the rescue of a rider who comes off in the air. No voluntary exit (the rider's seat 7955 / 7960 has no
// CAN_ENTER_OR_EXIT), and nothing hostile flies near either route.
// ---------------------------------------------------------------------------------------------------------------------------
struct BalloonRoute
{
    uint32 QuestId;
    uint32 RideSpell;
    Position const* Points;
    size_t Count;
    Position ExitSpot;      // where the rider is set down at the end
    Position SafeSpot;      // where a rider who came off in the air is put (the ladder he started from)
};

// Krom'gar Fortress -> the Sludgewerks: straight up beside the inn (the inn and the tower south of the balloon reach z 157-188),
// north-east over the valley, over the Windshear ridge (terrain up to 254 at 1606,563) at 270-290, down to open ground west
// of Jibbly (the tower beside him reaches z 177). Clearance at least 11 yd at the start, 34 yd en route, 13 yd at the end
// with a 10 yd corridor (tmp\S4\route.py). ~1,330 yd at 14 yd/s: about 95 s.
static Position const BalloonFortressPath[] =
{
    {  906.0f,  -26.0f, 135.0f, 0.0f },
    {  940.0f,    5.0f, 170.0f, 0.0f },
    { 1050.0f,  100.0f, 230.0f, 0.0f },
    { 1300.0f,  310.0f, 270.0f, 0.0f },
    { 1550.0f,  520.0f, 290.0f, 0.0f },
    { 1700.0f,  650.0f, 285.0f, 0.0f },
    { 1790.0f,  725.0f, 220.0f, 0.0f },
    { 1820.0f,  775.0f, 185.0f, 0.0f },
    { 1842.0f,  796.0f, 162.0f, 0.0f },   // ~20 yd above the ground (142.3), as the parked balloons hang above their ladders
};

// Mirkfallon Lake -> Cliffwalker Post: up from the lake platform, north-east over the valley climbing to the mesa, round the
// north side of the elevator tower (vmap 480 at 2038,1191) and in beside the parked balloon at the dock (2054,1217). Clearance
// at least 24 yd with an 8 yd corridor after the first rise. ~680 yd at 14 yd/s: about 50 s.
static Position const BalloonLakePath[] =
{
    { 1612.0f,  894.0f, 175.0f, 0.0f },
    { 1700.0f,  960.0f, 260.0f, 0.0f },
    { 1850.0f, 1070.0f, 390.0f, 0.0f },
    { 1960.0f, 1180.0f, 470.0f, 0.0f },
    { 2020.0f, 1232.0f, 470.0f, 0.0f },
    { 2046.0f, 1219.0f, 458.0f, 0.0f },   // over the drop beside the dock
};

static BalloonRoute const BalloonFortressRoute =
{
    QUEST_BEGINNING_OF_THE_END, SPELL_RIDE_BALLOON_FORTRESS, BalloonFortressPath, std::extent<decltype(BalloonFortressPath)>::value,
    { 1842.0f, 796.0f, 142.6f, 5.6f },     // open ground ~23 yd west of Jibbly Rakit (1865.2, 777.9)
    {  896.5f, -39.0f,  94.8f, 0.86f },    // at the fortress Rope Ladder
};

static BalloonRoute const BalloonLakeRoute =
{
    QUEST_FINAL_DELIVERY, SPELL_RIDE_BALLOON_LAKE, BalloonLakePath, std::extent<decltype(BalloonLakePath)>::value,
    { 2062.0f, 1210.5f, 451.2f, 0.4f },    // on the lift bridge beside the dock (vmap 450.8)
    { 1604.0f,  884.0f, 128.6f, 0.87f },   // at the lake Rope Ladder
};

static float const BalloonFlightRate = 2.0f;   // x 7 yd/s = 14 yd/s (ours)

// 42030 / 42037 Krom'gar Hot Air Balloon (personal)
struct npc_stonetalon_personal_balloon : public ScriptedAI
{
    npc_stonetalon_personal_balloon(Creature* creature) : ScriptedAI(creature) { }

    BalloonRoute const& Route() const
    {
        return me->GetEntry() == NPC_PERSONAL_BALLOON_LAKE ? BalloonLakeRoute : BalloonFortressRoute;
    }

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
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->setActive(true, ActiveFlags::Script);   // 700-1,300 yd across many grids
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->SetSpeed(MOVE_RUN, BalloonFlightRate, true);
        me->SetSpeed(MOVE_FLIGHT, BalloonFlightRate, true);
        // The summon effect seats the player at once (Spell::EffectSummonType, SUMMON_CATEGORY_VEHICLE); nobody seated in 2 s ends it
        _events.Reset();
        _events.ScheduleEvent(EVENT_BALLOON_BOARD_CHECK, 2s);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }
    void DamageTaken(Unit* /*attacker*/, uint32& damage) override { damage = 0; }

    Player* GetRider() const { return ObjectAccessor::GetPlayer(*me, _playerGUID); }
    bool IsRiding(Player* player) const { return player && player->GetVehicleBase() == me; }

    // Unit::ExitVehicle ignores the position it is given in this core (Unit.cpp: it only removes the CONTROL_VEHICLE aura, and
    // Vehicle::RemovePassenger puts the passenger at the vehicle's own spot unless an AI hook changes it): the landing spot
    // goes through this hook (as zone_hillsbrad_purgation.cpp / zone_ratchet.cpp)
    void GetPassengerExitPosition(Unit* passenger, int8 /*seatId*/, Position& pos) override
    {
        if (_landing && passenger->GetGUID() == _playerGUID)
            pos.Relocate(Route().ExitSpot);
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
            _events.ScheduleEvent(EVENT_BALLOON_TAKE_OFF, 1500ms);
            _events.ScheduleEvent(EVENT_BALLOON_CHECK, 500ms);
            return;
        }

        // Off the seat other than at the landing: death, logout, a teleport, a GM
        player->RemoveAurasDueToSpell(Route().RideSpell);
        if (!_ended && !_releasing)
            End(true);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != EFFECT_MOTION_TYPE || id != POINT_BALLOON_ARRIVED || _ended)
            return;
        _events.ScheduleEvent(EVENT_BALLOON_SET_DOWN, 500ms);
    }

    // Ends the ride once. abort: the rider comes off where he is (rescued if in the air); otherwise he is set down at the
    // landing with the credit (a player who abandoned the quest on the way is set down without it).
    void End(bool abort)
    {
        if (_ended)
            return;
        _ended = true;
        _events.Reset();

        BalloonRoute const& route = Route();
        if (Player* player = GetRider())
        {
            _releasing = true;
            if (!abort && IsRiding(player) && player->GetQuestStatus(route.QuestId) == QUEST_STATUS_INCOMPLETE)
                player->KilledMonsterCredit(me->GetEntry());
            if (IsRiding(player))
            {
                _landing = !abort;
                player->ExitVehicle();
            }
            if (!abort && route.QuestId == QUEST_FINAL_DELIVERY)
            {
                std::list<Creature*> chiefs;
                me->GetCreatureListWithEntryInGrid(chiefs, NPC_HIGH_CHIEFTAIN_CLIFFWALKER, 150.0f);
                for (Creature* chief : chiefs)
                    if (!chief->IsSummon() && chief->IsAIEnabled)
                        chief->AI()->SetGUID(player->GetGUID(), DATA_BALLOON_ARRIVED);
            }
            player->RemoveAurasDueToSpell(route.RideSpell);
            if (abort)
                RescueIfAirborne(player, route.SafeSpot, 8.0f);
        }
        me->DespawnOrUnsummon(abort ? 0 : 1000);
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (!_ended)
            End(true);
    }

    // The player leaving the world unsummons his summons without the seat-exit order above
    void Unsummoned() override
    {
        if (_ended)
            return;
        _ended = true;
        if (Player* player = GetRider())
        {
            player->RemoveAurasDueToSpell(Route().RideSpell);
            RescueIfAirborne(player, Route().SafeSpot, 8.0f);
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
                case EVENT_BALLOON_BOARD_CHECK:
                    if (!_boarded)
                        End(true);
                    break;
                case EVENT_BALLOON_TAKE_OFF:
                {
                    BalloonRoute const& route = Route();
                    std::vector<Position> path;
                    path.push_back(me->GetPosition());
                    for (size_t i = 0; i < route.Count; ++i)
                        path.push_back(route.Points[i]);
                    me->GetMotionMaster()->MoveSmoothPath(POINT_BALLOON_ARRIVED, path.data(), path.size(), false, true);
                    break;
                }
                case EVENT_BALLOON_CHECK:
                {
                    Player* player = GetRider();
                    if (!player || !player->IsInWorld() || !player->IsAlive() || !IsRiding(player))
                    {
                        End(true);
                        return;
                    }
                    _events.ScheduleEvent(EVENT_BALLOON_CHECK, 500ms);
                    break;
                }
                case EVENT_BALLOON_SET_DOWN:
                    End(false);
                    return;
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
    bool _releasing = false;
    bool _landing = false;
    bool _ended = false;
};

// ---------------------------------------------------------------------------------------------------------------------------
// E-2: 26076 Spy Infestation - 78348 Natural Gas Bomb (Jibbly's Gas Bomb 56800)
//
// What the player sees (sourced: quest text, wiki, comments 2011-01-30 [+15], 2010-12-18 [+4], 2011-01-03, 2012-03-26):
// the spies are cloaked (a white sparkle in the air, the stealth sound; hunters' Track Hidden shows them, nobody can target
// them); he throws the bomb at a sparkle, the gas cloud reveals the spy there, and the revealed Alliance Spy attacks the
// nearest goblin of the Sludgewerks (Pump Controllers, Lumbering Oafs) rather than him, the goblins fighting back.
// Nothing in the data converts a spy: 78348 only fires the 78349 cloud (-75 % hit chance), a dynamic object fires no
// SpellHit, and the cloaked spies are NOT_SELECTABLE. So the impact does it: every Cloaked Alliance Spy within the cloud's
// 5 yd (+1 yd, ours) of the impact point leaves an Alliance Spy at its spot and despawns (back after its 300 s respawn).
// Ours: the conversion itself (a summon in place of the cloaked one, gone after 150 s), the goblin it picks (the nearest
// within 20 yd; the thrower if none).
// ---------------------------------------------------------------------------------------------------------------------------
static void ScheduleSpyCap(Creature* spy, uint32 delayMs)
{
    spy->m_Events.AddLambdaEventAtOffset([spy]()
    {
        if (!spy->IsAlive() || spy->IsDestroyedObject())
            return;
        std::list<Player*> players;
        spy->GetPlayerListInGrid(players, 40.0f);
        for (Player* player : players)
            if (player->IsInCombatWith(spy))
            {
                ScheduleSpyCap(spy, 10 * IN_MILLISECONDS);
                return;
            }
        spy->DespawnOrUnsummon();
    }, delayMs);
}

class spell_stonetalon_natural_gas_bomb : public SpellScript
{
    PrepareSpellScript(spell_stonetalon_natural_gas_bomb);

    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        WorldLocation const* dest = GetHitDest();
        if (!caster || !dest)
            return;

        float const revealRadius = 6.0f;
        std::list<Creature*> spies;
        caster->GetCreatureListWithEntryInGrid(spies, NPC_CLOAKED_ALLIANCE_SPY, caster->GetExactDist2d(dest->GetPositionX(), dest->GetPositionY()) + revealRadius + 5.0f);
        for (Creature* spy : spies)
        {
            if (!spy->IsAlive() || spy->IsDestroyedObject() || spy->GetExactDist(dest) > revealRadius)
                continue;

            Position const spot = spy->GetPosition();
            spy->DespawnOrUnsummon();
            // Gone 60 s after it leaves combat, and after 150 s even in combat unless a player is fighting it: the goblins
            // cannot finish it (sparring 50 %), so one nobody finishes would fight them for ever (review M5, re-walk R1-4)
            Creature* revealed = caster->SummonCreature(NPC_ALLIANCE_SPY, spot, TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 60s);
            if (!revealed)
                continue;
            ScheduleSpyCap(revealed, 150 * IN_MILLISECONDS);

            Creature* goblin = nullptr;
            float best = 20.0f;
            for (uint32 entry : { uint32(NPC_GOBLIN_PUMP_CONTROLLER), uint32(NPC_LUMBERING_OAF), uint32(NPC_SLUDGEWERKS_ENFORCER) })
            {
                std::list<Creature*> goblins;
                revealed->GetCreatureListWithEntryInGrid(goblins, entry, best);
                for (Creature* candidate : goblins)
                {
                    float const dist = revealed->GetExactDist(candidate);
                    if (candidate->IsAlive() && dist < best && revealed->IsValidAttackTarget(candidate))
                    {
                        best = dist;
                        goblin = candidate;
                    }
                }
            }

            if (goblin)
                revealed->AI()->AttackStart(goblin);
            else if (revealed->IsValidAttackTarget(caster))
                revealed->AI()->AttackStart(caster);
        }
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_stonetalon_natural_gas_bomb::HandleHit, EFFECT_0, SPELL_EFFECT_TRIGGER_MISSILE);
    }
};

// ---------------------------------------------------------------------------------------------------------------------------
// E-3: 26082 To Battlescar! - 42055 Krom'gar Demolisher (summoned by 78374 from a parked 35163's spellclick)
//
// What the player sees (sourced: quest text, comment 2010-11-28 [+29]; the DBC spell 78374 and broadcast 41910): at the
// foot of the Cliffwalker Post lift he right-clicks a parked Krom'gar Demolisher; a demolisher appears in front of him and
// he drives it (seat 7964: control, cast, exit at will); its bar has Hurl Boulder and Ram; its kills count for him
// (Unit::Kill credits the charmer). Leaving Battlescar Valley warns him "You will be removed from the Krom'gar Demolisher if
// you do not return to Battlescar Valley." and then takes him out. Leaving the seat or dying ends it.
// Ours: the bar (78371 Hurl Boulder and 78372 Ram are the demolisher spells beside 78374; no source lists the bar, dossier
// W-2), the 10 s grace, Cliffwalker Post (where the demolishers are parked) counting as inside, the despawn.
// ---------------------------------------------------------------------------------------------------------------------------
static uint32 const DemolisherLeaveGraceMs = 10 * IN_MILLISECONDS;

struct npc_stonetalon_kromgar_demolisher : public ScriptedAI
{
    npc_stonetalon_kromgar_demolisher(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _playerGUID = summoner->GetGUID();
        _events.Reset();
        _events.ScheduleEvent(EVENT_DEMOLISHER_CHECK, 1s);
    }

    // The driver's seat charms the demolisher: keep this AI (CreatureAI::OnCharmed would swap it for PossessedAI)
    void OnCharmed(bool apply) override
    {
        if (!apply)
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_PLAYER_CONTROLLED);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    Player* GetDriver() const
    {
        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        return player && player->GetVehicleBase() == me ? player : nullptr;
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (passenger->GetGUID() != _playerGUID)
            return;
        if (apply)
            _boarded = true;
        else if (!_ended)
        {
            _ended = true;
            me->DespawnOrUnsummon(1000);
        }
    }

    bool IsInBattlescar() const
    {
        uint32 const area = me->GetBaseMap()->GetAreaId(me->GetPhaseMask(), me->GetPositionX(), me->GetPositionY(), me->GetPositionZ());
        return area == AREA_BATTLESCAR_VALLEY || area == AREA_CLIFFWALKER_POST;
    }

    void UpdateAI(uint32 diff) override
    {
        if (_ended)
            return;

        _events.Update(diff);
        if (_events.ExecuteEvent() != EVENT_DEMOLISHER_CHECK)
            return;
        _events.ScheduleEvent(EVENT_DEMOLISHER_CHECK, 1s);
        _checks++;

        Player* driver = GetDriver();
        if (!driver)
        {
            // Never seated within 3 s, or gone without the seat-exit hook (logout)
            if (_boarded || _checks >= 3)
            {
                _ended = true;
                me->DespawnOrUnsummon();
            }
            return;
        }

        // The quest abandoned while driving: the demolisher is the quest's, so it lets him out (ours)
        if (driver->GetQuestStatus(QUEST_TO_BATTLESCAR) == QUEST_STATUS_NONE)
        {
            _ended = true;
            driver->ExitVehicle();
            me->DespawnOrUnsummon(1000);
            return;
        }

        if (IsInBattlescar())
        {
            _outsideMs = 0;
            _warned = false;
            return;
        }

        if (!_warned)
        {
            _warned = true;
            Talk(TEXT_DEMOLISHER_LEAVING, driver);
        }
        _outsideMs += 1000;
        if (_outsideMs >= DemolisherLeaveGraceMs)
        {
            _ended = true;
            driver->ExitVehicle();
            me->DespawnOrUnsummon(1000);
        }
    }

private:
    EventMap _events;
    ObjectGuid _playerGUID;
    uint32 _checks = 0;
    uint32 _outsideMs = 0;
    bool _boarded = false;
    bool _warned = false;
    bool _ended = false;
};

// ---------------------------------------------------------------------------------------------------------------------------
// E-5: 26099 Is This Justice? - 42039 High Chieftain Cliffwalker (the static spawn 272771 directs; summoned copies are actors)
//
// What the player sees (sourced: comment 2011-09-29 [+28] gives every line in order, broadcast 41959-41979; 2014-01-05,
// 2012-11-11, 2011-11-27, 2011-03-01, 2011-09-18): on accepting from Cliffwalker he sighs, "Oh Masha...", and yells for the
// General; Grebo comes out of his tent with two Krom'gar Enforcers; the insignia dialogue; "The punishment for you all is
// DEATH!" and all three go straight for the player; after 10-15 s Cliffwalker and Masha join and pull them; Grebo's death
// credits everyone with the quest nearby (2011-03-01: a player who rezzed as he died got it; ours: players lying dead there
// are credited too); "That was for my son!", "Masha, we have to run...".
// A player who is flying when the dialogue ends is not attacked and the event ends with the mobs despawning (2011-11-27).
// Ours, unlike retail (2014-05-15), it can be started again: by accepting, or by coming within 15 yd of Cliffwalker with the
// quest in progress.
// Grebo and his guards are summoned for the event (the static Grebo outside is the quest ender of 26077 / 26082 and stays as
// he is; with the phases he stands in the base state only, the two 42105 statics in the hut until 26099 is taken). Grebo's
// copy keeps his SmartAI (Cleave, Jump Strike, Bladestorm).
// Factions: Grebo's men must fight the player and the two tauren but not the Krom'gar Enforcers, Braves
// and guards around them (85 / 29 share the tauren's 104 masks), so during the fight they take 108 (Syndicate: hostile to
// every player through reputation at war, neutral to every NPC here) and Cliffwalker and Masha take 473 (Ravenholdt, whose
// enemy list holds the Syndicate: hostile to Grebo's men only, neutral to everyone else, players included). No PvP flag
// (dossier E, _core-issues C48). creature_sparring_template keeps both tauren alive (NPC damage never kills them).
// Also here, sourced and needing no phase: the argument on the 26077 balloon's arrival (comments 2010-11-24 [+12/+17],
// 2010-12-06; BT 41940-41946) and Masha's grief at the 26098 turn-in (wiki Betrayal at the Grove notes; BT 41956-41958).
// Ours: the tent spot, the walk, the timings, factions 108 / 473, the 40 yd target search, the 60 yd credit, the restart, the
// despawn of guards still alive after the closing lines, the arrival and turn-in timings.
//
// Phases (S6, SQL 2026_12_01_92): director mode belongs to the static spawn guid CliffwalkerDirectorSpawn, not to "not a
// summon"; a new spawn of 42039 is a plain quest NPC with Cliffwalker's spells. Every actor takes the phases of the player
// the scene is for (GiveActorPhasesOf), not the director's. The director stands in phase 266 (every state before 26101 is
// taken: base, occupied, 26099, after Grebo's death), which every player of his three scenes holds (arrival, grief, 26099
// proximity start and target search); later states have their own Cliffwalker spawns. The static Grebo (base state) is in
// another phase, so the statics are found by spawn id (FindStatic), never by a grid search.
// ---------------------------------------------------------------------------------------------------------------------------
static ObjectGuid::LowType const CliffwalkerDirectorSpawn = 272771;
static ObjectGuid::LowType const GreboStaticSpawn        = 272770;   // outside, beside Cliffwalker: base state only
static ObjectGuid::LowType const MashaStaticSpawn        = 272774;   // alive: every state before 26101 is taken
static Position const GreboTentSpot      = { 2132.0f, 1222.0f, 452.0f, 1.90f };   // inside the hut behind the two 42105 statics
static Position const GreboGuardSpot[2]  = { { 2129.5f, 1225.5f, 452.0f, 1.90f }, { 2134.5f, 1225.0f, 452.0f, 1.90f } };
static Position const GreboStopSpot      = { 2118.5f, 1240.5f, 452.0f, 1.80f };   // facing Cliffwalker (2115.7, 1245.0)
static Position const GreboGuardStop[2]  = { { 2121.5f, 1237.5f, 452.0f, 1.90f }, { 2115.0f, 1236.5f, 452.0f, 1.60f } };
static float const JusticeTargetRange    = 40.0f;
static float const JusticeCreditRange    = 60.0f;
static float const JusticeStartRange     = 15.0f;

struct npc_stonetalon_cliffwalker : public ScriptedAI
{
    npc_stonetalon_cliffwalker(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        _actor = me->IsSummon();
        _director = !_actor && me->GetSpawnId() == CliffwalkerDirectorSpawn;
        ScriptedAI::InitializeAI();
        if (_actor)
        {
            me->ReplaceAllNpcFlags(UNIT_NPC_FLAG_NONE);
            me->SetReactState(REACT_PASSIVE);
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        }
        else if (_director)
        {
            _scene.CancelEvent(EVENT_JUSTICE_PROXIMITY);
            _scene.ScheduleEvent(EVENT_JUSTICE_PROXIMITY, 2s);
        }
    }

    void Reset() override
    {
        _combat.Reset();
        if (!_actor && !_fighting && me->GetFaction() == FACTION_CLIFFWALKERS_FIGHT)
            me->RestoreFaction();
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (!_actor)
            ScriptedAI::MoveInLineOfSight(who);
    }

    // He fights as his SmartAI did: Wrath with SMARTCAST_COMBAT_MOVE, standing at range (review M2)
    void AttackStart(Unit* who) override
    {
        if (!_actor)
            AttackStartCaster(who, 25.0f);
    }

    void EnterCombat(Unit* /*who*/) override
    {
        _combat.Reset();
        _combat.ScheduleEvent(EVENT_CLIFFWALKER_WRATH, 100ms);
        _combat.ScheduleEvent(EVENT_CLIFFWALKER_MOONFIRE, 5s, 9s);
        _combat.ScheduleEvent(EVENT_CLIFFWALKER_REJUVENATION, 1s);
    }

    void OnQuestAccept(Player* player, Quest const* quest) override
    {
        if (_director && quest->GetQuestId() == QUEST_IS_THIS_JUSTICE)
            StartJustice(player);
    }

    // 26098 Betrayal at the Grove turned in: Masha learns of her son's death (wiki: "As you turn in the quest, Masha
    // Cliffwalker cries"); Cliffwalker sends her to the tent, she refuses
    void OnQuestReward(Player* /*player*/, Quest const* quest, uint32 /*opt*/) override
    {
        if (!_director || quest->GetQuestId() != QUEST_BETRAYAL_AT_THE_GROVE || _griefStep)
            return;
        _griefStep = 1;
        _scene.ScheduleEvent(EVENT_GRIEF_STEP, 500ms);
    }

    // The 26077 balloon has set its rider down on the lift bridge: Cliffwalker and Grebo are arguing (one-shot per arrival)
    void SetGUID(ObjectGuid guid, int32 type) override
    {
        if (!_director || type != DATA_BALLOON_ARRIVED || _argumentStep || _running)
            return;
        _arrivedGUID = guid;
        _argumentStep = 1;
        _argumentWaits = 0;
        _scene.ScheduleEvent(EVENT_ARGUMENT_STEP, 1s);
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (_running)
            EndJustice(false);
    }

    Creature* GetGrebo() const { return ObjectAccessor::GetCreature(*me, _greboGUID); }
    Player* GetStarter() const { return ObjectAccessor::GetPlayer(*me, _starterGUID); }

    // The static Masha / Grebo beside him (not a summoned copy, not Masha's corpse spawn), by spawn id: they carry phase
    // ids the director lacks, so a grid search from him would not find them (WorldObject::IsPhased)
    Creature* FindStatic(uint32 entry, float range) const
    {
        ObjectGuid::LowType const spawnId = entry == NPC_MASHA_CLIFFWALKER ? MashaStaticSpawn : GreboStaticSpawn;
        auto const bounds = me->GetMap()->GetCreatureBySpawnIdStore().equal_range(spawnId);
        for (auto itr = bounds.first; itr != bounds.second; ++itr)
        {
            Creature* creature = itr->second;
            if (creature->IsInWorld() && creature->IsAlive() && creature->GetEntry() == entry && me->GetExactDist(creature) <= range)
                return creature;
        }
        return nullptr;
    }

    void StartJustice(Player* player)
    {
        if (_running || _griefStep || !me->IsAlive() || me->IsInCombat())
            return;
        _running = true;
        _fighting = false;
        _greboDead = false;
        _step = 0;
        _idleChecks = 0;
        _argumentStep = 0;
        _scene.CancelEvent(EVENT_ARGUMENT_STEP);
        _starterGUID = player->GetGUID();
        me->setActive(true, ActiveFlags::Script);
        _scene.ScheduleEvent(EVENT_JUSTICE_STEP, 1s);
    }

    Creature* SummonGreboMan(uint32 entry, Position const& spot)
    {
        Creature* man = me->SummonCreature(entry, spot, TEMPSUMMON_MANUAL_DESPAWN);
        if (!man)
            return nullptr;
        GiveActorPhasesOf(man, GetStarter());
        man->ReplaceAllNpcFlags(UNIT_NPC_FLAG_NONE);
        man->SetReactState(REACT_PASSIVE);
        man->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        man->SetWalk(true);
        return man;
    }

    // Grebo "needs to physically reach you" (2011-11-27): a player on the ground near Cliffwalker with the quest in progress,
    // the starter first
    bool IsReachableTarget(Player* player) const
    {
        return player && player->IsInWorld() && player->IsAlive() && player->GetQuestStatus(QUEST_IS_THIS_JUSTICE) == QUEST_STATUS_INCOMPLETE
            && !player->IsFlying() && !player->IsInFlight() && !player->GetVehicle() && player->IsWithinDistInMap(me, JusticeTargetRange)
            && std::fabs(player->GetPositionZ() - me->GetPositionZ()) < 10.0f;
    }

    Player* PickTarget() const
    {
        Player* starter = GetStarter();
        if (IsReachableTarget(starter))
            return starter;
        std::list<Player*> players;
        me->GetPlayerListInGrid(players, JusticeTargetRange);
        Player* best = nullptr;
        for (Player* player : players)
            if (IsReachableTarget(player) && (!best || me->GetExactDist(player) < me->GetExactDist(best)))
                best = player;
        return best;
    }

    void StartFight()
    {
        Player* target = PickTarget();
        if (!target)
        {
            // Nobody Grebo can reach: the event fails and the mobs despawn after his last words (2011-11-27)
            EndJustice(false);
            return;
        }
        _starterGUID = target->GetGUID();
        _fighting = true;
        for (ObjectGuid const& guid : { _greboGUID, _guardGUID[0], _guardGUID[1] })
        {
            Creature* man = ObjectAccessor::GetCreature(*me, guid);
            if (!man || !man->IsAlive())
                continue;
            man->SetFaction(FACTION_GREBO_HOSTILE);
            man->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
            man->SetReactState(REACT_AGGRESSIVE);
            man->SetWalk(false);
            man->AI()->AttackStart(target);
        }
        _scene.ScheduleEvent(EVENT_JUSTICE_STEP, 12s);         // the tauren join after 10-15 s (2014-01-05)
        _scene.ScheduleEvent(EVENT_JUSTICE_FIGHT_CHECK, 1s);
    }

    // The two tauren "pull both General Grebo and the two Krom'Gar Enforcers" (2014-01-05): Cliffwalker takes Grebo, Masha
    // a guard while one stands (then Grebo)
    void TaurenJoin()
    {
        Creature* grebo = GetGrebo();
        if (!grebo || !grebo->IsAlive())
            return;
        me->SetFaction(FACTION_CLIFFWALKERS_FIGHT);
        AttackStart(grebo);
        if (Creature* masha = FindStatic(NPC_MASHA_CLIFFWALKER, 40.0f))
        {
            _mashaGUID = masha->GetGUID();
            masha->SetFaction(FACTION_CLIFFWALKERS_FIGHT);
            Creature* target = grebo;
            for (ObjectGuid const& guid : _guardGUID)
                if (Creature* guard = ObjectAccessor::GetCreature(*me, guid))
                    if (guard->IsAlive())
                    {
                        target = guard;
                        break;
                    }
            if (masha->IsAIEnabled)
                masha->AI()->AttackStart(target);
        }
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        if (!_running || summon->GetGUID() != _greboGUID || _greboDead)
            return;
        _greboDead = true;

        // Credit to everyone with the quest near the body, alive or lying dead (released spirits far away miss it, 2011-09-18)
        std::list<Player*> players;
        Trinity::AnyPlayerInObjectRangeCheck check(summon, JusticeCreditRange, false);
        Trinity::PlayerListSearcher<Trinity::AnyPlayerInObjectRangeCheck> searcher(summon, players, check);
        summon->VisitNearbyWorldObject(JusticeCreditRange, searcher);
        for (Player* player : players)
            if (player->GetQuestStatus(QUEST_IS_THIS_JUSTICE) == QUEST_STATUS_INCOMPLETE)
                player->KilledMonsterCredit(NPC_GENERAL_GREBO, summon->GetGUID());

        _step = 100;
        _scene.CancelEvent(EVENT_JUSTICE_STEP);
        _scene.CancelEvent(EVENT_JUSTICE_FIGHT_CHECK);
        _scene.ScheduleEvent(EVENT_JUSTICE_STEP, 2500ms);
    }

    // Ends the event once: every summon goes, the tauren take back their faction, the event can run again after a pause
    void EndJustice(bool success)
    {
        if (!_running)
            return;
        _running = false;
        _fighting = false;
        _scene.CancelEvent(EVENT_JUSTICE_STEP);
        _scene.CancelEvent(EVENT_JUSTICE_FIGHT_CHECK);
        for (ObjectGuid const& guid : { _greboGUID, _guardGUID[0], _guardGUID[1] })
            if (Creature* man = ObjectAccessor::GetCreature(*me, guid))
                man->DespawnOrUnsummon(success && !man->IsAlive() ? 5000 : 2000);
        _greboGUID.Clear();
        _guardGUID[0].Clear();
        _guardGUID[1].Clear();
        if (me->GetFaction() == FACTION_CLIFFWALKERS_FIGHT)
            me->RestoreFaction();
        if (Creature* masha = ObjectAccessor::GetCreature(*me, _mashaGUID))
            if (masha->GetFaction() == FACTION_CLIFFWALKERS_FIGHT)
                masha->RestoreFaction();
        _mashaGUID.Clear();
        me->setActive(false, ActiveFlags::Script);
        _restartPauseMs = success ? 10 * IN_MILLISECONDS : 15 * IN_MILLISECONDS;
    }

    // One step of the dialogue; returns the delay to the next step (0: the step schedules what follows itself)
    Milliseconds JusticeStep()
    {
        Creature* grebo = GetGrebo();
        Player* starter = GetStarter();
        switch (_step++)
        {
            case 0: Talk(TEXT_CLIFFWALKER_SIGHS); return 2500ms;
            case 1: Talk(TEXT_CLIFFWALKER_OH_MASHA); return 4000ms;
            case 2: Talk(TEXT_CLIFFWALKER_GENERAL); return 3000ms;
            case 3:
            {
                grebo = SummonGreboMan(NPC_GENERAL_GREBO, GreboTentSpot);
                if (!grebo)
                {
                    EndJustice(false);
                    return 0ms;
                }
                _greboGUID = grebo->GetGUID();
                grebo->GetMotionMaster()->MovePoint(1, GreboStopSpot);
                for (uint8 i = 0; i < 2; ++i)
                    if (Creature* guard = SummonGreboMan(NPC_GREBO_ENFORCER, GreboGuardSpot[i]))
                    {
                        _guardGUID[i] = guard->GetGUID();
                        guard->GetMotionMaster()->MovePoint(1, GreboGuardStop[i]);
                    }
                return 2500ms;
            }
            case 4: if (grebo) grebo->AI()->Talk(TEXT_GREBO_FOOLISH); return 4500ms;
            case 5:
                if (grebo)
                {
                    grebo->SetFacingToObject(me);
                    grebo->AI()->Talk(TEXT_GREBO_MEANING);
                }
                me->SetFacingTo(me->GetAngle(&GreboStopSpot));
                return 4000ms;
            case 6: Talk(TEXT_CLIFFWALKER_LOSE_THIS); return 4000ms;
            case 7: if (grebo) grebo->AI()->Talk(TEXT_GREBO_INSIGNIA); return 5000ms;
            case 8: Talk(TEXT_CLIFFWALKER_FOUND_IT, starter); return 3000ms;
            case 9: Talk(TEXT_CLIFFWALKER_CORPSE); return 5000ms;
            case 10: if (grebo) grebo->AI()->Talk(TEXT_GREBO_LAUGHS); return 2500ms;
            case 11: if (grebo) grebo->AI()->Talk(TEXT_GREBO_WEAK); return 4500ms;
            case 12: if (grebo) grebo->AI()->Talk(TEXT_GREBO_DISGRACE, starter); return 5000ms;
            case 13: if (grebo) grebo->AI()->Talk(TEXT_GREBO_DEATH); return 1500ms;
            case 14: StartFight(); return 0ms;
            case 15: TaurenJoin(); return 0ms;
            // after Grebo's death
            case 100: Talk(TEXT_CLIFFWALKER_FOR_MY_SON); return 5000ms;
            case 101: Talk(TEXT_CLIFFWALKER_RUN); return 4000ms;
            case 102: EndJustice(true); return 0ms;
            default: return 0ms;
        }
    }

    // The arrival argument (order from the 2010-11-24 [+17] comment); returns the delay to the next line, 0 at the end
    Milliseconds ArgumentStep()
    {
        Creature* grebo = FindStatic(NPC_GENERAL_GREBO, 30.0f);
        if (!grebo || _running)
            return 0ms;
        Player* arrived = ObjectAccessor::GetPlayer(*me, _arrivedGUID);
        // The lines are says (BT 41940-41946): they start once the player set down on the bridge (60 yd off) has come within
        // 25 yd of Cliffwalker, waiting up to 60 s (re-walk R1-2)
        if (_argumentStep == 1 && (!arrived || !arrived->IsWithinDistInMap(me, 25.0f)))
            return ++_argumentWaits < 60 ? 1000ms : 0ms;
        switch (_argumentStep++)
        {
            case 1: me->SetFacingToObject(grebo); Talk(TEXT_CLIFFWALKER_OUTRAGEOUS, arrived); return 4500ms;
            case 2: Talk(TEXT_CLIFFWALKER_DRUIDS, arrived); return 6500ms;
            case 3: grebo->AI()->Talk(TEXT_GREBO_TREASON, arrived); return 4500ms;
            case 4: grebo->AI()->Talk(TEXT_GREBO_SCOUTS, arrived); return 7000ms;
            case 5: grebo->AI()->Talk(TEXT_GREBO_AUTHORITY, arrived); return 8000ms;
            case 6: Talk(TEXT_CLIFFWALKER_PROOF, arrived); return 0ms;
            default: return 0ms;
        }
    }

    Milliseconds GriefStep()
    {
        Creature* masha = FindStatic(NPC_MASHA_CLIFFWALKER, 40.0f);
        if (!masha)
            return 0ms;
        switch (_griefStep++)
        {
            case 1: masha->AI()->Talk(TEXT_MASHA_MY_BABY); return 3500ms;
            case 2: me->SetFacingToObject(masha); Talk(TEXT_CLIFFWALKER_HIDE); return 4000ms;
            case 3: masha->AI()->Talk(TEXT_MASHA_HUNTRESS); return 0ms;
            default: return 0ms;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (_actor)
            return;

        if (_restartPauseMs)
            _restartPauseMs = _restartPauseMs > diff ? _restartPauseMs - diff : 0;

        _scene.Update(diff);
        while (uint32 eventId = _scene.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_JUSTICE_STEP:
                {
                    if (!_running)
                        break;
                    // Grebo gone during the dialogue (a GM, a grid reload): end it
                    if (_step > 3 && _step < 100 && !GetGrebo())
                    {
                        EndJustice(false);
                        break;
                    }
                    Milliseconds const next = JusticeStep();
                    if (_running && next > 0ms)
                        _scene.ScheduleEvent(EVENT_JUSTICE_STEP, next);
                    break;
                }
                case EVENT_JUSTICE_FIGHT_CHECK:
                {
                    if (!_running || !_fighting)
                        break;
                    Creature* grebo = GetGrebo();
                    // Grebo's copy out of the fight for 6 s (everybody he fought dead or gone, an evade): the event fails
                    if (!grebo || (grebo->IsAlive() && !grebo->IsInCombat() && ++_idleChecks >= 6))
                    {
                        EndJustice(false);
                        break;
                    }
                    if (grebo->IsInCombat())
                        _idleChecks = 0;
                    _scene.ScheduleEvent(EVENT_JUSTICE_FIGHT_CHECK, 1s);
                    break;
                }
                case EVENT_JUSTICE_PROXIMITY:
                {
                    _scene.ScheduleEvent(EVENT_JUSTICE_PROXIMITY, 2s);
                    if (_running || _restartPauseMs || !me->IsAlive() || me->IsInCombat())
                        break;
                    std::list<Player*> players;
                    me->GetPlayerListInGrid(players, JusticeStartRange);
                    for (Player* player : players)
                        if (player->IsAlive() && player->GetQuestStatus(QUEST_IS_THIS_JUSTICE) == QUEST_STATUS_INCOMPLETE)
                        {
                            StartJustice(player);
                            break;
                        }
                    break;
                }
                case EVENT_ARGUMENT_STEP:
                {
                    Milliseconds const next = _argumentStep ? ArgumentStep() : 0ms;
                    if (next > 0ms)
                        _scene.ScheduleEvent(EVENT_ARGUMENT_STEP, next);
                    else
                        _argumentStep = 0;
                    break;
                }
                case EVENT_GRIEF_STEP:
                {
                    Milliseconds const next = _griefStep ? GriefStep() : 0ms;
                    if (next > 0ms)
                        _scene.ScheduleEvent(EVENT_GRIEF_STEP, next);
                    else
                        _griefStep = 0;
                    break;
                }
                default:
                    break;
            }
        }

        if (!UpdateVictim())
            return;

        _combat.Update(diff);
        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _combat.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CLIFFWALKER_WRATH:
                    DoCastVictim(SPELL_CLIFFWALKER_WRATH);
                    _combat.ScheduleEvent(EVENT_CLIFFWALKER_WRATH, 3400ms, 4700ms);
                    break;
                case EVENT_CLIFFWALKER_MOONFIRE:
                    DoCastVictim(SPELL_CLIFFWALKER_MOONFIRE);
                    _combat.ScheduleEvent(EVENT_CLIFFWALKER_MOONFIRE, 17s, 22s);
                    break;
                case EVENT_CLIFFWALKER_REJUVENATION:
                    if (HealthBelowPct(40))
                    {
                        DoCast(me, SPELL_CLIFFWALKER_REJUVENATION);
                        _combat.ScheduleEvent(EVENT_CLIFFWALKER_REJUVENATION, 14s, 21s);
                    }
                    else
                        _combat.ScheduleEvent(EVENT_CLIFFWALKER_REJUVENATION, 1s);
                    break;
                default:
                    break;
            }
            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

private:
    EventMap _scene;
    EventMap _combat;
    ObjectGuid _starterGUID;
    ObjectGuid _greboGUID;
    ObjectGuid _guardGUID[2];
    ObjectGuid _mashaGUID;
    ObjectGuid _arrivedGUID;
    uint32 _restartPauseMs = 0;
    uint8 _step = 0;
    uint8 _idleChecks = 0;
    uint8 _argumentStep = 0;
    uint8 _argumentWaits = 0;
    uint8 _griefStep = 0;
    bool _actor = false;
    bool _director = false;
    bool _running = false;
    bool _fighting = false;
    bool _greboDead = false;
};

// ---------------------------------------------------------------------------------------------------------------------------
// E-6: 26115 To Be Horde... - 42106 Overlord Krom'gar at Cliffwalker Post (the static quest giver directs the scene; his
// summoned copy is an actor)
//
// What the player sees (sourced: comments 2011-05-01 [+89] and 2011-05-18 [+26] give the lines, the order and the actions
// between them; broadcast 42029-42077 with their sounds; wiki; Wowhead pins of Garrosh 42124; the DBC spells): on accepting,
// Krom'gar "Watch now, Cliffwalker..."; the kneeling Cliffwalker "You are about to cross a terrible threshold..."; Krom'gar
// releases the balloon with the goblin bomb, it floats to Thal'darah Grove and drops the bomb, which explodes there;
// "Look upon the world, Cliffwalker, and see the might of the Horde!"; a portal from Orgrimmar forms and Garrosh comes out
// with his Kor'kron, who go off to deal with Krom'gar's Enforcers (Kor'kron comment 2010-12-04); Garrosh walks up to
// Krom'gar, who bows, then cowers through the long dialogue; Garrosh lifts him by the throat (78666 / 84749 Garrosh Choke,
// Krom'gar on Garrosh's vehicle seat as 78668 Ride Garrosh does), carries him to the edge of the lift bridge, "YOU ARE
// DISMISSED.", drops him to his death, and turns to the player: "And you, $r!"; Cliffwalker stands and pleads; Garrosh's
// last lines; the credit 78671 (KILL_CREDIT2 42124 on the friendly players within 20 yd of the caster: "only if standing
// near Cliffwalker on the bridge", 2011-07-30). It is one shared scene: a player who accepts while it runs watches the rest
// and is credited at the end if he stands near Cliffwalker; afterwards it can run again (on accepting, or by coming within
// 15 yd of Krom'gar with the quest in progress, which also restarts it for a player who missed the credit).
// Every actor is a summoned copy (Krom'gar, Cliffwalker, the balloon and bomb, the portal, Garrosh, six Kor'kron), so the
// scene does not depend on the static Cliffwalker Post layers. With the phases (S6, SQL 2026_12_01_92 / _93 / _95) the static
// Krom'gar, the kneeling static Cliffwalker and the parked balloon and bomb are hidden once 26115 is taken, the static
// Garrosh shows once it is rewarded, and the crater (terrain swap 731) replaces the grove from the credit on. The scene is
// directed by the Phasing Controller 42209 at the dock (no phase id: it sees every player); the static Krom'gar, the quest
// giver, hands the accept to it.
// Ours: the positions (on the lift bridge, beside the statics they copy), the balloon's route and speed, the explosion
// visual (81912 "Huge Explosion"; no source names one), where the Kor'kron go, Krom'gar's fall and death off the south side
// of the bridge, the timings (~4 minutes, retail ~5), the restart, Cliffwalker as the credit's caster (also crediting the
// players in the same 20 yd directly, in case the cast finds no target).
// ---------------------------------------------------------------------------------------------------------------------------
static Position const FinaleKromgarSpot    = { 2067.9f, 1213.5f, 450.9f, 0.36f };   // the static Krom'gar's spot (spawn 311308)
static Position const FinaleCliffwalkerSpot = { 2063.6f, 1211.4f, 450.9f, 2.52f };  // kneeling on the bridge, facing the grove
static Position const FinaleBalloonSpot    = { 2054.3f, 1217.4f, 451.8f, 1.97f };   // the parked balloon 42123 (spawn 318324)
static Position const FinaleBalloonPath[] =
{
    { 2046.0f, 1226.0f, 462.0f, 0.0f },
    { 2000.0f, 1260.0f, 452.0f, 0.0f },
    { 1900.0f, 1330.0f, 420.0f, 0.0f },
    { 1760.0f, 1430.0f, 350.0f, 0.0f },
    { 1640.0f, 1515.0f, 290.0f, 0.0f },
    { 1595.0f, 1548.0f, 270.0f, 0.0f },   // over Thal'darah Grove (Orthus' tree at 1578.8, 1560.7; roofs to z 194)
};
static Position const FinaleBalloonAway    = { 1560.0f, 1600.0f, 330.0f, 0.0f };
static Position const FinalePortalSpot     = { 2083.5f, 1221.0f, 451.9f, 3.50f };   // beside the static portal 42127 (spawn 311309)
static Position const FinaleGarroshStop    = { 2073.0f, 1216.5f, 450.9f, 3.50f };   // facing Krom'gar (Wowhead pins 45.4,33.8 -> 45.6,34)
static Position const FinaleBridgeEdge     = { 2058.0f, 1208.5f, 450.9f, 5.16f };   // facing off the south side of the bridge
static Position const FinaleKromgarDrop    = { 2060.6f, 1203.1f, 450.9f, 5.16f };   // 6 yd out from the edge: ground at z 413
static Position const FinaleKorkronSpots[6] =
{
    { 2097.0f, 1226.0f, 452.0f, 0.0f }, { 2091.0f, 1231.0f, 452.2f, 0.0f }, { 2104.0f, 1240.0f, 452.0f, 0.0f },
    { 2108.0f, 1222.0f, 452.1f, 0.0f }, { 2110.0f, 1236.0f, 452.0f, 0.0f }, { 2100.0f, 1219.0f, 452.0f, 0.0f },
};
static float const FinaleBalloonFlightRate = 1.7f;   // x 7 = ~12 yd/s: ~50 s to the grove (ours)
static float const FinaleCreditRange       = 20.0f;  // 78671's radius (SpellEffect max radius index 9)
static float const FinaleStartRange        = 15.0f;
static float const FinalePropVisibility    = 700.0f; // balloon and bomb seen from the bridge ~600 yd away (zone only)
// Phases (S6 fix round 1): director mode belongs to the Phasing Controller's spawn 311249 (invisible, not selectable, no phase
// id, 8.7 yd from Krom'gar), so its grid searches (proximity start, GetHero, watchdog) see every player, and the static
// Krom'gar 311308 (phase 201: 26101 taken, 26115 not taken) can vanish the moment the player takes 26115 instead of standing
// under his copy. Krom'gar's accept hook forwards to the director by spawn id. Every actor takes the phases of the player the
// scene is for (GiveActorPhasesOf); if there is no such player, an actor keeps the director's (none): seen by everyone.
static ObjectGuid::LowType const KromgarDirectorSpawn = 311249;   // 42209 Phasing Controller at the dock
static ObjectGuid::LowType const KromgarGiverSpawn    = 311308;   // 42106 Overlord Krom'gar, 26101 ender / 26115 giver

enum StonetalonFinale
{
    QUEST_TO_BE_HORDE               = 26115,
    NPC_OVERLORD_KROMGAR_POST       = 42106,
    NPC_GARROSH_HELLSCREAM          = 42124,
    NPC_FINALE_BALLOON              = 42123,
    NPC_FINALE_BOMB                 = 42122,
    NPC_PORTAL_FROM_ORGRIMMAR       = 42127,
    NPC_KORKRON_HONOR_GUARD         = 42165,
    SPELL_GARROSH_CHOKE_GARROSH     = 78666,
    SPELL_GARROSH_CHOKE_KROMGAR     = 84749,
    SPELL_FINALE_CREDIT             = 78671,
    SPELL_FINALE_EXPLOSION          = 81912,   // ours: a self-cast "Huge Explosion" visual
    DATA_FINALE_START               = 2,

    // creature_text 42106 Overlord Krom'gar (Cliffwalker Post)
    TEXT_KROMGAR_WATCH              = 0,       // BT 42029
    TEXT_KROMGAR_LOOK               = 1,       // BT 42045
    TEXT_KROMGAR_COMMAND            = 2,       // BT 42049
    TEXT_KROMGAR_SIR                = 3,       // BT 42053
    TEXT_KROMGAR_NO                 = 4,       // BT 42055
    // creature_text 42039 High Chieftain Cliffwalker (groups 0-7 are 26099's)
    TEXT_CLIFFWALKER_THRESHOLD      = 10,      // BT 42030
    TEXT_CLIFFWALKER_WAIT           = 11,      // BT 42067 "$n ... $g He:She;"
    TEXT_CLIFFWALKER_MERCY          = 12,      // BT 42068
    // creature_text 42124 Garrosh Hellscream: groups 0-19 = BT 42047 42050 42051 42054 42056 42057-42066 42069 42070 42075-42077
    TEXT_GARROSH_WHAT_HAVE_YOU_DONE = 0,
    TEXT_GARROSH_AND_YOU            = 14,      // BT 42066 "$r"
    TEXT_GARROSH_LAST               = 19,
};

enum StonetalonFinaleEvents
{
    EVENT_FINALE_STEP = 100,
    EVENT_FINALE_WATCHDOG,
    EVENT_FINALE_PROXIMITY,
};

struct npc_stonetalon_kromgar_finale : public ScriptedAI
{
    npc_stonetalon_kromgar_finale(Creature* creature) : ScriptedAI(creature), _summons(creature) { }

    void InitializeAI() override
    {
        _actor = me->IsSummon();
        _director = !_actor && me->GetSpawnId() == KromgarDirectorSpawn;
        ScriptedAI::InitializeAI();
        if (_actor)
        {
            me->ReplaceAllNpcFlags(UNIT_NPC_FLAG_NONE);
            me->SetReactState(REACT_PASSIVE);
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        }
        else if (_director)
        {
            _events.CancelEvent(EVENT_FINALE_PROXIMITY);
            _events.ScheduleEvent(EVENT_FINALE_PROXIMITY, 2s);
        }
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (!_actor)
            ScriptedAI::MoveInLineOfSight(who);
    }

    void AttackStart(Unit* who) override
    {
        if (!_actor)
            ScriptedAI::AttackStart(who);
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);
    }

    // The actor copy only ever rides Garrosh's seat: Garrosh lets go of him 6 yd out from the bridge edge, and the creature
    // falls from there (Unit::_ExitVehicle). Unit::ExitVehicle ignores a position in this core, so it goes through this hook.
    void GetVehicleExitPosition(Vehicle* /*vehicle*/, int8 /*seatId*/, Position& pos) override
    {
        if (_actor)
            pos.Relocate(FinaleKromgarDrop);
    }

    void OnQuestAccept(Player* player, Quest const* quest) override
    {
        if (_actor || quest->GetQuestId() != QUEST_TO_BE_HORDE || me->GetSpawnId() != KromgarGiverSpawn)
            return;
        // The giver hands the start to the director (spawn-id lookup: the director has no phase id, the giver has one)
        auto const bounds = me->GetMap()->GetCreatureBySpawnIdStore().equal_range(KromgarDirectorSpawn);
        for (auto itr = bounds.first; itr != bounds.second; ++itr)
            if (itr->second->IsInWorld() && itr->second->IsAIEnabled)
                itr->second->AI()->SetGUID(player->GetGUID(), DATA_FINALE_START);
    }

    void SetGUID(ObjectGuid guid, int32 type) override
    {
        if (!_director || type != DATA_FINALE_START)
            return;
        if (Player* player = ObjectAccessor::GetPlayer(*me, guid))
            StartFinale(player);
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (_director)
            EndFinale();
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (_actor)
            return;
        ScriptedAI::EnterEvadeMode(why);
    }

    Creature* Get(ObjectGuid const& guid) const { return ObjectAccessor::GetCreature(*me, guid); }

    // The player the lines with $n / $r / $g name: the one who started it while he is about, else the nearest with the quest
    Player* GetHero() const
    {
        Player* hero = ObjectAccessor::GetPlayer(*me, _heroGUID);
        if (hero && hero->IsInWorld() && hero->IsWithinDistInMap(me, 60.0f))
            return hero;
        std::list<Player*> players;
        me->GetPlayerListInGrid(players, 60.0f);
        Player* best = nullptr;
        for (Player* player : players)
            if (HasQuestInLog(player, QUEST_TO_BE_HORDE) && (!best || me->GetExactDist(player) < me->GetExactDist(best)))
                best = player;
        return best;
    }

    Creature* SummonActor(uint32 entry, Position const& spot)
    {
        Creature* actor = me->SummonCreature(entry, spot, TEMPSUMMON_MANUAL_DESPAWN);
        if (!actor)
            return nullptr;
        GiveActorPhasesOf(actor, GetHero());
        actor->ReplaceAllNpcFlags(UNIT_NPC_FLAG_NONE);
        actor->SetReactState(REACT_PASSIVE);
        actor->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        return actor;
    }

    void StartFinale(Player* player)
    {
        if (_running || !me->IsAlive() || me->IsInCombat())
            return;
        _running = true;
        _step = 0;
        _waitChecks = 0;
        _noPlayerChecks = 0;
        _heroGUID = player->GetGUID();
        me->setActive(true, ActiveFlags::Script);
        _events.ScheduleEvent(EVENT_FINALE_STEP, 1s);
        _events.ScheduleEvent(EVENT_FINALE_WATCHDOG, 5s);
    }

    void EndFinale()
    {
        if (!_running)
            return;
        _running = false;
        _events.CancelEvent(EVENT_FINALE_STEP);
        _events.CancelEvent(EVENT_FINALE_WATCHDOG);
        _summons.DespawnAll();
        _kromgarGUID.Clear();
        _cliffwalkerGUID.Clear();
        _balloonGUID.Clear();
        _bombGUID.Clear();
        _garroshGUID.Clear();
        me->setActive(false, ActiveFlags::Script);
        _restartPauseMs = 15 * IN_MILLISECONDS;
    }

    void Credit()
    {
        Creature* cliffwalker = Get(_cliffwalkerGUID);
        if (!cliffwalker)
            return;
        cliffwalker->CastSpell(cliffwalker, SPELL_FINALE_CREDIT, true);
        std::list<Player*> players;
        cliffwalker->GetPlayerListInGrid(players, FinaleCreditRange);
        for (Player* player : players)
            if (player->GetQuestStatus(QUEST_TO_BE_HORDE) == QUEST_STATUS_INCOMPLETE)
                player->KilledMonsterCredit(NPC_GARROSH_HELLSCREAM);
    }

    static bool MoveDone(Creature* creature)
    {
        return !creature || creature->movespline->Finalized();
    }

    void GarroshTalk(uint8 group, WorldObject const* target = nullptr)
    {
        if (Creature* garrosh = Get(_garroshGUID))
            if (garrosh->IsAIEnabled)
                garrosh->AI()->Talk(group, target);
    }

    void KromgarTalk(uint8 group)
    {
        if (Creature* kromgar = Get(_kromgarGUID))
            kromgar->AI()->Talk(group);
    }

    // One step of the scene; returns the delay to the next step (0: stop, the scene ended)
    Milliseconds FinaleStep()
    {
        Creature* kromgar = Get(_kromgarGUID);
        Creature* cliffwalker = Get(_cliffwalkerGUID);
        Creature* garrosh = Get(_garroshGUID);
        Creature* balloon = Get(_balloonGUID);
        Creature* bomb = Get(_bombGUID);

        switch (_step++)
        {
            case 0:
            {
                kromgar = SummonActor(NPC_OVERLORD_KROMGAR_POST, FinaleKromgarSpot);
                cliffwalker = SummonActor(NPC_HIGH_CHIEFTAIN_CLIFFWALKER, FinaleCliffwalkerSpot);
                balloon = SummonActor(NPC_FINALE_BALLOON, FinaleBalloonSpot);
                bomb = SummonActor(NPC_FINALE_BOMB, FinaleBalloonSpot);
                if (!kromgar || !cliffwalker || !balloon || !bomb)
                {
                    EndFinale();
                    return 0ms;
                }
                _kromgarGUID = kromgar->GetGUID();
                _cliffwalkerGUID = cliffwalker->GetGUID();
                _balloonGUID = balloon->GetGUID();
                _bombGUID = bomb->GetGUID();
                kromgar->SetStandState(UNIT_STAND_STATE_STAND);    // mop's template addon still kneels him (S1's _40 fixes it)
                cliffwalker->SetStandState(UNIT_STAND_STATE_KNEEL);
                // The flight to the grove is watched from the bridge ~600 yd away (2011-02-25: "set your view distance high")
                // (SetVisibilityDistanceOverride is read by nothing in this core; the custom distance is what
                // WorldObject::GetVisibilityRange / GetSightRange use)
                for (Creature* prop : { balloon, bomb })
                {
                    prop->SetCustomVisibilityDistance(FinalePropVisibility, true);
                    prop->setActive(true, ActiveFlags::Script);
                }
                balloon->SetCanFly(true);
                balloon->SetDisableGravity(true);
                balloon->SetSpeed(MOVE_FLIGHT, FinaleBalloonFlightRate, true);
                bomb->EnterVehicle(balloon, 0);   // seat 7968, 8 yd under the balloon, as the parked one
                return 2000ms;
            }
            case 1:
            {
                // A bomb that could not board stays out of the scene (it would explode at the dock); the balloon carries the
                // explosion then
                if (bomb && bomb->GetVehicleBase() != balloon)
                {
                    bomb->DespawnOrUnsummon();
                    _bombGUID.Clear();
                }
                if (kromgar && cliffwalker)
                    kromgar->SetFacingToObject(cliffwalker);
                KromgarTalk(TEXT_KROMGAR_WATCH);
                return 7000ms;
            }
            case 2:
                if (cliffwalker)
                    cliffwalker->AI()->Talk(TEXT_CLIFFWALKER_THRESHOLD);
                return 8000ms;
            case 3:
            {
                // Krom'gar releases the balloon
                if (kromgar)
                {
                    kromgar->SetFacingTo(kromgar->GetAngle(&FinaleBalloonPath[std::extent<decltype(FinaleBalloonPath)>::value - 1]));
                    kromgar->HandleEmoteCommand(EMOTE_ONESHOT_POINT);
                }
                if (!balloon)
                    return 1000ms;
                std::vector<Position> path;
                path.push_back(balloon->GetPosition());
                for (Position const& point : FinaleBalloonPath)
                    path.push_back(point);
                balloon->GetMotionMaster()->MoveSmoothPath(1, path.data(), path.size(), false, true);
                _waitChecks = 0;
                return 2000ms;
            }
            case 4:
                // Wait for the balloon over the grove (at most ~90 s)
                if (!MoveDone(balloon) && ++_waitChecks < 180)
                {
                    --_step;
                    return 500ms;
                }
                if (bomb)
                {
                    bomb->ExitVehicle();   // let go at the balloon; it falls (no flight), Unit::_ExitVehicle
                }
                return 3500ms;
            case 5:
                if (bomb)
                {
                    bomb->CastSpell(bomb, SPELL_FINALE_EXPLOSION, true);
                    bomb->DespawnOrUnsummon(1500);
                    _bombGUID.Clear();
                }
                else if (balloon)
                    balloon->CastSpell(balloon, SPELL_FINALE_EXPLOSION, true);
                if (balloon)
                {
                    Position const away[2] = { balloon->GetPosition(), FinaleBalloonAway };
                    balloon->GetMotionMaster()->MoveSmoothPath(2, away, 2, false, true);
                    balloon->DespawnOrUnsummon(8000);
                    _balloonGUID.Clear();
                }
                return 3000ms;
            case 6:
                if (kromgar)
                    kromgar->HandleEmoteCommand(EMOTE_ONESHOT_ROAR);
                KromgarTalk(TEXT_KROMGAR_LOOK);
                return 6000ms;
            case 7:
                SummonActor(NPC_PORTAL_FROM_ORGRIMMAR, FinalePortalSpot);
                return 2500ms;
            case 8:
            {
                garrosh = SummonActor(NPC_GARROSH_HELLSCREAM, FinalePortalSpot);
                if (!garrosh)
                {
                    EndFinale();
                    return 0ms;
                }
                _garroshGUID = garrosh->GetGUID();
                garrosh->SetWalk(true);
                garrosh->GetMotionMaster()->MovePoint(1, FinaleGarroshStop, false);
                for (Position const& spot : FinaleKorkronSpots)
                {
                    Position start = FinalePortalSpot;
                    start.m_positionX += frand(-1.5f, 1.5f);
                    start.m_positionY += frand(-1.5f, 1.5f);
                    if (Creature* guard = SummonActor(NPC_KORKRON_HONOR_GUARD, start))
                        guard->GetMotionMaster()->MovePoint(1, spot);
                }
                _waitChecks = 0;
                return 1000ms;
            }
            case 9:
                if (!MoveDone(garrosh) && ++_waitChecks < 30)
                {
                    --_step;
                    return 500ms;
                }
                if (garrosh && kromgar)
                {
                    garrosh->SetFacingToObject(kromgar);
                    kromgar->SetFacingToObject(garrosh);
                }
                GarroshTalk(TEXT_GARROSH_WHAT_HAVE_YOU_DONE);
                return 3500ms;
            case 10:
                if (kromgar)
                    kromgar->HandleEmoteCommand(EMOTE_ONESHOT_BOW);
                return 2000ms;
            case 11: KromgarTalk(TEXT_KROMGAR_COMMAND); return 5000ms;
            case 12: GarroshTalk(1); return 3000ms;   // My command?
            case 13: GarroshTalk(2); return 4500ms;   // Was my command to murder innocents, Krom'gar?
            case 14: KromgarTalk(TEXT_KROMGAR_SIR); return 4000ms;
            case 15: GarroshTalk(3); return 3500ms;   // Am I a murderer, Krom'gar?
            case 16: KromgarTalk(TEXT_KROMGAR_NO); return 3000ms;
            case 17: GarroshTalk(4); return 4500ms;   // Then I ask you again: WHAT HAVE YOU DONE!
            case 18:
                if (kromgar)
                    kromgar->SetEmoteState(EMOTE_STATE_COWER);
                return 2000ms;
            case 19: GarroshTalk(5); return 7000ms;   // I sent you into Stonetalon Mountains with an army...
            case 20: GarroshTalk(6); return 6000ms;   // Instead, you laid waste to the land...
            case 21: GarroshTalk(7); return 7000ms;   // I spent a very long time in Northrend...
            case 22: GarroshTalk(8); return 6500ms;   // While there, a wise old war hero...
            case 23: GarroshTalk(9); return 7000ms;   // "Honor," Krom'gar...
            case 24: GarroshTalk(10); return 4500ms;  // Overlord Krom'gar, you have disgraced the Horde.
            case 25: GarroshTalk(11); return 4000ms;  // You have brought shame to us as a people.
            case 26: GarroshTalk(12); return 5000ms;  // By my right as Warchief, I hereby relieve you of duty.
            case 27:
                // Garrosh picks Krom'gar up by the throat
                if (!garrosh || !kromgar)
                    return 1000ms;
                kromgar->SetEmoteState(EMOTE_ONESHOT_NONE);
                garrosh->CastSpell(garrosh, SPELL_GARROSH_CHOKE_GARROSH, true);
                kromgar->CastSpell(kromgar, SPELL_GARROSH_CHOKE_KROMGAR, true);
                kromgar->EnterVehicle(garrosh, 0);   // seat 7969, held in front of him (as 78668 Ride Garrosh)
                return 1500ms;
            case 28:
                if (garrosh)
                    garrosh->GetMotionMaster()->MovePoint(2, FinaleBridgeEdge, false);
                _waitChecks = 0;
                return 1000ms;
            case 29:
                if (!MoveDone(garrosh) && ++_waitChecks < 30)
                {
                    --_step;
                    return 500ms;
                }
                if (garrosh)
                    garrosh->SetFacingTo(FinaleBridgeEdge.GetOrientation());
                return 1000ms;
            case 30: GarroshTalk(13); return 2500ms;  // YOU ARE DISMISSED.
            case 31:
                if (kromgar)
                {
                    kromgar->RemoveAurasDueToSpell(SPELL_GARROSH_CHOKE_KROMGAR);
                    kromgar->ExitVehicle();   // GetVehicleExitPosition: off the south side of the bridge
                }
                if (garrosh)
                    garrosh->RemoveAurasDueToSpell(SPELL_GARROSH_CHOKE_GARROSH);
                return 3000ms;
            case 32:
                if (kromgar && kromgar->IsAlive() && garrosh)
                    garrosh->Kill(kromgar, false);
                if (garrosh)
                    if (Player* hero = GetHero())
                        garrosh->SetFacingToObject(hero);
                return 1000ms;
            case 33: GarroshTalk(TEXT_GARROSH_AND_YOU, GetHero()); return 3500ms;
            case 34:
                if (cliffwalker)
                {
                    cliffwalker->SetStandState(UNIT_STAND_STATE_STAND);
                    if (garrosh)
                        cliffwalker->SetFacingToObject(garrosh);
                    cliffwalker->AI()->Talk(TEXT_CLIFFWALKER_WAIT, GetHero());
                }
                return 8000ms;
            case 35:
                if (cliffwalker)
                    cliffwalker->AI()->Talk(TEXT_CLIFFWALKER_MERCY);
                return 4000ms;
            case 36:
                if (garrosh && cliffwalker)
                    garrosh->SetFacingToObject(cliffwalker);
                GarroshTalk(15);                      // Mercy... Your wife and child were murdered...
                return 8000ms;
            case 37: GarroshTalk(16); return 6000ms;  // Mercy... Chieftain, on this day I learn from you.
            case 38:
                if (garrosh)
                    if (Player* hero = GetHero())
                        garrosh->SetFacingToObject(hero);
                GarroshTalk(17, GetHero());           // $n, Krom'gar's army is no more...
                return 10000ms;
            case 39: GarroshTalk(18); return 4000ms;  // The choice is yours to make.
            case 40: GarroshTalk(TEXT_GARROSH_LAST, GetHero()); return 5000ms;
            case 41:
                Credit();
                if (garrosh)
                {
                    garrosh->SetWalk(true);
                    garrosh->GetMotionMaster()->MovePoint(3, FinalePortalSpot, false);
                }
                return 8000ms;
            case 42:
                EndFinale();
                return 0ms;
            default:
                return 0ms;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (_actor)
            return;

        if (_restartPauseMs)
            _restartPauseMs = _restartPauseMs > diff ? _restartPauseMs - diff : 0;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_FINALE_STEP:
                {
                    if (!_running)
                        break;
                    Milliseconds const next = FinaleStep();
                    if (_running && next > 0ms)
                        _events.ScheduleEvent(EVENT_FINALE_STEP, next);
                    break;
                }
                case EVENT_FINALE_WATCHDOG:
                {
                    if (!_running)
                        break;
                    // Nobody left to watch for 30 s: end it (ours)
                    std::list<Player*> players;
                    me->GetPlayerListInGrid(players, 150.0f);
                    _noPlayerChecks = players.empty() ? _noPlayerChecks + 1 : 0;
                    if (_noPlayerChecks >= 6)
                    {
                        EndFinale();
                        break;
                    }
                    _events.ScheduleEvent(EVENT_FINALE_WATCHDOG, 5s);
                    break;
                }
                case EVENT_FINALE_PROXIMITY:
                {
                    _events.ScheduleEvent(EVENT_FINALE_PROXIMITY, 2s);
                    if (_running || _restartPauseMs || !me->IsAlive() || me->IsInCombat())
                        break;
                    std::list<Player*> players;
                    me->GetPlayerListInGrid(players, FinaleStartRange);
                    for (Player* player : players)
                        if (player->IsAlive() && player->GetQuestStatus(QUEST_TO_BE_HORDE) == QUEST_STATUS_INCOMPLETE)
                        {
                            StartFinale(player);
                            break;
                        }
                    break;
                }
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
    SummonList _summons;
    ObjectGuid _heroGUID;
    ObjectGuid _kromgarGUID;
    ObjectGuid _cliffwalkerGUID;
    ObjectGuid _balloonGUID;
    ObjectGuid _bombGUID;
    ObjectGuid _garroshGUID;
    uint32 _restartPauseMs = 0;
    uint8 _step = 0;
    uint8 _waitChecks = 0;
    uint8 _noPlayerChecks = 0;
    bool _actor = false;
    bool _director = false;
    bool _running = false;
};

// ---------------------------------------------------------------------------------------------------------------------------
// A player who logged out in a balloon was saved where it flew (WorldSession::LogoutPlayer saves before the seat is left) and
// would log in high in the air. With the ride's quest still in progress, within 40 yd (2D) of the ride's route and well above
// the ground, he is put at the ladder he started from, where he can board again (ours). The route test keeps a player who
// logged out on a flying mount elsewhere, or on the Cliffwalker lift, where he was (review M6).
// ---------------------------------------------------------------------------------------------------------------------------
struct RideBox
{
    BalloonRoute const* Route;
    Position Start;          // the summon spot (spell_target_position)
    float MinHeight;
};

static RideBox const BattlescarRideBoxes[] =
{
    { &BalloonFortressRoute, {  902.3f, -32.7f, 114.5f, 0.0f }, 25.0f },
    { &BalloonLakeRoute,     { 1608.6f, 889.5f, 148.2f, 0.0f }, 25.0f },
};

static float DistToSegment2d(float px, float py, Position const& a, Position const& b)
{
    float const dx = b.GetPositionX() - a.GetPositionX(), dy = b.GetPositionY() - a.GetPositionY();
    float const len2 = dx * dx + dy * dy;
    float t = len2 > 0.0f ? ((px - a.GetPositionX()) * dx + (py - a.GetPositionY()) * dy) / len2 : 0.0f;
    t = std::max(0.0f, std::min(1.0f, t));
    float const cx = a.GetPositionX() + t * dx - px, cy = a.GetPositionY() + t * dy - py;
    return std::sqrt(cx * cx + cy * cy);
}

// The Cliffwalker lift (a transport, not in the vmaps) runs between its two cars, 30 yd from the dock: a player saved on it
// is left alone
static Position const CliffwalkerLiftBottom = { 2048.5f, 1179.4f, 321.3f, 0.0f };
static Position const CliffwalkerLiftTop    = { 2036.6f, 1198.6f, 450.9f, 0.0f };

static bool IsNearLanding(RideBox const& box, float x, float y)
{
    return box.Route->ExitSpot.GetExactDist2d(x, y) < 60.0f;
}

static bool IsNearRoute(RideBox const& box, float x, float y)
{
    Position const* prev = &box.Start;
    for (size_t i = 0; i < box.Route->Count; ++i)
    {
        if (DistToSegment2d(x, y, *prev, box.Route->Points[i]) <= 40.0f)
            return true;
        prev = &box.Route->Points[i];
    }
    return false;
}

class player_stonetalon_battlescar_login : public PlayerScript
{
public:
    player_stonetalon_battlescar_login() : PlayerScript("player_stonetalon_battlescar_login") { }

    void OnLogin(Player* player) override
    {
        if (player->GetMapId() != 1 || !player->IsAlive())
            return;

        float const x = player->GetPositionX(), y = player->GetPositionY();
        for (RideBox const& box : BattlescarRideBoxes)
        {
            if (player->GetQuestStatus(box.Route->QuestId) != QUEST_STATUS_INCOMPLETE)
                continue;
            // Late in the ride (within 60 yd of the landing, up to ~60 yd over the gorge for 26077): to the landing spot
            // (re-walk R1-3); early: back to the ladder
            bool const nearLanding = IsNearLanding(box, x, y);
            if (nearLanding && DistToSegment2d(x, y, CliffwalkerLiftBottom, CliffwalkerLiftTop) < 10.0f)
                continue;
            if (!nearLanding && !IsNearRoute(box, x, y))
                continue;

            Position const safe = nearLanding ? box.Route->ExitSpot : box.Route->SafeSpot;
            float const minHeight = box.MinHeight;
            // Set down at the landing late in the ride: the ride is done, so it is credited (re-walk R2-1; ours)
            uint32 const questId = box.Route->QuestId;
            uint32 const creditEntry = !nearLanding ? 0
                : (questId == QUEST_FINAL_DELIVERY ? uint32(NPC_PERSONAL_BALLOON_LAKE) : uint32(NPC_PERSONAL_BALLOON_FORTRESS));
            player->m_Events.AddLambdaEventAtOffset([player, safe, minHeight, questId, creditEntry]()
            {
                if (!player->IsInWorld() || !player->IsAlive() || player->IsBeingTeleported() || player->GetVehicle() || player->GetMapId() != 1)
                    return;
                float const ground = player->GetMapHeight(player->GetPositionX(), player->GetPositionY(), player->GetPositionZ(), true, 1000.0f);
                if (ground <= INVALID_HEIGHT || player->GetPositionZ() - ground < minHeight)
                    return;
                player->NearTeleportTo(safe.GetPositionX(), safe.GetPositionY(), safe.GetPositionZ(), safe.GetOrientation());
                if (creditEntry && player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE)
                    player->KilledMonsterCredit(creditEntry);
            }, 1000);
            return;
        }
    }
};

void AddSC_stonetalon_battlescar()
{
    new creature_script<npc_stonetalon_personal_balloon>("npc_stonetalon_personal_balloon");
    new creature_script<npc_stonetalon_kromgar_demolisher>("npc_stonetalon_kromgar_demolisher");
    new creature_script<npc_stonetalon_cliffwalker>("npc_stonetalon_cliffwalker");
    new creature_script<npc_stonetalon_kromgar_finale>("npc_stonetalon_kromgar_finale");
    new spell_script<spell_stonetalon_natural_gas_bomb>("spell_stonetalon_natural_gas_bomb");
    new player_stonetalon_battlescar_login();
}

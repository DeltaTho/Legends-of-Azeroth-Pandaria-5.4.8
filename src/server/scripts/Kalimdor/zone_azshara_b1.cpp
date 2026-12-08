/*
 * Azshara, section B1 (Sea Shrine, Ergll, Xylem's introduction).
 *
 *   14295 Sisters of the Sea   Lady Silisthra 35880 and Lady Vesthra 35881 lose their elite strength with their stone.
 *   14323 Absorbent            a Vile Splash 36131 the sponge absorbed leaves no corpse.
 *   14324 Full of Hot Water    the Scalding Water Lord 36130 is not taken away in mid-fight or as an unlooted corpse.
 *   14345 Wash Out             Gurgll the Tracking Turtle 36531 carries the player from Ergll to Sorata Firespinner.
 *
 * Research: internal notes B01-sisters-of-the-sea.md, B02-ergll-and-xylem.md, coders\B1.md (this coder's
 * report: the state walks and what is ours). What is sourced and what is ours stands above each script.
 */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "MotionMaster.h"
#include "Map.h"
#include "SmartAI.h"
#include "SmartScriptMgr.h"
#include "CreatureTextMgr.h"
#include "Log.h"
#include <vector>

enum SeaSisters
{
    NPC_LADY_SILISTHRA          = 35880,    // elite, spawned
    NPC_LADY_VESTHRA            = 35881,
    NPC_LADY_SILISTHRA_WEAK     = 35884,    // her normal twin, never spawned
    NPC_LADY_VESTHRA_WEAK       = 35883,
    NPC_SILISTHRA_POWER_STONE   = 35892,
    NPC_VESTHRA_POWER_STONE     = 35968,

    SPELL_FORCE_SHIELD_BLUE     = 46933,    // Cosmetic - Arcane Force Shield, Silisthra
    SPELL_FORCE_SHIELD_GREEN    = 68268,    // Vesthra

    DATA_POWER_STONE            = 0,        // "data set 0 1": to her from the clicked stone, to the stone to channel again
    SISTER_STONE_RANGE          = 30,
    SISTER_WHOLE_AGAIN_MS       = 2 * MINUTE * IN_MILLISECONDS,
};

// 35880 - Lady Silisthra, 35881 - Lady Vesthra (14295 Sisters of the Sea)
// What the player sees: a sister is an elite under a force shield while her power stone channels into her. He clicks the
// stone: the shield drops, she emotes (her smart_scripts ids 2-3, unchanged) and her frame loses the elite dragon: she is
// her normal twin now, with the same share of health and mana she had before the click and the same look. A sister he
// was already fighting keeps fighting. Left alone she is whole again (elite, stone channelling, shield up) once she is
// home after an evade or after two minutes out of combat; a stone clicked while she runs home takes effect when she
// arrives.
// Sourced: the stones "de-elite" them (Wowhead 2010-11-29, 2010-12-21; quest text); the sniffed normal twins 35884 /
// 35883 of both TDBs (Classification 0, HealthModifier 2, never spawned).
// Ours: that the change is an entry change at the click, that her health and mana percentages and her display are kept
// across it, and when she is whole again.
// Why a script: only an entry change de-elites a unit frame, and Creature::UpdateEntry refills health and mana and sets
// the player-damage requirement to half the new full pool (SelectLevel), rewrites the unit and dynamic flags (dropping
// UNIT_FLAG_IN_COMBAT, which the in-combat SmartAI events test, the tapped mark and the flags of a running stun or
// fear) and takes the new template's display. SMART_ACTION_UPDATE_TEMPLATE can undo none of that. Her smart_scripts
// rows keep running: this AI is a SmartAI and survives the entry change (UpdateEntry does not re-create the AI).
// Creature::Respawn puts the original entry back by itself, then her "On Respawn" row re-empowers her.
// The twins carry this script too: an AI re-created while she is weakened (a charm ending) is this one again. It finds
// no smart_scripts rows under the twin's entry, so her rows are loaded once she has her own entry back.
struct npc_azshara_sea_sister : public SmartAI
{
    npc_azshara_sea_sister(Creature* creature) : SmartAI(creature), _rowsMissing(creature->GetEntry() != creature->GetOriginalEntry()) { }

    bool IsSilisthra() const { return me->GetOriginalEntry() == NPC_LADY_SILISTHRA; }
    bool IsWeakened() const { return me->GetEntry() != me->GetOriginalEntry(); }

    void SetData(uint32 id, uint32 value) override
    {
        // Shield off and emote first: SMART_ACTION_TALK looks the text up by her current entry
        SmartAI::SetData(id, value);

        if (id != DATA_POWER_STONE || value != 1 || !me->IsAlive() || IsWeakened())
            return;

        // Running home: SmartAI::JustReachedHome would undo it on arrival. Remembered instead.
        if (me->IsInEvadeMode())
        {
            _weakenAtHome = true;
            return;
        }

        Weaken();
    }

    void JustReachedHome() override
    {
        SmartAI::JustReachedHome();

        if (_weakenAtHome)
        {
            _weakenAtHome = false;
            Weaken();
            return;
        }

        // The evade ended the stone's channel (SmartAI::RemoveAuras) whether or not she was weakened
        MakeWhole();
    }

    void JustDied(Unit* killer) override
    {
        SmartAI::JustDied(killer);
        _weakenAtHome = false;
        _aloneTimer = 0;
    }

    // Creature::Respawn has put her own entry back before it calls this
    void Reset() override
    {
        LoadMissingRows();
        SmartAI::Reset();
    }

    void UpdateAI(uint32 diff) override
    {
        SmartAI::UpdateAI(diff);

        if (!IsWeakened() || me->IsInCombat() || me->IsInEvadeMode())
        {
            _aloneTimer = 0;
            return;
        }

        _aloneTimer += diff;
        if (_aloneTimer >= SISTER_WHOLE_AGAIN_MS)
            MakeWhole();
    }

private:
    void Weaken()
    {
        _aloneTimer = 0;
        ChangeEntry(IsSilisthra() ? NPC_LADY_SILISTHRA_WEAK : NPC_LADY_VESTHRA_WEAK);
    }

    // Elite again, her stone channels into her again (so it can be clicked again) and her shield is up
    void MakeWhole()
    {
        _aloneTimer = 0;
        ChangeEntry(me->GetOriginalEntry());

        if (Creature* stone = me->FindNearestCreature(IsSilisthra() ? NPC_SILISTHRA_POWER_STONE : NPC_VESTHRA_POWER_STONE, float(SISTER_STONE_RANGE)))
            if (CreatureAI* stoneAI = stone->AI())
                stoneAI->SetData(DATA_POWER_STONE, 1);

        me->CastSpell(me, IsSilisthra() ? SPELL_FORCE_SHIELD_BLUE : SPELL_FORCE_SHIELD_GREEN, false);
    }

    void ChangeEntry(uint32 entry)
    {
        if (me->GetEntry() == entry || !me->IsAlive())
            return;

        float const healthPct = me->GetHealthPct();
        Powers const power = me->GetPowerType();
        float const powerPct = me->GetPowerPct(power);
        uint32 const display = me->GetDisplayId();
        uint32 const maxHealth = me->GetMaxHealth();
        uint32 const damageReq = me->m_PlayerDamageReq;
        uint32 const unitFlags = me->GetUInt32Value(UNIT_FIELD_FLAGS);
        uint32 const unitFlags2 = me->GetUInt32Value(UNIT_FIELD_FLAGS_2);
        uint32 const dynamicFlags = me->GetUInt32Value(OBJECT_FIELD_DYNAMIC_FLAGS);

        if (!me->UpdateEntry(entry))
        {
            TC_LOG_ERROR("scripts", "npc_azshara_sea_sister: creature_template %u is missing, spawn %u keeps entry %u", entry, me->GetSpawnId(), me->GetEntry());
            return;
        }

        // The twins are the same siren model in another skin (displays 4979 / 11263 against 11261)
        me->SetDisplayId(display);

        // A wounded sister stays as wounded as she was: the click must not heal her
        me->SetHealth(std::max<uint32>(1, uint32(float(me->GetMaxHealth()) * healthPct / 100.0f)));
        if (me->GetPowerType() == power)
            me->SetPower(power, int32(float(me->GetMaxPower(power)) * powerPct / 100.0f));

        // The reward for her death needs players to have done half her health (Creature::IsDamageEnoughForLootingAndReward,
        // lowered by Unit::DealDamage). SelectLevel has just put that back to half the new full pool, forgetting what was
        // done: a sister clicked below half health could no longer earn it and died without credit, loot or experience.
        // The share still owed is carried over instead: owed / old pool * new pool (nothing owed stays nothing owed).
        me->m_PlayerDamageReq = maxHealth ? uint32(uint64(damageReq) * me->GetMaxHealth() / maxHealth) : 0;

        // Both entries have the same template flags (unit_flags 32768, unit_flags2 2048, dynamicflags 0), so her flags
        // as they stood are right for the new entry and keep what UpdateEntry wiped: in combat, the tap (the grey name
        // for other players; the loot recipient itself was never dropped), a running stun, fear or flee
        me->SetUInt32Value(UNIT_FIELD_FLAGS, unitFlags);
        me->SetUInt32Value(UNIT_FIELD_FLAGS_2, unitFlags2);
        me->SetUInt32Value(OBJECT_FIELD_DYNAMIC_FLAGS, dynamicFlags);

        LoadMissingRows();
    }

    // This AI was created while she was the twin: no smart_scripts rows were found then
    void LoadMissingRows()
    {
        if (!_rowsMissing || IsWeakened())
            return;

        _rowsMissing = false;
        GetScript()->OnInitialize(me);
    }

    uint32 _aloneTimer = 0;
    bool _weakenAtHome = false;
    bool _rowsMissing;
};

enum VileSplash
{
    SPLASH_CORPSE_MS            = 2500,     // the 2 s of 68419's beam aura on the player, and a moment
};

// 36131 - Vile Splash (14323 Absorbent)
// What the player sees: a splash caught by the sponge's pulse dissolves toward him (its smart_scripts rows: droplet credit,
// then 68419, whose first effect is a 2 s aura on the player and whose second kills the splash in the same cast) and its
// remains are gone 2.5 s later. A splash he damaged first stays as a corpse like any kill, to be looted.
// Sourced: "dissolve toward you" (wiki Absorbent); a splash hit before it is absorbed gives XP and loot (Wowhead
// 2011-01-08). Ours: the 2.5 s.
struct npc_azshara_vile_splash : public SmartAI
{
    npc_azshara_vile_splash(Creature* creature) : SmartAI(creature) { }

    void JustDied(Unit* killer) override
    {
        SmartAI::JustDied(killer);

        if (killer == me && !me->HasLootRecipient())
            me->DespawnOrUnsummon(SPLASH_CORPSE_MS);
    }
};

// 36130 - Scalding Water Lord (14324 Full of Hot Water)
// What the player sees: the Lord he summoned at the stone stays for as long as the fight lasts and his body lies for the
// usual time, to be looted of the Globe of Boiling Water. A Lord nobody fights is gone 90 s after the summon, or 90 s
// after his last fight ended.
// 68422 summons him for 90 s through SummonProperties 66, which Spell::EffectSummonType makes a TEMPSUMMON_TIMED_DESPAWN:
// removed at 90 s whatever he is doing, alive or as a corpse with the quest item in it. The summon keeps its 90 s but
// counts them only while he is alive and out of combat (TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, TempSummon::Update). His
// smart_scripts rows (step out of the rock, yell, attack the summoner, the two casts) run as before. Ours: no source
// says what became of a Lord at 90 s.
struct npc_azshara_scalding_water_lord : public SmartAI
{
    npc_azshara_scalding_water_lord(Creature* creature) : SmartAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (TempSummon* summon = me->ToTempSummon())
            summon->SetTempSummonType(TEMPSUMMON_TIMED_OR_DEAD_DESPAWN);

        SmartAI::IsSummonedBy(summoner);
    }
};

enum GurgllRide
{
    NPC_SORATA_FIRESPINNER      = 36210,
    QUEST_WASH_OUT              = 14345,

    SAY_GURGLL_ARRIVAL          = 0,        // 36502, emote

    POINT_GURGLL_STEP           = 1,

    EVENT_GURGLL_BOARD_CHECK    = 1,
    EVENT_GURGLL_START,
    EVENT_GURGLL_STUCK,
    EVENT_GURGLL_SET_DOWN,
    EVENT_GURGLL_QUEST_CHECK,
};

// 36531 - Gurgll the Tracking Turtle (14345 Wash Out)
// Sourced: Ergll puts the player on the turtle at once (Wowhead 2010-11-25); the ride lasts around four minutes
// (2011-01-07); a button lets the rider leave (wiki, 2012-02-02); on arrival Gurgll "makes a heavy snort as he sniffs and
// nibbles at Sorata's clothes" (broadcast 36502) and despawns (wiki); "This will take a while despite Gurgll's fast speed
// due to the roundabout way you must travel" (wiki Wash_Out): a fast turtle on a roundabout way. DBC: Ergll's 69943 makes
// the player cast 68911, which summons 36531 for 600 s through SummonProperties 1201 (vehicle category: the summoner is
// seated at once, Spell::EffectSummonType); vehicle 526 has one seat, 6066, that can be left and gives no control.
// Ours: the exact road and the speed value. No sniff, TDB or TCPP row has Gurgll's path, so it is laid from the height,
// liquid and collision maps: into the sea off Ergll's beach, round the Arkkoran point to its east shore, ashore, up the
// slope behind the ruins and west over the plateau, ending 4 yd short of Sorata. It is kept in `waypoints` (path id
// 36531) and the speed in creature_template.speed_run (12 yd/s), so both can be changed without a build; 2,600 yd take
// about 3 min 40 s. Also ours: the 2 s before he sets off, the 3 s he spends at Sorata, that nothing on the road picks a
// fight with the turtle or his rider, and that a rider who abandons the quest is set down.
//
// What the player sees: he is on the turtle's back the moment he accepts Wash Out; two seconds later Gurgll walks off the
// beach into the sea, swims round the point, comes ashore and climbs the slope and the plateau without stopping, to Sorata Firespinner in the Ruins of Nordressa. There he
// turns to her, snorts and nibbles at her clothes (emote), sets the rider down and is gone. Leaving the seat earlier (the
// vehicle's leave button, death, logout, a teleport) makes the turtle vanish where he is; the quest never needed him. A
// rider who abandons Wash Out on the way is set down at once (ours: the turtle tracks Sorata for the quest's holder).
struct npc_azshara_gurgll : public ScriptedAI
{
    npc_azshara_gurgll(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        // Level 1 and of the rider's faction: without this the first crab on the beach kills the ride
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetWalk(false);

        _events.Reset();
        _events.ScheduleEvent(EVENT_GURGLL_BOARD_CHECK, 5s);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        Player* player = passenger->ToPlayer();
        if (!player)
            return;

        if (apply)
        {
            if (_ended || !_riderGUID.IsEmpty())
                return;

            _riderGUID = player->GetGUID();

            // Nothing on the road picks a fight with the rider (ours; a creature cannot attack a unit that is immune to
            // NPCs, Unit::IsValidAttackTarget). Given back the moment he leaves the seat, whatever the reason.
            if (!player->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC))
            {
                player->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
                _shielded = true;
            }

            _events.ScheduleEvent(EVENT_GURGLL_START, 2s);
            _events.ScheduleEvent(EVENT_GURGLL_QUEST_CHECK, 1s);
            return;
        }

        if (player->GetGUID() != _riderGUID)
            return;

        if (_shielded)
            player->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
        _shielded = false;

        // The rider left (or was set down): the turtle goes. Delayed, this hook runs inside the seat change.
        End();
    }

    void Start()
    {
        WPPath const* path = sSmartWaypointMgr->GetPath(me->GetEntry());
        if (!path || path->empty())
        {
            TC_LOG_ERROR("scripts", "npc_azshara_gurgll: no `waypoints` path %u, the ride ends where it began", me->GetEntry());
            SetDown();
            return;
        }

        _road.clear();
        for (uint32 id = 1; id <= path->size(); ++id)
        {
            auto itr = path->find(id);
            if (itr == path->end())
                break;
            _road.emplace_back(itr->second->x, itr->second->y, itr->second->z);
        }

        // The road is driven point by point, each leg with the server's own path finding, as waypoint movement does: one
        // spline over a 2,600 yd road cannot be sent to the client (MovementPacketBuilder WriteLinearPath packs the points
        // as offsets from the path's middle, about +-256 yd).
        _next = 0;
        MoveNext(true);
    }

    void MoveNext(bool findPath)
    {
        _events.CancelEvent(EVENT_GURGLL_STUCK);

        if (_next >= _road.size())
        {
            Arrive();
            return;
        }

        Position const& point = _road[_next];

        // He swims as fast as he runs (a creature's swim rate is 1.0 whatever its template says), set before every leg
        // because Unit::UpdateSpeed puts the rate back
        if (float swimBase = me->GetSpeed(MOVE_SWIM) / me->GetSpeedRate(MOVE_SWIM))
            me->SetSpeed(MOVE_SWIM, me->GetSpeed(MOVE_RUN) / swimBase);

        // A leg between two points in the water is swum in a straight line at the waypoint's depth: path finding would
        // send him along the sea bed in the shallows (the navmesh lies on the terrain) and shortcut only in deep water
        bool swimLeg = _next > 0 && IsWaterPoint(_road[_next - 1]) && IsWaterPoint(point);
        me->GetMotionMaster()->MovePoint(POINT_GURGLL_STEP, point, findPath && !swimLeg);

        // A leg that never reports its end is retried once in a straight line, then the ride ends where it stands
        float speed = std::max(me->GetSpeed(MOVE_RUN), 1.0f);
        _events.ScheduleEvent(EVENT_GURGLL_STUCK, Milliseconds(uint32(me->GetExactDist(&point) / speed * IN_MILLISECONDS) + 10 * IN_MILLISECONDS));
    }

    // The road's swimming points lie 1 yd under the surface; the two on the waterline stand on the sea bed there. The
    // liquid test calls a position below the ground dry (GridMap::GetLiquidStatus: z < ground), and the turtle's own
    // height at such a point may end a hair under it, so the point is tested half a yard higher and the turtle not at all
    bool IsWaterPoint(Position const& point) const
    {
        return me->GetMap()->IsInWater(me->GetPhaseMask(), point.GetPositionX(), point.GetPositionY(), point.GetPositionZ() + 0.5f);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE || id != POINT_GURGLL_STEP || _ended || _arrived || _road.empty())
            return;

        ++_next;
        _retried = false;
        MoveNext(true);
    }

    void Arrive()
    {
        _arrived = true;
        if (Creature* sorata = me->FindNearestCreature(NPC_SORATA_FIRESPINNER, 30.0f))
            me->SetFacingToObject(sorata);
        Talk(SAY_GURGLL_ARRIVAL);
        _events.ScheduleEvent(EVENT_GURGLL_SET_DOWN, 3s);
    }

    Player* GetRider() const
    {
        if (Player* player = ObjectAccessor::GetPlayer(*me, _riderGUID))
            if (player->GetVehicleBase() == me)
                return player;
        return nullptr;
    }

    // Sets the rider down beside the turtle; PassengerBoarded(false) then gives his flag back and ends the ride
    void SetDown()
    {
        if (Player* player = GetRider())
            player->ExitVehicle();
        End();
    }

    void End()
    {
        if (_ended)
            return;
        _ended = true;
        _events.Reset();
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        me->DespawnOrUnsummon(500);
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
                case EVENT_GURGLL_BOARD_CHECK:
                    // The summoner was never seated (his ride spell failed): no turtle is left standing on the beach
                    if (_riderGUID.IsEmpty())
                        End();
                    break;
                case EVENT_GURGLL_START:
                    if (GetRider())
                        Start();
                    else
                        End();
                    break;
                case EVENT_GURGLL_STUCK:
                    if (_arrived)
                        break;
                    if (!_retried)
                    {
                        _retried = true;
                        TC_LOG_ERROR("scripts", "npc_azshara_gurgll: no arrival at point %u of the road, retrying in a straight line", uint32(_next + 1));
                        MoveNext(false);
                    }
                    else
                    {
                        TC_LOG_ERROR("scripts", "npc_azshara_gurgll: stuck before point %u of the road, the ride ends here", uint32(_next + 1));
                        SetDown();
                    }
                    break;
                case EVENT_GURGLL_SET_DOWN:
                    SetDown();
                    break;
                case EVENT_GURGLL_QUEST_CHECK:
                    // Abandoned on the way: the status is COMPLETE from accept (no objectives), NONE once it is dropped
                    if (Player* player = GetRider())
                        if (player->GetQuestStatus(QUEST_WASH_OUT) == QUEST_STATUS_NONE)
                        {
                            SetDown();
                            break;
                        }
                    _events.ScheduleEvent(EVENT_GURGLL_QUEST_CHECK, 1s);
                    break;
                default:
                    break;
            }
            if (_ended)
                return;
        }
    }

private:
    EventMap _events;
    ObjectGuid _riderGUID;
    std::vector<Position> _road;
    size_t _next = 0;
    bool _shielded = false;
    bool _retried = false;
    bool _arrived = false;
    bool _ended = false;
};

void AddSC_azshara_b1()
{
    new creature_script<npc_azshara_sea_sister>("npc_azshara_sea_sister");
    new creature_script<npc_azshara_vile_splash>("npc_azshara_vile_splash");
    new creature_script<npc_azshara_scalding_water_lord>("npc_azshara_scalding_water_lord");
    new creature_script<npc_azshara_gurgll>("npc_azshara_gurgll");
}

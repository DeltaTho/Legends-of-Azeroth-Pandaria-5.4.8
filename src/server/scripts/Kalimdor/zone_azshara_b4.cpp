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

// Azshara, the goblin priests that drop from the sky: Dozercism (14423) and Halo Drops (24436).

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "SmartAI.h"
#include "MoveSplineInit.h"
#include "MoveSpline.h"
#include "Player.h"
#include "Vehicle.h"

enum AirbornePriests
{
    NPC_CLUBNIKS_DOZER              = 35526,
    NPC_WOUNDED_SOLDIER             = 36922,

    NPC_AIRBORNE_GOBLIN_PRIEST      = 36552,

    SPELL_SLOW_FALL                 = 12438,    // spell1 of both priests
    SPELL_COSMETIC_PARACHUTE        = 56093,    // template addon aura of the Airborne Goblin Priest 36552
    SPELL_RESURRECTION              = 69640,    // 3 s cast, nearby Wounded Soldier (conditions)
    SPELL_PERMANENT_FEIGN_DEATH     = 114371,   // the soldier is still down

    // Clubnik's Dozer SmartAI (sql 2026_12_15_60)
    SPELL_MECHANICAL_DIFFICULTIES   = 67685,    // the idle dozer's stun (template addon)
    DOZER_PHASE_IDLE                = 1,
    DOZER_PHASE_ENRAGED             = 2,
    DOZER_PHASE_PRIEST_INBOUND      = 3,
    DOZER_TARGET_LIST_FLARE_USER    = 1,
    DOZER_DATA_PRIEST_ABOARD        = 1,

    // Wounded Soldier SmartAI -> the priest that raised it
    PRIEST_DATA_SOLDIER_RAISED      = 1,
};

// Slow Fall's terminal velocity (Movement::terminalSafefallVelocity), yd/s
static float const PriestDescentSpeed = 7.0f;
// Halo Drops: how far above the flare's spot the priest appears. Ours, no source gives it.
static float const HaloDropHeight = 20.0f;
// Dozercism: where the sniffed parachute path of the retired static priests touched the ground (the summon point is
// the same x, y at z 164.439, in sql 2026_12_15_60)
static Position const DozercismLanding = { 2900.53f, -5027.48f, 127.281f, 5.67f };
// Halo Drops: Sergeant Hort's camp on the Shattered Strand, where a raised soldier runs to
static Position const HaloDropsCamp = { 3398.0f, -5655.1f, 7.3f, 0.0f };
// ... and how far he gets before his despawn hides him. Ours.
static float const HaloSoldierRun = 20.0f;

// The descent both priests share. A creature summoned in the air is bound to gravity: MotionMaster::MoveFall drops it
// at full gravity whatever aura it carries (MoveSpline::computeFallElevation never takes the safe-fall branch), and a
// waypoint or point move from up there is a ground spline (PathGenerator finds no path for a creature that cannot
// fly). So the priest is taken off gravity and flown straight down at Slow Fall's speed, as the Lost Isles
// paratroopers are, and is an ordinary ground creature again when it touches down.
struct npc_azshara_airborne_priest_base : public ScriptedAI
{
    npc_azshara_airborne_priest_base(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        // never fights, and nothing may pull it out of the scene
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/ = EVADE_REASON_OTHER) override { }

    void IsSummonedBy(Unit* summoner) override
    {
        summonerGUID = summoner->GetGUID();
        if (!OnSummoned(summoner))
        {
            me->DespawnOrUnsummon();
            return;
        }

        landing = GetLandingPosition();
        if (me->GetPositionZ() - landing.GetPositionZ() < 1.0f)
        {
            Land();
            return;
        }

        me->CastSpell(me, SPELL_SLOW_FALL, true);
        // both come down under a parachute; the Dozercism priest has it from his template addon already
        if (!me->HasAura(SPELL_COSMETIC_PARACHUTE))
            me->CastSpell(me, SPELL_COSMETIC_PARACHUTE, true);
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->GetMotionMaster()->MoveIdle();

        Movement::MoveSplineInit init(me);
        init.MoveTo(landing.GetPositionX(), landing.GetPositionY(), landing.GetPositionZ(), false);
        init.SetFly();
        init.SetVelocity(PriestDescentSpeed);
        init.Launch();
        descending = true;
    }

    void JustDied(Unit* /*killer*/) override
    {
        descending = false;
        events.Reset();
        me->DespawnOrUnsummon(10000);
    }

    void UpdateAI(uint32 diff) override
    {
        if (descending)
        {
            if (me->movespline->Finalized())
                Land();
            return;
        }

        events.Update(diff);
        while (uint32 eventId = events.ExecuteEvent())
            HandleEvent(eventId);
    }

protected:
    // false: the summon makes no sense (wrong summoner), leave at once
    virtual bool OnSummoned(Unit* summoner) = 0;
    virtual Position GetLandingPosition() const = 0;
    virtual void OnLanded() = 0;
    virtual void HandleEvent(uint32 eventId) = 0;

    Player* GetPlayer(ObjectGuid guid) const
    {
        Player* player = ObjectAccessor::GetPlayer(*me, guid);
        return player && player->IsInWorld() ? player : nullptr;
    }

    EventMap events;
    ObjectGuid summonerGUID;

private:
    void Land()
    {
        descending = false;
        me->RemoveAurasDueToSpell(SPELL_SLOW_FALL);
        me->RemoveAurasDueToSpell(SPELL_COSMETIC_PARACHUTE);
        me->SetCanFly(false);
        me->SetDisableGravity(false);
        me->SetAnimTier(AnimTier::Ground);
        // the flight was refused or cut short: he is not left hanging in the air
        if (me->GetExactDist(&landing) > 2.0f)
            me->NearTeleportTo(landing.GetPositionX(), landing.GetPositionY(), landing.GetPositionZ(), me->GetOrientation());
        me->SetHomePosition(landing);
        OnLanded();
    }

    Position landing;
    bool descending = false;
};

static SmartAI* GetDozerAI(Creature* dozer)
{
    return dozer->IsAIEnabled ? dynamic_cast<SmartAI*>(dozer->AI()) : nullptr;
}

// Airdrop a Priest 68007 (Blessed Flaregun 49350, quest 14423). The flare is refused, not spent, when no dozer can take
// a priest: none in range ("Out of range"), or the one there is busy ("You can't do that right now") - enraged, walking
// home, dead, a priest already on his way, or the priest of the last attempt still standing or lying about. The last
// case is what keeps the dozer's "summon despawned" row honest: that event cannot tell one priest from another, so no
// new priest is called while an old one is left to despawn.
class spell_azshara_airdrop_a_priest : public SpellScript
{
    PrepareSpellScript(spell_azshara_airdrop_a_priest);

    SpellCastResult CheckDozer()
    {
        std::list<Creature*> dozers;
        GetCaster()->GetCreatureListWithEntryInGrid(dozers, NPC_CLUBNIKS_DOZER, GetSpellInfo()->GetMaxRange(false));
        if (dozers.empty())
            return SPELL_FAILED_OUT_OF_RANGE;

        for (Creature* dozer : dozers)
        {
            if (!dozer->IsAlive() || !dozer->HasAura(SPELL_MECHANICAL_DIFFICULTIES))
                continue;

            SmartAI* dozerAI = GetDozerAI(dozer);
            if (!dozerAI || dozerAI->GetPhase() != DOZER_PHASE_IDLE)
                continue;

            // any priest near it belongs to an earlier flare (the dozer is idle)
            if (dozer->FindNearestCreature(NPC_AIRBORNE_GOBLIN_PRIEST, 100.0f, true) || dozer->FindNearestCreature(NPC_AIRBORNE_GOBLIN_PRIEST, 100.0f, false))
                continue;

            return SPELL_CAST_OK;
        }

        return SPELL_FAILED_CANT_DO_THAT_RIGHT_NOW;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_azshara_airdrop_a_priest::CheckDozer);
    }
};

// Airborne Goblin Priest 36552 (quest 14423 Dozercism). Clubnik's Dozer summons him when the Blessed Flaregun's flare
// reaches it while it is idle (its SmartAI, sql 2026_12_15_60) and keeps the flare's user in its target list 1.
// Sourced: he parachutes in beside the dozer, greets the player by name, walks up to it, says two more lines and jumps
// on the dozer, which only then becomes enraged and attackable; he bangs on it with a pickaxe and shouts the exorcism
// while it jumps about (wiki; Wowhead 2013-08-02); if it is still alive after
// "I could use a little help here?" he dies and the dozer can still be killed for the credit; the texts of a win
// ("Terrific!...", "...sending him a bill...") and of a reset ("...Call me back if anything comes up.").
// Ours: the gaps between the lines, who is told what by whom (he tells the dozer he is aboard; he watches the dozer
// himself for its death and its reset), that nothing can attack him, that he sends an enraged dozer home when it
// has nobody to fight (the flare's user died or left before he boarded), the mining emote state as the pickaxe, and
// how the dozer jumps: every 4-7 s a hop of 4-7 yd in a random direction, made by the rider (the dozer's own AI is
// SmartAI, whose jump action drops the chase), so it stops hopping once he is off. Not built, no spell id found: the
// cone of fire the wiki mentions.
struct npc_azshara_airborne_goblin_priest : public npc_azshara_airborne_priest_base
{
    npc_azshara_airborne_goblin_priest(Creature* creature) : npc_azshara_airborne_priest_base(creature) { }

    enum
    {
        SAY_GREETING            = 0,    // 36503, to the flare's user ($n, $g)
        SAY_GHOST               = 1,    // 36504
        SAY_EXORCISM            = 2,    // 36505
        SAY_LIVE_ONE            = 3,    // 36506
        SAY_CAST_OUT            = 4,    // 36507
        SAY_POWER_TOOLS         = 5,    // 36508
        SAY_HOLY_FIRE           = 6,    // 36509
        SAY_HELP                = 7,    // 36514
        SAY_WON_1               = 8,    // 36511
        SAY_WON_2               = 9,    // 36512
        SAY_RESET               = 10,   // 36513

        EVENT_GREETING          = 1,
        EVENT_WALK,
        EVENT_GHOST,
        EVENT_EXORCISM,
        EVENT_BOARD,
        EVENT_LIVE_ONE,
        EVENT_CAST_OUT,
        EVENT_POWER_TOOLS,
        EVENT_HOLY_FIRE,
        EVENT_HELP,
        EVENT_DIE,
        EVENT_WATCH_DOZER,
        EVENT_WON_2,
        EVENT_LEAVE,

        POINT_DOZER             = 1,

        WATCH_INTERVAL          = 500,
        IDLE_CHECKS_BEFORE_HOME = 6,    // an enraged dozer with nobody to fight for 3 s goes home
    };

    void MovementInform(uint32 type, uint32 id) override
    {
        // beside the dozer: the next line follows at once
        if (type == POINT_MOTION_TYPE && id == POINT_DOZER && walking)
        {
            walking = false;
            events.RescheduleEvent(EVENT_GHOST, 500);
        }
    }

protected:
    bool OnSummoned(Unit* summoner) override
    {
        return summoner->GetTypeId() == TYPEID_UNIT && summoner->GetEntry() == NPC_CLUBNIKS_DOZER;
    }

    Position GetLandingPosition() const override
    {
        return DozercismLanding;
    }

    void OnLanded() override
    {
        events.ScheduleEvent(EVENT_GREETING, 500);
    }

    void HandleEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_GREETING:
            {
                // the line names the flare's user ($n): it is not said when he is gone
                if (Player* player = GetFlareUser())
                {
                    me->SetFacingToObject(player);
                    Talk(SAY_GREETING, player);
                }
                events.ScheduleEvent(EVENT_WALK, 3500);
                break;
            }
            case EVENT_WALK:
                WalkToDozer();
                break;
            case EVENT_GHOST:
                walking = false;
                if (Creature* dozer = GetDozer())
                    me->SetFacingToObject(dozer);
                Talk(SAY_GHOST);
                events.ScheduleEvent(EVENT_EXORCISM, 4000);
                break;
            case EVENT_EXORCISM:
                Talk(SAY_EXORCISM);
                events.ScheduleEvent(EVENT_BOARD, 3000);
                break;
            case EVENT_BOARD:
                Board();
                break;
            case EVENT_LIVE_ONE:
                Talk(SAY_LIVE_ONE);
                events.ScheduleEvent(EVENT_CAST_OUT, 5000);
                break;
            case EVENT_CAST_OUT:
                Talk(SAY_CAST_OUT);
                events.ScheduleEvent(EVENT_POWER_TOOLS, 5000);
                break;
            case EVENT_POWER_TOOLS:
                Talk(SAY_POWER_TOOLS);
                events.ScheduleEvent(EVENT_HOLY_FIRE, 5000);
                break;
            case EVENT_HOLY_FIRE:
                Talk(SAY_HOLY_FIRE);
                events.ScheduleEvent(EVENT_HELP, 6000);
                break;
            case EVENT_HELP:
                Talk(SAY_HELP);
                events.ScheduleEvent(EVENT_DIE, 4000);
                break;
            case EVENT_DIE:
                // the dozer outlived the exorcism: it goes on fighting and can still be killed for the credit
                Dismount();
                me->Kill(me);
                break;
            case EVENT_WATCH_DOZER:
                WatchDozer();
                break;
            case EVENT_WON_2:
                Talk(SAY_WON_2);
                events.ScheduleEvent(EVENT_LEAVE, 4000);
                break;
            case EVENT_LEAVE:
                me->DespawnOrUnsummon();
                break;
            default:
                break;
        }
    }

private:
    Creature* GetDozer() const
    {
        Creature* dozer = ObjectAccessor::GetCreature(*me, summonerGUID);
        return dozer && dozer->IsInWorld() ? dozer : nullptr;
    }

    // "He walks up to the bulldozer": to its side, on the line he stands on
    void WalkToDozer()
    {
        Creature* dozer = GetDozer();
        float const gap = dozer ? dozer->GetObjectSize() + 2.0f : 0.0f;
        if (!dozer || me->GetExactDist2d(dozer) <= gap + 1.0f)
        {
            events.ScheduleEvent(EVENT_GHOST, 500);
            return;
        }

        float const angle = dozer->GetAngle(me);
        float x = dozer->GetPositionX() + gap * std::cos(angle);
        float y = dozer->GetPositionY() + gap * std::sin(angle);
        float z = dozer->GetPositionZ();
        me->UpdateGroundPositionZ(x, y, z);
        me->SetWalk(true);
        me->GetMotionMaster()->MovePoint(POINT_DOZER, x, y, z);
        walking = true;
        // the line waits for his arrival (MovementInform); this is the net under a move that never reports
        events.ScheduleEvent(EVENT_GHOST, 6000);
    }

    void Dismount()
    {
        me->SetUInt32Value(UNIT_FIELD_NPC_EMOTESTATE, 0);
        me->ExitVehicle();
    }

    // the possessed dozer jumps about under its rider; the chase is taken up again when it lands
    void BuckDozer(Creature* dozer)
    {
        // one hop is long over before the next is due (4-7 s apart)
        if (dozer->HasUnitState(UNIT_STATE_ROOT | UNIT_STATE_STUNNED) || !dozer->GetVictim())
            return;

        Position spot = dozer->GetFirstCollisionPosition(frand(4.0f, 7.0f), frand(0.0f, 2.0f * float(M_PI)));
        dozer->GetMotionMaster()->MoveJump(spot, 12.0f, 8.0f);
    }

    // the player whose flare called the priest: the dozer's SmartAI stored him when the flare hit
    Player* GetFlareUser()
    {
        if (!flareUserGUID)
        {
            Creature* dozer = GetDozer();
            SmartAI* dozerAI = dozer ? GetDozerAI(dozer) : nullptr;
            if (dozerAI)
            {
                if (ObjectList* stored = dozerAI->GetScript()->GetTargetList(DOZER_TARGET_LIST_FLARE_USER))
                {
                    for (WorldObject* object : *stored)
                    {
                        if (object->GetTypeId() == TYPEID_PLAYER)
                        {
                            flareUserGUID = object->GetGUID();
                            break;
                        }
                    }
                    delete stored;
                }
            }
        }

        return flareUserGUID ? GetPlayer(flareUserGUID) : nullptr;
    }

    void Board()
    {
        Creature* dozer = GetDozer();
        SmartAI* dozerAI = dozer && dozer->IsAlive() ? GetDozerAI(dozer) : nullptr;
        // the dozer still waits for this priest (it reset or was re-used otherwise)
        if (!dozerAI || dozerAI->GetPhase() != DOZER_PHASE_PRIEST_INBOUND || !dozer->IsVehicle())
        {
            Leave(SAY_RESET);
            return;
        }

        me->EnterVehicle(dozer, 0);
        // "banging it with a pickaxe"
        me->SetUInt32Value(UNIT_FIELD_NPC_EMOTESTATE, EMOTE_STATE_WORK_MINING);
        jumpTimer = urand(2000, 4000);
        // its SmartAI drops the stun and the immunity, turns hostile, emotes and goes for the flare's user
        dozerAI->SetData(DOZER_DATA_PRIEST_ABOARD, DOZER_DATA_PRIEST_ABOARD);
        events.ScheduleEvent(EVENT_LIVE_ONE, 2000);
        events.ScheduleEvent(EVENT_WATCH_DOZER, WATCH_INTERVAL);
    }

    void WatchDozer()
    {
        Creature* dozer = GetDozer();
        if (!dozer || !dozer->IsAlive())
        {
            // killed while the priest lives
            events.Reset();
            Dismount();
            Talk(SAY_WON_1);
            events.ScheduleEvent(EVENT_WON_2, 4000);
            return;
        }

        SmartAI* dozerAI = GetDozerAI(dozer);
        if (!dozerAI || dozerAI->GetPhase() != DOZER_PHASE_ENRAGED || dozer->IsInEvadeMode())
        {
            // it reset: green and stunned again, the flare works again
            Leave(SAY_RESET);
            return;
        }

        if (dozer->IsInCombat())
        {
            idleChecks = 0;
            if (jumpTimer <= WATCH_INTERVAL)
            {
                BuckDozer(dozer);
                jumpTimer = urand(4000, 7000);
            }
            else
                jumpTimer -= WATCH_INTERVAL;
        }
        else if (++idleChecks >= IDLE_CHECKS_BEFORE_HOME)
        {
            // enraged with nobody to fight (the flare's user is dead or gone): its evade restores the idle state
            dozerAI->EnterEvadeMode();
            Leave(SAY_RESET);
            return;
        }

        events.ScheduleEvent(EVENT_WATCH_DOZER, WATCH_INTERVAL);
    }

    void Leave(uint8 text)
    {
        events.Reset();
        Dismount();
        Talk(text);
        events.ScheduleEvent(EVENT_LEAVE, 4000);
    }

    bool walking = false;
    uint32 jumpTimer = 0;

    ObjectGuid flareUserGUID;
    uint32 idleChecks = 0;
};

// Airborne Priest 36937 (quest 24436 Halo Drops). Summon Airborne Priest 69624 (Sanctified Flaregun) puts him in
// front of a Wounded Soldier that is still down, HaloDropHeight above the ground (spell_azshara_summon_airborne_priest).
// Sourced: he comes down from the air, says a landing line, raises the soldier with Resurrection 69640 and says an
// after-line; the credit is for the player who fired the flare. The sources are silent on groups: his group in reward
// distance shares it (the core's rule for event credit).
// Ours: the height, the 8 s he stays after landing, that the soldier runs toward Sergeant Hort's camp, and the parachute spell (the wiki has him parachute to the
// soldier; the sniffed data carries the aura 56093 on the Dozercism priest only).
struct npc_azshara_airborne_priest : public npc_azshara_airborne_priest_base
{
    npc_azshara_airborne_priest(Creature* creature) : npc_azshara_airborne_priest_base(creature) { }

    enum
    {
        SAY_LANDING             = 0,
        SAY_AFTER_REVIVE        = 1,

        EVENT_AFTER_REVIVE      = 1,
        EVENT_LEAVE,
    };

    void SetData(uint32 id, uint32 /*value*/) override
    {
        // the soldier this priest's Resurrection hit has stood up (its SmartAI)
        if (id != PRIEST_DATA_SOLDIER_RAISED || credited)
            return;

        credited = true;
        // the flare's owner and, as for any event credit, his group within reward distance
        if (Player* player = GetPlayer(summonerGUID))
            player->RewardPlayerAndGroupAtEvent(NPC_WOUNDED_SOLDIER, player);
        events.ScheduleEvent(EVENT_AFTER_REVIVE, 1000);
    }

protected:
    bool OnSummoned(Unit* /*summoner*/) override
    {
        return true;
    }

    Position GetLandingPosition() const override
    {
        // back to where the spell had put its destination: on the soldier's own floor, in front of him. The height is
        // not searched from up here, a roof or a branch between the two would win.
        Position landing = me->GetPosition();
        landing.m_positionZ -= HaloDropHeight;
        // only the last step is left to the map, searched from just above that spot
        float ground = me->GetMapHeight(landing.GetPositionX(), landing.GetPositionY(), landing.GetPositionZ() + 2.0f);
        if (ground > INVALID_HEIGHT && std::fabs(ground - landing.GetPositionZ()) <= 3.0f)
            landing.m_positionZ = ground;
        return landing;
    }

    void OnLanded() override
    {
        Creature* soldier = nullptr;
        std::list<Creature*> soldiers;
        me->GetCreatureListWithEntryInGrid(soldiers, NPC_WOUNDED_SOLDIER, 15.0f);
        for (Creature* candidate : soldiers)
            if (candidate->IsAlive() && candidate->HasAura(SPELL_PERMANENT_FEIGN_DEATH) && (!soldier || me->GetExactDist(candidate) < me->GetExactDist(soldier)))
                soldier = candidate;

        if (!soldier)
        {
            // somebody else's priest was quicker
            events.ScheduleEvent(EVENT_LEAVE, 3000);
            return;
        }

        me->SetFacingToObject(soldier);
        Talk(SAY_LANDING, GetPlayer(summonerGUID));
        me->CastSpell(soldier, SPELL_RESURRECTION, false);
        events.ScheduleEvent(EVENT_LEAVE, 8000);
    }

    void HandleEvent(uint32 eventId) override
    {
        switch (eventId)
        {
            case EVENT_AFTER_REVIVE:
                Talk(SAY_AFTER_REVIVE, GetPlayer(summonerGUID));
                SendSoldierOff();
                break;
            case EVENT_LEAVE:
                me->DespawnOrUnsummon();
                break;
            default:
                break;
        }
    }

private:
    // "The Wounded Soldier then runs off": the one just raised, toward the camp. The point is taken along the ground
    // (it stops at the first obstacle) and the move is pathfound, so slopes and the waterline are followed.
    void SendSoldierOff()
    {
        Creature* soldier = nullptr;
        std::list<Creature*> soldiers;
        me->GetCreatureListWithEntryInGrid(soldiers, NPC_WOUNDED_SOLDIER, 15.0f);
        for (Creature* candidate : soldiers)
            if (candidate->IsAlive() && !candidate->HasAura(SPELL_PERMANENT_FEIGN_DEATH) && (!soldier || me->GetExactDist(candidate) < me->GetExactDist(soldier)))
                soldier = candidate;

        if (!soldier)
            return;

        float const reach = std::min(HaloSoldierRun, soldier->GetExactDist2d(&HaloDropsCamp));
        Position spot = soldier->GetFirstCollisionPosition(reach, soldier->GetAngle(&HaloDropsCamp) - soldier->GetOrientation());
        soldier->SetWalk(false);
        soldier->GetMotionMaster()->MovePoint(0, spot);
    }

    bool credited = false;
};

// Summon Airborne Priest 69624 (Sanctified Flaregun 49679, quest 24436). Effect 0 summons the priest in front of a
// nearby Wounded Soldier (conditions, sql 2026_12_15_66). When no soldier is found the core leaves the destination at
// the caster, so the cast is refused here instead; the summon point is lifted so that the priest drops in.
class spell_azshara_summon_airborne_priest : public SpellScript
{
    PrepareSpellScript(spell_azshara_summon_airborne_priest);

    SpellCastResult CheckSoldier()
    {
        std::list<Creature*> soldiers;
        GetCaster()->GetCreatureListWithEntryInGrid(soldiers, NPC_WOUNDED_SOLDIER, GetSpellInfo()->GetMaxRange(false));
        for (Creature* soldier : soldiers)
            if (soldier->IsAlive() && soldier->HasAura(SPELL_PERMANENT_FEIGN_DEATH))
                return SPELL_CAST_OK;

        return SPELL_FAILED_BAD_TARGETS;
    }

    void LiftSummonPoint(SpellDestination& dest)
    {
        Position spot = dest._position;
        spot.m_positionZ += HaloDropHeight;
        dest.Relocate(spot);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_azshara_summon_airborne_priest::CheckSoldier);
        OnDestinationTargetSelect += SpellDestinationTargetSelectFn(spell_azshara_summon_airborne_priest::LiftSummonPoint, EFFECT_0, TARGET_DEST_DEST_FRONT);
    }
};

void AddSC_azshara_b4()
{
    new spell_script<spell_azshara_airdrop_a_priest>("spell_azshara_airdrop_a_priest");
    new creature_script<npc_azshara_airborne_goblin_priest>("npc_azshara_airborne_goblin_priest");
    new creature_script<npc_azshara_airborne_priest>("npc_azshara_airborne_priest");
    new spell_script<spell_azshara_summon_airborne_priest>("spell_azshara_summon_airborne_priest");
}

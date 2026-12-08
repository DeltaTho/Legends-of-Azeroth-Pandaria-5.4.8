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

/* Azshara: Valormok
 *
 * Lightning Strike Assassination (14464)   npc_azshara_slinky_sharpshiv: the run up the northern tower and back down
 *                                          npc_azshara_tower_seat: the last stage of the climb ends on the roof
 *                                          player_azshara_tower_login: a runner who logged out up there
 *
 * Fade to Black (24467)                     npc_azshara_twilight_lord_katrana: Katrana, her barrier and Malicion's flames
 *                                          npc_azshara_malicion: the watcher over the altar, the grab, Kalecgos
 *
 * The rest of the Valormok entry and the Bilgewater capstones is data and SmartAI (sql/updates/world/2026_12_16_80 ..
 * 2026_12_16_99). The rest of Azshara's scripts are in zone_azshara.cpp and the other zone_azshara_*.cpp files.
 */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "PassiveAI.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "WorldSession.h"
#include "TemporarySummon.h"
#include "DynamicObject.h"
#include "Vehicle.h"
#include "MoveSpline.h"
#include "MoveSplineInit.h"
#include "MotionMaster.h"
#include "Map.h"
#include "Log.h"
#include <algorithm>
#include <list>

namespace
{

enum LightningStrikeAssassination
{
    QUEST_LIGHTNING_STRIKE_ASSASSINATION    = 14464,
    ITEM_GRUNWALDS_HEAD                     = 49540,

    NPC_CAPTAIN_GRUNWALD                    = 36680,
    NPC_MARIEL_DAWNSONG                     = 36687,
    NPC_TOWER_SEAT_01                       = 36716,    // Tower Scaling Vehicle Seat 01-03: the player's three stages
    NPC_TOWER_SEAT_02                       = 36718,
    NPC_TOWER_SEAT_03                       = 36720,
    NPC_TOWER_NPC_SEAT_01                   = 36753,    // Tower Scaling Vehicle NPC Seat 01-03: Slinky's
    NPC_TOWER_NPC_SEAT_02                   = 36754,
    NPC_TOWER_NPC_SEAT_03                   = 36755,
    NPC_SHARPSHIVS_EXPLOSIVES               = 36758,
    NPC_SHARPSHIVS_PARACHUTE                = 36761,

    SPELL_RAPPEL_UP_BUILDING_1              = 69213,    // CONTROL_VEHICLE seat 0 on the nearby 36716 / 36718 / 36720
    SPELL_RAPPEL_UP_BUILDING_2              = 69214,    // (conditions, sql 2026_12_16_82); designed callers 69224-69226
    SPELL_RAPPEL_UP_BUILDING_3              = 69215,
    SPELL_ARM_EXPLOSIVES                    = 69265,    // 2 s cast, summons 36758 at its spell_target_position
    SPELL_READY_PARACHUTE                   = 69272,    // 2 s cast, dummy on the passenger of seat 0 (the parachute)
    SPELL_EXPLOSION                         = 62987,
    SPELL_LOW_POLY_FIRE                     = 52855,
    SPELL_PARACHUTE                         = 45472,

    GOSSIP_MENU_SLINKY                      = 10846,
    GOSSIP_OPTION_READY                     = 0,

    SAY_FOLLOW_MY_LEAD                      = 0,
    SAY_ARMING_EXPLOSIVES                   = 1,
    SAY_SET_TO_BLOW                         = 2,
    SAY_HOP_ON                              = 3,
    SAY_WAIT_FOR_GRUNWALD                   = 4,        // ours, as the two below
    SAY_ONE_AT_A_TIME                       = 5,        // whispered
    SAY_RUN_OVER                            = 6,

    SEAT_PARACHUTE                          = 0,        // VehicleSeat 6386, at her hip
    SEAT_RIDER                              = 1,        // VehicleSeat 6391, 1 yd under her

    RUN_TICK                                = 500,
    RUN_ACCEPT_DELAY                        = 5000,     // "after a few seconds" (wiki); the gossip option skips it
    RUN_TIME_LIMIT                          = 240000,   // ours: the fight and the loot; the next player waits no longer
    RUN_GRUNWALD_RETRY                      = 2000,
    RUN_FIRE_TIME                           = 60000
};

enum SlinkyState
{
    STATE_IDLE,             // at the foot of the tower, quest giver
    STATE_PRIMED,           // quest accepted, waiting the few seconds or for the gossip option
    STATE_CLIMB_1,          // both on their first seats
    STATE_CLIMB_2,
    STATE_CLIMB_3,
    STATE_ROOF,             // fighting beside the player until Grunwald is dead
    STATE_ARMING,           // casting Arm Explosives
    STATE_READYING,         // casting Ready Parachute, the parachute on her back
    STATE_WAIT_HEAD,        // waiting for the player to loot the head
    STATE_HOP_ON,           // parachute clickable
    STATE_GLIDE,            // down with the player under her
    STATE_RETURN            // down alone (run given up)
};

float const SlinkyStartRange    = 20.0f;    // the runner must be this close when the run starts
float const SlinkyRunRange      = 120.0f;   // further than this from Slinky the runner has left the run
float const SlinkyGlideSpeed    = 12.0f;    // ours
float const SeatEnterSpeed      = 7.0f;     // VehicleSeat m_enterSpeed of seats 6346 / 6349
float const TowerRoofRadius     = 12.0f;    // inside the parapet, from TowerMiddle
float const TowerRoofMinZ       = 175.0f;   // the roof floor is at 179.78

// Ours: both spots lie between the sniffed roof spawns (Grunwald, Mariel and two bunnies at z 179.861); the vmaps have
// the roof floor at 179.78 under each of them
Position const PlayerRoofPos    = { 2867.9f, -4028.5f, 179.87f, 1.2f };
Position const SlinkyRoofPos    = { 2870.4f, -4027.0f, 179.87f, 1.2f };
Position const ExplosivesPos    = { 2868.7f, -4022.0f, 179.861f, 0.0f };   // as spell_target_position 69265
Position const TowerMiddle      = { 2868.5f, -4027.0f, 0.0f, 0.0f };
// Slinky's post on the ground (her spawn; terrain 122.52): where a runner whose run ends on the roof is set down, and one
// who logs in up there or in the air beside the tower (player_azshara_tower_login)
Position const TowerFootPos     = { 2900.95f, -4063.19f, 122.6f, 0.0f };
// Over the parapet on the side of her post, then down to it (ours). The roof floor is at 179.78 and the canopy above it
// starts at 185.3 (vmaps); this point is outside the wall
Position const GlideRimPos      = { 2877.8f, -4037.4f, 183.0f, 0.0f };

// 36729 - Slinky Sharpshiv
// What the player sees (wiki Lightning_Strike_Assassination notes; Wowhead 14464 2010-11-29 [+9], 2012-09-17 [+6]; one
// at a time from a late comment on 14462's page, 2024-05-05 [+1]): on accepting the quest Slinky says "Follow my lead, $n!". A few seconds later, or at once on "I'm
// ready, Slinky. Let's do this.", the two of them go up the outside of the tower in three stages and stand on the roof
// beside Captain Grunwald and Mariel Dawnsong; Slinky fights with the player. When Grunwald dies she says "Grab the
// Captain's head - I'm arming the explosives." and sets a barrel on the roof, then "Okay, this place is set to blow.
// Let's get out of here!" and readies the parachute on her back. Once the player has the head: "Hop on!". He clicks the
// parachute, hangs under her, and they glide down to her post; as they land the tower top blows up and burns. One player
// at a time: while she is away nobody can talk to her.
//
// The mechanics are Blizzard's where the data shows them: the six sniffed seat bunnies on the wall and Rappel Up Building
// 69213-69215 for the climb, Arm Explosives 69265, Ready Parachute 69272 (it targets the passenger of her seat 0, so the
// parachute rides there), Geronimo! 69282 from the parachute's spellclick for seat 1.
//
// Ours: every timing; the two landing spots on the roof and the glide path; Slinky cannot be killed during a run (the
// player would be left on the roof); what ends a run early (the runner dead, gone, further than 120 yd, out of his seat
// on the wall, without the quest once on the roof, or four minutes): she goes back to her post alone. Nobody falls: a
// living runner who is left in the air, out of a wall seat or from under her, gets a parachute, and one left on the roof
// is told so and set down at her post; once the glide has begun she lands whatever becomes of the quest or the clock.
// A logout up there is dealt with at the next login (player_azshara_tower_login below): the character is saved before
// he leaves his seat (WorldSession::LogoutPlayer), so nothing done at the logout reaches the saved position.
// The run does not start while Grunwald is dead: she says so and waits at her post for as long as the runner stays
// beside her with the quest (the four minutes count from the climb); nobody else can take the run over meanwhile.
// Grunwald's head: the runner is made his loot recipient when no player has tapped him, so a kill that was all hers
// still leaves the head. The blast is the barrel's own (the tower's 36654 bunnies belong to Blacken the Skies).
// A runner who dies on the roof is not helped: she leaves, and he rises at his corpse up there.
// Not built: the grapple cord visuals (69185 / 69177 / 69249 / 69186), whose wiring is in no source.
struct npc_azshara_slinky_sharpshiv : public ScriptedAI
{
    npc_azshara_slinky_sharpshiv(Creature* creature) : ScriptedAI(creature)
    {
        // Her spawn point, not the current home: the home moves to the roof during a run
        if (CreatureData const* data = creature->GetCreatureData())
            _postPos.Relocate(data->posX, data->posY, data->posZ, data->orientation);
        else
            _postPos = creature->GetHomePosition();
        _npcFlags = creature->GetCreatureTemplate()->npcflag;
    }

    void Reset() override
    {
        // An evade at her post, a respawn. Never during a run: EnterEvadeMode keeps the run's state then
        if (_state == STATE_IDLE || !me->IsAlive())
            ClearRun();
    }

    void JustAppeared() override
    {
        ScriptedAI::JustAppeared();
        ClearRun();
        RestorePost(false);
    }

    void JustDied(Unit* /*killer*/) override
    {
        // Only at her post: DamageTaken keeps her alive during a run
        DismissSummons();
        ClearRun();
    }

    void OnQuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() != QUEST_LIGHTNING_STRIKE_ASSASSINATION || _state != STATE_IDLE)
            return;

        Talk(SAY_FOLLOW_MY_LEAD, player);
        _runnerGUID = player->GetGUID();
        _state = STATE_PRIMED;
        _stateTime = 0;
        _runTime = 0;
        _tick = RUN_TICK;
        _saidWait = false;
    }

    bool OnGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != GOSSIP_MENU_SLINKY || gossipListId != GOSSIP_OPTION_READY)
            return false;

        CloseGossipMenuFor(player);

        if (_state != STATE_IDLE && _state != STATE_PRIMED)
            return true;

        // Somebody else's run is about to start, or waits for Grunwald: it is not taken over
        if (_state == STATE_PRIMED && _runnerGUID != player->GetGUID())
        {
            if (GetRunner())
            {
                Talk(SAY_ONE_AT_A_TIME, player);
                return true;
            }
        }

        if (player->GetQuestStatus(QUEST_LIGHTNING_STRIKE_ASSASSINATION) != QUEST_STATUS_INCOMPLETE || player->HasItemCount(ITEM_GRUNWALDS_HEAD))
            return true;

        _runnerGUID = player->GetGUID();
        _runTime = 0;
        _tick = RUN_TICK;
        _saidWait = false;
        // Not from inside the gossip handler: on the next update
        _state = STATE_PRIMED;
        _stateTime = RUN_ACCEPT_DELAY;
        return true;
    }

    void PassengerBoarded(Unit* passenger, int8 seatId, bool apply) override
    {
        if (passenger->GetTypeId() != TYPEID_PLAYER)
            return;

        if (!apply)
            return;

        if (_state == STATE_HOP_ON && seatId == SEAT_RIDER && passenger->GetGUID() == _runnerGUID)
            _boarded = true;
        else
            _strangers = true;      // dealt with on the next update, not from inside the boarding call
    }

    void JustSummoned(Creature* summon) override
    {
        if (summon->GetEntry() == NPC_SHARPSHIVS_EXPLOSIVES)
            _explosivesGUID = summon->GetGUID();
    }

    // Leaving her last seat she lands on the roof; anywhere else the seat's own position will do (a run given up)
    void GetVehicleExitPosition(Vehicle* /*vehicle*/, int8 /*seatId*/, Position& pos) override
    {
        if (_state == STATE_CLIMB_3)
            pos.Relocate(SlinkyRoofPos);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_state > STATE_PRIMED && damage >= me->GetHealth())
            damage = me->GetHealth() > 1 ? me->GetHealth() - 1 : 0;
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (_state <= STATE_PRIMED)
        {
            ScriptedAI::EnterEvadeMode(why);
            return;
        }

        // On the roof and on the way: no run home, no reset
        me->GetThreatManager().ClearAllThreat();
        me->CombatStop(true);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_state != STATE_IDLE)
        {
            _stateTime += diff;
            // The four minutes are for the run itself, not for the wait at her post
            if (_state != STATE_PRIMED)
                _runTime += diff;

            if (_strangers)
            {
                _strangers = false;
                EjectStrangers();
            }

            if (_tick <= diff)
            {
                _tick = RUN_TICK;
                UpdateRun();
            }
            else
                _tick -= diff;
        }

        switch (_state)
        {
            case STATE_IDLE:
            case STATE_PRIMED:
            case STATE_ROOF:
            case STATE_WAIT_HEAD:
            case STATE_HOP_ON:
                break;
            default:
                return;     // climbing, casting, gliding: no melee
        }

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    Player* GetRunner() const
    {
        return ObjectAccessor::GetPlayer(*me, _runnerGUID);
    }

    // The runner while he can still take part in the run
    Player* GetValidRunner(bool needsQuest) const
    {
        Player* runner = GetRunner();
        if (!runner || !runner->IsInWorld() || !runner->IsAlive() || runner->GetMapId() != me->GetMapId())
            return nullptr;

        if (runner->GetExactDist(me) > SlinkyRunRange)
            return nullptr;

        if (needsQuest)
        {
            QuestStatus status = runner->GetQuestStatus(QUEST_LIGHTNING_STRIKE_ASSASSINATION);
            if (status != QUEST_STATUS_INCOMPLETE && status != QUEST_STATUS_COMPLETE)
                return nullptr;
        }

        return runner;
    }

    void SetState(SlinkyState state)
    {
        _state = state;
        _stateTime = 0;
    }

    void UpdateRun()
    {
        if (_state == STATE_RETURN)
        {
            if (_stateTime >= 1000 && (me->movespline->Finalized() || _stateTime >= 20000))
                RestorePost(true);
            return;
        }

        // The quest is looked at on the roof only: nobody is dropped off the wall for abandoning it half way up, and once
        // the glide has begun she lands, whatever became of the quest or the clock
        bool gliding = _state == STATE_GLIDE;
        Player* runner = GetValidRunner(_state >= STATE_ROOF && !gliding);
        if (!runner || (!gliding && _runTime >= RUN_TIME_LIMIT) || HasLeftHisSeat(runner))
        {
            GiveUp();
            return;
        }

        switch (_state)
        {
            case STATE_PRIMED:
                if (_stateTime >= RUN_ACCEPT_DELAY)
                    StartClimb(runner);
                break;
            case STATE_CLIMB_1:
                if (_stateTime >= _stageTime)
                    Climb(runner, NPC_TOWER_SEAT_02, NPC_TOWER_NPC_SEAT_02, SPELL_RAPPEL_UP_BUILDING_2, STATE_CLIMB_2);
                break;
            case STATE_CLIMB_2:
                if (_stateTime >= _stageTime)
                    Climb(runner, NPC_TOWER_SEAT_03, NPC_TOWER_NPC_SEAT_03, SPELL_RAPPEL_UP_BUILDING_3, STATE_CLIMB_3);
                break;
            case STATE_CLIMB_3:
                if (_stateTime >= _stageTime)
                    ReachRoof(runner);
                break;
            case STATE_ROOF:
                UpdateRoof(runner);
                break;
            case STATE_ARMING:
                if (_stateTime >= 3000)
                    ReadyParachute(runner);
                break;
            case STATE_READYING:
                if (_stateTime >= 2500)
                    SetState(STATE_WAIT_HEAD);
                break;
            case STATE_WAIT_HEAD:
                AssistRunner(runner);
                if (runner->HasItemCount(ITEM_GRUNWALDS_HEAD))
                {
                    Talk(SAY_HOP_ON, runner);
                    if (Creature* parachute = ObjectAccessor::GetCreature(*me, _parachuteGUID))
                        parachute->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
                    SetState(STATE_HOP_ON);
                }
                break;
            case STATE_HOP_ON:
                AssistRunner(runner);
                if (_boarded)
                    StartGlide();
                break;
            case STATE_GLIDE:
                if (_stateTime >= 1000 && (me->movespline->Finalized() || _stateTime >= 20000))
                    Land(runner);
                break;
            default:
                break;
        }
    }

    void StartClimb(Player* runner)
    {
        if (runner->GetExactDist(me) > SlinkyStartRange || runner->GetVehicle() || me->IsInCombat())
        {
            // He walked off, sits on something else, or she is under attack: nothing started, the gossip option stays
            ClearRun();
            return;
        }

        // Ours: nobody goes up to wait five minutes for a respawn with her away from her post; they wait down here
        if (!me->FindNearestCreature(NPC_CAPTAIN_GRUNWALD, 150.0f))
        {
            // The wait lasts while he stays beside her with the quest (checked above and here); the run's clock is not running
            if (runner->GetQuestStatus(QUEST_LIGHTNING_STRIKE_ASSASSINATION) != QUEST_STATUS_INCOMPLETE)
            {
                ClearRun();
                return;
            }

            if (!_saidWait)
            {
                _saidWait = true;
                Talk(SAY_WAIT_FOR_GRUNWALD, runner);
            }
            _stateTime = RUN_ACCEPT_DELAY - RUN_GRUNWALD_RETRY;
            return;
        }

        // Left over from a run he logged out of
        RemoveRappelAuras(runner);
        _runTime = 0;

        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, 0);
        me->SetReactState(REACT_PASSIVE);
        _away = true;

        Climb(runner, NPC_TOWER_SEAT_01, NPC_TOWER_NPC_SEAT_01, SPELL_RAPPEL_UP_BUILDING_1, STATE_CLIMB_1);
    }

    // One stage of the climb: the runner onto his seat, Slinky onto hers
    void Climb(Player* runner, uint32 seatEntry, uint32 npcSeatEntry, uint32 rappelSpell, SlinkyState next)
    {
        Creature* seat = me->FindNearestCreature(seatEntry, 150.0f);
        Creature* npcSeat = me->FindNearestCreature(npcSeatEntry, 150.0f);
        if (!seat || !npcSeat || !seat->IsVehicle() || !npcSeat->IsVehicle())
        {
            TC_LOG_ERROR("scripts", "npc_azshara_slinky_sharpshiv: tower seat %u or %u is missing, run of player %u given up",
                seatEntry, npcSeatEntry, runner->GetGUID().GetCounter());
            GiveUp();
            return;
        }

        float distance = runner->GetExactDist(seat);

        runner->CastSpell(runner, rappelSpell, true);
        if (runner->GetVehicleBase() != seat)
        {
            // The spell found no seat: its dummy half is on the runner all the same
            runner->RemoveAurasDueToSpell(rappelSpell);
            runner->EnterVehicle(seat, 0, true);
        }

        if (runner->GetVehicleBase() != seat)
        {
            TC_LOG_ERROR("scripts", "npc_azshara_slinky_sharpshiv: player %u could not board tower seat %u, run given up",
                runner->GetGUID().GetCounter(), seatEntry);
            GiveUp();
            return;
        }

        me->EnterVehicle(npcSeat, 0, true);

        // The client moves the rider onto the seat at the seat's enter speed
        _stageTime = uint32(std::min(std::max(distance / SeatEnterSpeed, 2.0f), 9.0f) * IN_MILLISECONDS) + 500;
        SetState(next);
    }

    void ReachRoof(Player* runner)
    {
        // Both leave their last seat for a spot on the roof: npc_azshara_tower_seat_03 names the runner's, and
        // GetVehicleExitPosition below hers (a plain exit would use the seat bunny's own position, on the rim)
        runner->ExitVehicle();
        RemoveRappelAuras(runner);
        me->ExitVehicle();

        // She fights up here: the leash is measured from the home position
        me->SetHomePosition(SlinkyRoofPos);
        me->SetReactState(REACT_AGGRESSIVE);
        _sawGrunwald = false;
        SetState(STATE_ROOF);
    }

    void UpdateRoof(Player* runner)
    {
        Creature* grunwald = me->FindNearestCreature(NPC_CAPTAIN_GRUNWALD, 60.0f);
        if (grunwald)
        {
            _sawGrunwald = true;
            // Damage of hers sets no loot recipient (Creature::SetLootRecipient wants a player or his pet), and a corpse
            // without one holds no loot: the head would need a hit of the runner's own. An evade clears it again
            if (!grunwald->HasLootRecipient())
                grunwald->SetLootRecipient(runner);
            if (!me->GetVictim() && _stateTime >= 1500)
                AttackStart(grunwald);
            return;
        }

        // Dead in this run, or dead before it with the head already looted by the runner
        if (!_sawGrunwald && !runner->HasItemCount(ITEM_GRUNWALDS_HEAD))
        {
            AssistRunner(runner);
            return;
        }

        Talk(SAY_ARMING_EXPLOSIVES, runner);
        me->InterruptNonMeleeSpells(false);
        me->AttackStop();
        DoCast(me, SPELL_ARM_EXPLOSIVES);
        SetState(STATE_ARMING);
    }

    // Mariel, or whatever else is on the runner
    void AssistRunner(Player* runner)
    {
        if (me->GetVictim())
            return;

        if (Creature* mariel = me->FindNearestCreature(NPC_MARIEL_DAWNSONG, 40.0f))
            if (mariel->IsInCombat() && mariel->GetVictim() && (mariel->GetVictim() == runner || mariel->GetVictim() == me))
                AttackStart(mariel);
    }

    void ReadyParachute(Player* runner)
    {
        // The cast was interrupted or found no destination: the barrel all the same
        if (!ObjectAccessor::GetCreature(*me, _explosivesGUID))
            me->SummonCreature(NPC_SHARPSHIVS_EXPLOSIVES, ExplosivesPos, TEMPSUMMON_TIMED_DESPAWN, Milliseconds(180000));

        Talk(SAY_SET_TO_BLOW, runner);

        if (TempSummon* parachute = me->SummonCreature(NPC_SHARPSHIVS_PARACHUTE, *me, TEMPSUMMON_TIMED_DESPAWN, Milliseconds(RUN_TIME_LIMIT)))
        {
            _parachuteGUID = parachute->GetGUID();
            parachute->EnterVehicle(me, SEAT_PARACHUTE, true);
        }

        me->InterruptNonMeleeSpells(false);
        me->AttackStop();
        DoCast(me, SPELL_READY_PARACHUTE);
        SetState(STATE_READYING);
    }

    void StartGlide()
    {
        if (Creature* parachute = ObjectAccessor::GetCreature(*me, _parachuteGUID))
            parachute->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);

        LaunchGlide();
        SetState(STATE_GLIDE);
    }

    void LaunchGlide()
    {
        me->SetReactState(REACT_PASSIVE);
        me->InterruptNonMeleeSpells(false);
        me->AttackStop();
        me->GetThreatManager().ClearAllThreat();
        me->CombatStop(true);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        me->SetDisableGravity(true);

        Movement::PointsArray path;
        path.push_back(G3D::Vector3(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ()));
        // From the roof over the parapet; from anywhere else (a run given up on the wall) straight down
        if (me->GetPositionZ() > GlideRimPos.GetPositionZ() - 10.0f && me->GetExactDist2d(&TowerMiddle) < 12.0f)
            path.push_back(G3D::Vector3(GlideRimPos.GetPositionX(), GlideRimPos.GetPositionY(), GlideRimPos.GetPositionZ()));
        path.push_back(G3D::Vector3(_postPos.GetPositionX(), _postPos.GetPositionY(), _postPos.GetPositionZ()));

        Movement::MoveSplineInit init(me);
        init.MovebyPath(path);
        init.SetFly();
        init.SetUncompressed();
        init.SetVelocity(SlinkyGlideSpeed);
        init.Launch();
    }

    void Land(Player* runner)
    {
        if (runner->GetVehicleBase() == me)
            runner->ExitVehicle();

        // "As the duo lands, the tower explodes" (wiki): the barrel's own blast and fire
        if (Creature* explosives = ObjectAccessor::GetCreature(*me, _explosivesGUID))
        {
            explosives->CastSpell(explosives, SPELL_EXPLOSION, true);
            explosives->CastSpell(explosives, SPELL_LOW_POLY_FIRE, true);
            explosives->DespawnOrUnsummon(RUN_FIRE_TIME);
        }
        _explosivesGUID.Clear();

        RestorePost(true);
    }

    // The run ends without the ride down
    void GiveUp()
    {
        Player* runner = GetRunner();
        bool wasAway = _away;

        if (runner && runner->IsInWorld())
        {
            bool wasRiding = false;
            if (Unit* base = runner->GetVehicleBase())
            {
                if (base == me || IsTowerSeat(base->GetEntry()))
                {
                    runner->ExitVehicle();
                    wasRiding = true;
                }
            }
            RemoveRappelAuras(runner);

            // Nobody falls and nobody is left up there. Out of a seat on the wall or from under her he is in the air (he may
            // have stepped out by himself a moment ago): a parachute. Standing on the roof (the four minutes, the quest
            // abandoned): she tells him and he is set down at her post, where the gossip option starts another run
            if (wasAway && runner->IsAlive() && runner->GetMapId() == me->GetMapId())
            {
                bool onRoof = !wasRiding && runner->GetPositionZ() > TowerRoofMinZ && runner->GetExactDist2d(&TowerMiddle) < TowerRoofRadius;
                bool aboveGround = runner->GetPositionZ() > _postPos.GetPositionZ() + 5.0f && runner->GetExactDist2d(&TowerMiddle) < 80.0f;
                if (runner->GetExactDist(me) < 60.0f)
                    Talk(SAY_RUN_OVER, runner);
                if (onRoof)
                    runner->NearTeleportTo(TowerFootPos.GetPositionX(), TowerFootPos.GetPositionY(), TowerFootPos.GetPositionZ(), runner->GetOrientation());
                else if (wasRiding || aboveGround)
                    runner->CastSpell(runner, SPELL_PARACHUTE, true);
            }
        }

        DismissSummons();
        ClearRun();

        if (!wasAway)
            return;

        if (me->GetVehicleBase())
            me->ExitVehicle();

        // Still at her post (the first seat was missing): nothing to fly
        if (me->GetExactDist(&_postPos) < 5.0f)
        {
            RestorePost(true);
            return;
        }

        LaunchGlide();
        _tick = RUN_TICK;
        SetState(STATE_RETURN);
    }

    void DismissSummons()
    {
        if (Creature* parachute = ObjectAccessor::GetCreature(*me, _parachuteGUID))
        {
            // Out of the seat first: an occupied seat freed later would give Slinky the spellclick flag back
            parachute->ExitVehicle();
            parachute->DespawnOrUnsummon();
        }
        _parachuteGUID.Clear();

        if (Creature* explosives = ObjectAccessor::GetCreature(*me, _explosivesGUID))
            explosives->DespawnOrUnsummon();
        _explosivesGUID.Clear();
    }

    void EjectStrangers()
    {
        Vehicle* kit = me->GetVehicleKit();
        if (!kit)
            return;

        std::list<Unit*> strangers;
        for (auto&& seat : kit->Seats)
            if (Unit* passenger = ObjectAccessor::GetUnit(*me, seat.second.Passenger.Guid))
                if (passenger->GetTypeId() == TYPEID_PLAYER && passenger->GetGUID() != _runnerGUID)
                    strangers.push_back(passenger);

        for (Unit* passenger : strangers)
            passenger->ExitVehicle();
    }

    static void RemoveRappelAuras(Player* runner)
    {
        runner->RemoveAurasDueToSpell(SPELL_RAPPEL_UP_BUILDING_1);
        runner->RemoveAurasDueToSpell(SPELL_RAPPEL_UP_BUILDING_2);
        runner->RemoveAurasDueToSpell(SPELL_RAPPEL_UP_BUILDING_3);
    }

    // The seats can be left (VehicleSeat flags): a runner who did is falling, and the run is over
    bool HasLeftHisSeat(Player* runner) const
    {
        Unit* base = runner->GetVehicleBase();
        switch (_state)
        {
            case STATE_CLIMB_1:
            case STATE_CLIMB_2:
            case STATE_CLIMB_3:
                return !base || !IsTowerSeat(base->GetEntry());
            case STATE_GLIDE:
                return base != me;
            default:
                return false;
        }
    }

    static bool IsTowerSeat(uint32 entry)
    {
        return entry == NPC_TOWER_SEAT_01 || entry == NPC_TOWER_SEAT_02 || entry == NPC_TOWER_SEAT_03;
    }

    void ClearRun()
    {
        _runnerGUID.Clear();
        _state = STATE_IDLE;
        _stateTime = 0;
        _runTime = 0;
        _stageTime = 0;
        _boarded = false;
        _strangers = false;
        _sawGrunwald = false;
        _saidWait = false;
    }

    // Back at the foot of the tower as the quest giver
    void RestorePost(bool arrived)
    {
        DismissSummons();
        ClearRun();

        me->SetDisableGravity(false);
        me->SetHomePosition(_postPos);
        if (arrived)
        {
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MoveIdle();
            me->GetThreatManager().ClearAllThreat();
            me->CombatStop(true);
            me->NearTeleportTo(_postPos.GetPositionX(), _postPos.GetPositionY(), _postPos.GetPositionZ(), _postPos.GetOrientation());
        }

        me->SetReactState(REACT_AGGRESSIVE);
        // Absolute: an emptied seat sets the spellclick flag on its vehicle (Vehicle::RemovePassenger)
        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, _npcFlags);
        _away = false;
    }

    Position _postPos;
    uint32 _npcFlags;
    ObjectGuid _runnerGUID;
    ObjectGuid _explosivesGUID;
    ObjectGuid _parachuteGUID;
    SlinkyState _state = STATE_IDLE;
    uint32 _stateTime = 0;
    uint32 _runTime = 0;
    uint32 _stageTime = 0;
    uint32 _tick = RUN_TICK;
    bool _away = false;         // not at her post (npcflag 0, passive or fighting on the roof)
    bool _boarded = false;
    bool _strangers = false;
    bool _sawGrunwald = false;
    bool _saidWait = false;     // "wait for Grunwald" is said once per run
};

float const TowerLoginRange     = 60.0f;    // from TowerMiddle: the wall seats, the roof and her glide to the post (48 yd)
float const TowerLoginMidAirYd  = 5.0f;
uint32 const MAP_KALIMDOR_C4    = 1;

// A runner who logged out on a wall seat or under Slinky was saved where he sat, 26 to 60 yd up (WorldSession::LogoutPlayer
// saves before the seat is left, and OnPlayerLogout comes after the save too), and one who logged out on the roof logs
// in on it with Slinky gone. At login (ours): a living player within 60 yd of the tower who is more than 5 yd above the
// ground with nothing holding him up (no vehicle, transport, taxi, mount or flight), or who stands on its roof with the
// quest in his log, is set down at Slinky's post. Nobody else is touched: not a player on the stairs or the floors of
// the tower (the ground is under his feet), not one on the roof without the quest.
// Not from OnLogin itself: the client is still on its loading screen and a near teleport sent now may never be
// acknowledged (as player_bs_aodr_login); he is held in the air for 3 s (gravity off) and set down then
class player_azshara_tower_login : public PlayerScript
{
public:
    player_azshara_tower_login() : PlayerScript("player_azshara_tower_login") { }

    void OnLogin(Player* player) override
    {
        if (!IsStranded(player))
            return;

        player->SetDisableGravity(true);
        player->m_Events.AddLambdaEventAtOffset([player]()
        {
            if (!player->IsInWorld() || player->GetSession()->PlayerLogout())
                return;

            if (!player->IsBeingTeleported() && IsStranded(player))
                player->NearTeleportTo(TowerFootPos.GetPositionX(), TowerFootPos.GetPositionY(), TowerFootPos.GetPositionZ(), player->GetOrientation());

            for (uint32 delay : { 100, 1500 })
                player->m_Events.AddLambdaEventAtOffset([player]()
                {
                    if (!player->IsInWorld() || IsHeldUp(player))
                        return;

                    if (!player->SetDisableGravity(false))
                        player->SetDisableGravity(false, true);
                }, delay);
        }, 3000);
    }

private:
    static bool IsHeldUp(Player* player)
    {
        return player->GetVehicle() || player->GetTransport() || player->IsInFlight() || player->IsMounted()
            || player->HasAuraType(SPELL_AURA_FLY) || player->HasAuraType(SPELL_AURA_MOD_INCREASE_MOUNTED_FLIGHT_SPEED);
    }

    static bool IsStranded(Player* player)
    {
        if (player->GetMapId() != MAP_KALIMDOR_C4 || !player->IsAlive() || player->IsGameMaster() || IsHeldUp(player))
            return false;

        if (player->GetExactDist2d(&TowerMiddle) > TowerLoginRange || player->GetPositionZ() < TowerFootPos.GetPositionZ() + TowerLoginMidAirYd)
            return false;

        float const ground = player->GetMap()->GetHeight(player->GetPhaseMask(), player->GetPositionX(), player->GetPositionY(),
            player->GetPositionZ(), true, 500.0f);
        if (ground <= INVALID_HEIGHT || player->GetPositionZ() - ground > TowerLoginMidAirYd)
            return true;

        // On the roof itself
        if (player->GetPositionZ() < TowerRoofMinZ || player->GetExactDist2d(&TowerMiddle) > TowerRoofRadius)
            return false;

        QuestStatus status = player->GetQuestStatus(QUEST_LIGHTNING_STRIKE_ASSASSINATION);
        return status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE;
    }
};

// 36716, 36718, 36720 - Tower Scaling Vehicle Seat 01-03
// The last stage of the climb hangs its rider on the outside of the parapet (VehicleSeat 6349, 4 yd behind and 5 yd below
// the bunny), and a rider who leaves a seat is put at the vehicle's own position, here on the rim of the roof. Whoever
// leaves seat 03, however the ride ended, is set down on the roof itself instead (ours: the spot). A logout on a seat is
// player_azshara_tower_login's business.
struct npc_azshara_tower_seat : public NullCreatureAI
{
    npc_azshara_tower_seat(Creature* creature) : NullCreatureAI(creature) { }

    void GetPassengerExitPosition(Unit* /*passenger*/, int8 /*seatId*/, Position& pos) override
    {
        if (me->GetEntry() == NPC_TOWER_SEAT_03)
            pos.Relocate(PlayerRoofPos);
    }
};

enum FadeToBlack
{
    NPC_KATRANA                     = 36638,
    NPC_MALICION                    = 36649,
    NPC_KALECGOS                    = 36689,

    SPELL_TWILIGHT_BARRIER          = 69135,    // -50 % damage taken, 20 s
    SPELL_FLAME_BURST_TRIGGER       = 69114,    // missile at the target's place, lands as 69115
    SPELL_FLAME_BURST_AREA          = 69115,    // Malicion's flame patch: 2 yd persistent dummy, 40 s
    SPELL_FLAME_BURST_FIRE          = 88596,    // its fire, 10 damage a tick to Malicion's enemies

    SPELL_RIDE_VEHICLE              = 43671,    // the captive's ride on Malicion (vehicle 571, seat 6746)
    SPELL_FROSTFIRE_BREATH          = 69841,    // Kalecgos's, sql condition: Malicion only
    SPELL_MALICION_KILL_CREDIT      = 69853,    // KILL_CREDIT2 36649, 60 yd, castable while dead; sql condition: players

    SAY_KATRANA_AGGRO               = 0,        // 36908 "You've come seeking your death? Happy to oblige."
    SAY_MALICION_CAPTIVE            = 0,        // 36897 "You may have saved Azuregos, $r, but your life ends here!"

    // Data 0 <value>, Katrana -> Malicion
    DATA_MALICION_GRAB              = 1,        // Katrana died: the grab and Kalecgos
    DATA_MALICION_LIFT_OFF          = 2,        // Katrana fights: up over the altar, watching, breathing flames
    DATA_MALICION_STAND_DOWN        = 4,        // Katrana does not fight: back to the ground

    POINT_MALICION_WATCH            = 1,
    POINT_MALICION_SWOOP            = 2,
    POINT_MALICION_CARRY            = 3,

    MALICION_EMOTE_STATE_GROUND     = 455,      // as his old script set it on reset
    MALICION_ANIM_TIER_HOVER        = 2,        // UNIT_FIELD_BYTES_1 anim tier, as his old script
    MALICION_GRAB_TIME_LIMIT        = 90000,
    MALICION_SIGNAL_TIME_LIMIT      = 15000,    // watching without a word from Katrana (she signals every 5 s)
    MALICION_COMBAT_CHECK_TIME      = 1000,
    MALICION_CORPSE_DELAY           = 60,       // seconds; a rank 1 corpse would lie 300 s and hold his respawn back
    MALICION_WAIT_FOR_KATRANA       = 600,      // seconds; his respawn while she is dead: she brings him back sooner

    KATRANA_FLAME_CHECK_TIME        = 500,
    KATRANA_LIFT_OFF_TIME           = 5000,
    KATRANA_STAND_DOWN_TIME         = 10000
};

float const MalicionSignalRange = 80.0f;        // his watch point is 16 yd above her; a fight can drag her a long way
float const MalicionPairRange   = 150.0f;       // the two looking for each other's corpse or empty spawn
float const MalicionCombatRange = 100.0f;       // an attacker further away than this is let go

// 36638 - Twilight Lord Katrana
// What the player sees (Fade to Black 24467; Wowhead 2012-05-19 [+1] / [+2], 2012-01-18 [+2], 2013-06-02 [+5], wiki):
// pulling Katrana or Malicion starts both: she yells "You've come seeking your death? Happy to oblige." and fights, and
// Malicion lifts off and watches from over the altar. Below 60 % health she raises a Twilight Barrier now and then; when
// she stands in one of the fire patches Malicion breathes at her attackers the barrier is gone at once ("dragging her
// through his flames"). When she dies, to anyone, Malicion comes down for a player (npc_azshara_malicion below).
//
// She was SmartAI; she is a script for the one thing SmartAI cannot see, the fire patch under her: a persistent area
// aura reaches only the enemies of its caster here (DynObjAura::FillTargetMap), so the patch never touches her.
// Ours: how close to a patch counts (its radius plus 1.5 yd); that Malicion goes back to the ground within ten seconds
// when she is not fighting (he would hover for ever after an evade); the 80 yd her death reaches him over.
// Ours too, the pair's respawn: she is never there without him. When she appears (respawn, grid load) and when she is
// pulled, a dead Malicion is brought back on the spot; when she dies while he is dead, his respawn waits for hers.
// She returns 120 s after her death (60 s corpse + 60 s spawn time; sooner when looted, Rate.Corpse.Decay.Looted).
struct npc_azshara_twilight_lord_katrana : public ScriptedAI
{
    npc_azshara_twilight_lord_katrana(Creature* creature) : ScriptedAI(creature) { }

    void JustAppeared() override
    {
        ScriptedAI::JustAppeared();
        BringMalicion();
    }

    void Reset() override
    {
        _barrierTimer = 0;
        _flameTimer = KATRANA_FLAME_CHECK_TIME;
        _liftOffTimer = KATRANA_LIFT_OFF_TIME;
        _standDownTimer = KATRANA_STAND_DOWN_TIME;
    }

    void EnterCombat(Unit* /*who*/) override
    {
        Talk(SAY_KATRANA_AGGRO);
        // Killed by hand a moment ago: he is back for her fight
        BringMalicion();
        SignalMalicion(DATA_MALICION_LIFT_OFF);
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (me->FindNearestCreature(NPC_MALICION, MalicionSignalRange))
            SignalMalicion(DATA_MALICION_GRAB);
        else if (Creature* malicion = me->FindNearestCreature(NPC_MALICION, MalicionPairRange, false))
            malicion->SetRespawnTime(MALICION_WAIT_FOR_KATRANA);    // not back before her
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
        {
            // Not fighting: Malicion has nothing to watch
            if (_standDownTimer <= diff)
            {
                _standDownTimer = KATRANA_STAND_DOWN_TIME;
                if (!me->IsInCombat())
                    SignalMalicion(DATA_MALICION_STAND_DOWN);
            }
            else
                _standDownTimer -= diff;
            return;
        }

        // Malicion lands again when everyone he burned is gone; while she fights he belongs over the altar
        if (_liftOffTimer <= diff)
        {
            _liftOffTimer = KATRANA_LIFT_OFF_TIME;
            SignalMalicion(DATA_MALICION_LIFT_OFF);
        }
        else
            _liftOffTimer -= diff;

        if (_flameTimer <= diff)
        {
            _flameTimer = KATRANA_FLAME_CHECK_TIME;
            if (me->HasAura(SPELL_TWILIGHT_BARRIER) && IsInMalicionsFlames())
                me->RemoveAurasDueToSpell(SPELL_TWILIGHT_BARRIER);
        }
        else
            _flameTimer -= diff;

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        if (me->HealthBelowPct(60))
        {
            if (_barrierTimer <= diff)
            {
                DoCast(me, SPELL_TWILIGHT_BARRIER);
                _barrierTimer = urand(28000, 32000);
            }
            else
                _barrierTimer -= diff;
        }

        DoMeleeAttackIfReady();
    }

private:
    void BringMalicion()
    {
        if (me->FindNearestCreature(NPC_MALICION, MalicionPairRange))
            return;

        if (Creature* malicion = me->FindNearestCreature(NPC_MALICION, MalicionPairRange, false))
            malicion->Respawn(true);
    }

    void SignalMalicion(uint32 value)
    {
        if (Creature* malicion = me->FindNearestCreature(NPC_MALICION, MalicionSignalRange))
            if (malicion->IsAIEnabled)
                malicion->AI()->SetData(0, value);
    }

    bool IsInMalicionsFlames() const
    {
        Creature* malicion = me->FindNearestCreature(NPC_MALICION, MalicionSignalRange);
        if (!malicion)
            return false;

        std::list<DynamicObject*> patches;
        malicion->GetDynObjectList(patches, SPELL_FLAME_BURST_AREA);
        malicion->GetDynObjectList(patches, SPELL_FLAME_BURST_FIRE);
        for (DynamicObject* patch : patches)
            if (me->GetExactDist(patch) <= patch->GetRadius() + 1.5f)
                return true;

        return false;
    }

    uint32 _barrierTimer = 0;
    uint32 _flameTimer = KATRANA_FLAME_CHECK_TIME;
    uint32 _liftOffTimer = KATRANA_LIFT_OFF_TIME;
    uint32 _standDownTimer = KATRANA_STAND_DOWN_TIME;
};

Position const MalicionWatchPos   = { 4764.37f, -7325.12f, 142.045f, 0.0f };    // over the altar, as his old script
Position const MalicionCarryPos   = { 4782.98f, -7319.07f, 135.516f, 0.0f };    // waypoints 36649 point 1
Position const KalecgosSummonPos  = { 4730.54f, -7317.54f, 150.84f, 0.0f };     // as his old script

// 36649 - Malicion
// What the player sees (Fade to Black 24467; sources at Katrana above and in sql 2026_12_16_85): pulled, or when
// Katrana is, he lifts off and watches from over the altar, breathing a fire patch at the nearest player every 9-12 s.
// When Katrana dies he swoops on the living player closest to her, carries him off in front of where he started and
// says "You may have saved Azuregos, $r, but your life ends here!"; Kalecgos arrives and kills him with one breath, and
// every player within 60 yd has the kill.
//
// He was SmartAI. One script now holds the whole scene's timing: SmartAI timed events cannot be removed and created
// again on this core (the removal list is replayed every update and never emptied), and a watcher who must not fight
// cannot go through UpdateVictim: any combat he is given would end in an evade, a landing and another lift-off.
// He never fights: AttackStart does nothing, he has no victim and never chases. He can be fought: a hit puts him in
// combat like anyone, the attackers keep their swings, he does not regenerate, and he dies to enough damage (high
// levels did kill him, Wowhead 2010-11-24 [+5]); his death by anyone's hand gives the same kill to every player within
// 60 yd and ends the scene (Katrana's death then finds nobody to send). Combat on him ends when the scene does (his
// evade on standing down, his death) or, attacker by attacker, 100 yd away from him. While he watches or carries, an
// evade is refused unless the script asks for it. Being in combat on the ground is what starts the scene (not the
// EnterCombat hook): he sends Katrana at whoever hit him and lifts off from the next update, so the move is not
// replaced by anything the attack that pulled him does afterwards; while he watches, the move is issued again whenever
// he is idle away from the watch point. With Katrana dead (a grab that failed) he stays on the ground and takes it.
// His flames start no combat (custom attribute on 69115 / 88596; periodic damage to a player sets none, Unit::DealDamage
// only adds threat on a creature victim) and are removed when he stands down.
// Ours: the timings; the 40 yd of the flames and the 60 yd of the grab; "closest to Katrana" counted among living
// players (a pet or totem in the seat earns nobody the kill); the 90 s after which a grab that did not end in his
// death is given up (he goes home and the scene can start again); standing down after 15 s without a signal from
// Katrana; the respawn: his corpse lies 60 s and he returns with Katrana (npc_azshara_twilight_lord_katrana), or by
// himself 120 s after his death while she lives.
struct npc_azshara_malicion : public ScriptedAI
{
    npc_azshara_malicion(Creature* creature) : ScriptedAI(creature)
    {
        // Combat begun while he rises would take a point in the air for his home
        if (CreatureData const* data = creature->GetCreatureData())
            _homePos.Relocate(data->posX, data->posY, data->posZ, data->orientation);
        else
            _homePos = creature->GetHomePosition();
        creature->SetCorpseDelay(MALICION_CORPSE_DELAY);
    }

    void Reset() override
    {
        _state = STATE_GROUND;
        _stepTime = 0;
        _grabTime = 0;
        _flameTimer = 0;
        _signalTime = 0;
        _liftOff = false;
        _captiveGUID.Clear();
        me->SetCorpseDelay(MALICION_CORPSE_DELAY);
        RemoveFlames();
        me->SetReactState(REACT_AGGRESSIVE);
        me->HandleEmoteStateCommand(MALICION_EMOTE_STATE_GROUND);
        me->RemoveByteFlag(UNIT_FIELD_BYTES_1, UNIT_BYTES_1_OFFSET_ANIM_TIER, MALICION_ANIM_TIER_HOVER);
    }

    // He attacks nobody, in any state: no victim, no chase to replace his flights
    void AttackStart(Unit* /*who*/) override { }

    void SetData(uint32 id, uint32 value) override
    {
        if (id != 0 || !me->IsAlive())
            return;

        switch (value)
        {
            case DATA_MALICION_LIFT_OFF:
                // From the next update, never from inside the call that pulled her or him
                if (_state == STATE_GROUND)
                    _liftOff = true;
                else if (_state == STATE_WATCH)
                    _signalTime = 0;
                break;
            case DATA_MALICION_STAND_DOWN:
                if (_state == STATE_WATCH)
                    StandDown();
                break;
            case DATA_MALICION_GRAB:
                if (_state == STATE_GROUND || _state == STATE_WATCH)
                    StartGrab();
                break;
            default:
                break;
        }
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        // Watching or carrying: only the script sends him home
        if (_state == STATE_GROUND || _standingDown)
            ScriptedAI::EnterEvadeMode(why);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == POINT_MOTION_TYPE && id == POINT_MALICION_CARRY && _state == STATE_CARRY)
            Speak();
    }

    void SpellHit(Unit* /*caster*/, SpellInfo const* spell) override
    {
        if (spell->Id == SPELL_FROSTFIRE_BREATH && me->IsAlive())
            me->Kill(me);
    }

    void JustDied(Unit* /*killer*/) override
    {
        // The kill for every player near, the captive among them; his death ends the captive's ride
        me->CastSpell(me, SPELL_MALICION_KILL_CREDIT, true);
        me->RemoveByteFlag(UNIT_FIELD_BYTES_1, UNIT_BYTES_1_OFFSET_ANIM_TIER, MALICION_ANIM_TIER_HOVER);
        // He hovers by animation only, so the core's fall for a dying flyer passes him by
        me->GetMotionMaster()->MoveFall();

        // Katrana dead: she brings him back when she returns (her JustAppeared). While she lives he returns by himself,
        // 60 s corpse + 60 s spawn time, or at once when she is pulled
        if (!me->FindNearestCreature(NPC_KATRANA, MalicionPairRange) && me->FindNearestCreature(NPC_KATRANA, MalicionPairRange, false))
            me->SetRespawnTime(MALICION_WAIT_FOR_KATRANA);
    }

    void UpdateAI(uint32 diff) override
    {
        // An attacker who left is let go; the others stay in combat with him until the scene ends
        if (_combatTimer <= diff)
        {
            _combatTimer = MALICION_COMBAT_CHECK_TIME;
            if (me->IsInCombat())
                me->GetCombatManager().EndCombatBeyondRange(MalicionCombatRange);
        }
        else
            _combatTimer -= diff;

        switch (_state)
        {
            case STATE_GROUND:
                if (me->IsInEvadeMode())
                    return;

                // Either pull starts both: hit himself, he sends Katrana at whoever did it, and her fight lifts him off
                if (me->IsInCombat())
                {
                    if (Creature* katrana = me->FindNearestCreature(NPC_KATRANA, MalicionSignalRange))
                    {
                        if (!katrana->IsInCombat() && !katrana->IsInEvadeMode() && katrana->IsAIEnabled)
                            if (Unit* puller = me->GetCombatManager().GetAnyTarget())
                                if (katrana->IsValidAttackTarget(puller))
                                    katrana->AI()->AttackStart(puller);

                        if (katrana->IsInCombat())
                            _liftOff = true;
                    }
                }

                if (_liftOff)
                    LiftOff();
                return;
            case STATE_WATCH:
                _signalTime += diff;
                if (_signalTime >= MALICION_SIGNAL_TIME_LIMIT)
                {
                    // Katrana is gone, dead out of reach or silent: nothing to watch
                    StandDown();
                    return;
                }

                // Knocked or pulled off his way, or the flight replaced: back to the watch point
                if (me->GetExactDist(&MalicionWatchPos) > 2.0f && me->GetMotionMaster()->GetCurrentMovementGeneratorType() != POINT_MOTION_TYPE)
                    me->GetMotionMaster()->MovePoint(POINT_MALICION_WATCH, MalicionWatchPos, false);

                if (_flameTimer <= diff)
                {
                    _flameTimer = urand(9000, 12000);
                    if (Player* target = SelectPlayer(me, 40.0f))
                        me->CastSpell(target, SPELL_FLAME_BURST_TRIGGER, true);
                }
                else
                    _flameTimer -= diff;
                return;
            default:
                break;
        }

        // The grab
        _stepTime += diff;
        _grabTime += diff;
        if (_grabTime >= MALICION_GRAB_TIME_LIMIT)
        {
            // Kalecgos did not kill him
            StandDown();
            return;
        }

        switch (_state)
        {
            case STATE_SWOOP:
                if (_stepTime >= 1000)
                    Seize();
                break;
            case STATE_CARRY:
                if (_stepTime >= 15000)     // the point was not reported
                    Speak();
                break;
            case STATE_SPEAK:
                if (_stepTime >= 2000)
                {
                    me->SummonCreature(NPC_KALECGOS, KalecgosSummonPos, TEMPSUMMON_MANUAL_DESPAWN);
                    SetState(STATE_AWAIT_KALECGOS);
                }
                break;
            default:
                break;
        }
    }

private:
    enum MalicionState
    {
        STATE_GROUND,           // at his spawn
        STATE_WATCH,            // over the altar while Katrana fights
        STATE_SWOOP,            // down on the captive
        STATE_CARRY,            // with him to the carry point
        STATE_SPEAK,            // his line
        STATE_AWAIT_KALECGOS    // until the breath
    };

    void SetState(MalicionState state)
    {
        _state = state;
        _stepTime = 0;
    }

    void RemoveFlames()
    {
        me->RemoveDynObject(SPELL_FLAME_BURST_AREA);
        me->RemoveDynObject(SPELL_FLAME_BURST_FIRE);
    }

    void TakeOff()
    {
        _liftOff = false;
        me->AttackStop();
        me->SetReactState(REACT_PASSIVE);
        me->SetByteFlag(UNIT_FIELD_BYTES_1, UNIT_BYTES_1_OFFSET_ANIM_TIER, MALICION_ANIM_TIER_HOVER);
        me->HandleEmoteStateCommand(0);
        me->SetWalk(false);
    }

    void LiftOff()
    {
        SetState(STATE_WATCH);
        _flameTimer = urand(5000, 7000);
        _signalTime = 0;
        TakeOff();
        me->GetMotionMaster()->MovePoint(POINT_MALICION_WATCH, MalicionWatchPos, false);
    }

    // Home, landed, the scene ready again
    void StandDown()
    {
        if (Vehicle* kit = me->GetVehicleKit())
            kit->RemoveAllPassengers();

        // No patch burns on after the scene
        RemoveFlames();
        me->SetHomePosition(_homePos);
        _standingDown = true;
        ScriptedAI::EnterEvadeMode(EVADE_REASON_NO_HOSTILES);
        _standingDown = false;
    }

    void StartGrab()
    {
        SetState(STATE_SWOOP);
        _grabTime = 0;
        TakeOff();

        // "Whoever is closest to her" (Wowhead 2013-06-02 [+5]); chosen once
        Creature* katrana = me->FindNearestCreature(NPC_KATRANA, MalicionSignalRange, false);
        Player* captive = SelectPlayer(katrana ? static_cast<WorldObject*>(katrana) : me, 60.0f);
        if (!captive)
            return;

        _captiveGUID = captive->GetGUID();
        me->GetMotionMaster()->MovePoint(POINT_MALICION_SWOOP, captive->GetPositionX(), captive->GetPositionY(), captive->GetPositionZ() + 3.0f, false);
    }

    void Seize()
    {
        Player* captive = ObjectAccessor::GetPlayer(*me, _captiveGUID);
        if (!captive || !captive->IsAlive() || captive->GetExactDist(me) > 60.0f)
        {
            // Dead or gone in that second: the next one
            captive = SelectPlayer(me, 60.0f);
            _captiveGUID = captive ? captive->GetGUID() : ObjectGuid::Empty;
        }

        // Triggered: not refused to a mounted, shapeshifted or casting player
        if (captive)
            captive->CastSpell(me, SPELL_RIDE_VEHICLE, true);

        SetState(STATE_CARRY);
        me->GetMotionMaster()->MovePoint(POINT_MALICION_CARRY, MalicionCarryPos, false);
    }

    void Speak()
    {
        SetState(STATE_SPEAK);
        Player* captive = ObjectAccessor::GetPlayer(*me, _captiveGUID);
        if (captive)
            me->SetFacingToObject(captive);
        Talk(SAY_MALICION_CAPTIVE, captive);
    }

    // The living player closest to the reference point, no further than range from Malicion
    Player* SelectPlayer(WorldObject* reference, float range) const
    {
        Player* best = nullptr;
        float bestDist = 0.0f;
        Map::PlayerList const& players = me->GetMap()->GetPlayers();
        for (Map::PlayerList::const_iterator itr = players.begin(); itr != players.end(); ++itr)
        {
            Player* player = itr->GetSource();
            if (!player || !player->IsInWorld() || !player->IsAlive() || player->IsGameMaster() || !player->InSamePhase(me))
                continue;

            if (player->GetExactDist(me) > range)
                continue;

            float dist = player->GetExactDist(reference);
            if (!best || dist < bestDist)
            {
                best = player;
                bestDist = dist;
            }
        }

        return best;
    }

    Position _homePos;
    ObjectGuid _captiveGUID;
    MalicionState _state = STATE_GROUND;
    uint32 _stepTime = 0;
    uint32 _grabTime = 0;
    uint32 _flameTimer = 0;
    uint32 _signalTime = 0;
    uint32 _combatTimer = MALICION_COMBAT_CHECK_TIME;
    bool _liftOff = false;          // asked to lift off: done from UpdateAI
    bool _standingDown = false;
};

} // namespace

void AddSC_azshara_c4()
{
    new creature_script<npc_azshara_malicion>("npc_azshara_malicion");
    new creature_script<npc_azshara_twilight_lord_katrana>("npc_azshara_twilight_lord_katrana");
    new creature_script<npc_azshara_tower_seat>("npc_azshara_tower_seat");
    new creature_script<npc_azshara_slinky_sharpshiv>("npc_azshara_slinky_sharpshiv");
    new player_azshara_tower_login();
}

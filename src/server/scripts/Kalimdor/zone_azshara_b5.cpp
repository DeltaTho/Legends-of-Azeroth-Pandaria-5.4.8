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

// Azshara, Secret Lab: Raptor Raptor Rocket (14422).
//
// The design is in the 5.4.8 spell data:
//   Specimen Cage 196486 (goober, usable while 14422 is incomplete) casts 68796 on its opener
//   -> the opener casts 68801 "Raptor Cage: Cue from Player" (dummy on one Experimental Raptor 36509 within 10 yd)
//      68801 takes one target at random (MaxAffectedTargets 1) and cages stand 13 yd apart, so the cue could go to
//      the neighbour's raptor: here the opened cage itself tells its own raptor who opened it (go_azshara_specimen_cage)
//   -> the caged raptor casts 69707 "Unleash the Raptor" on him
//   -> he casts 69704 "Babysitting Raptors" on himself: vehicle kit 523 (five seats), one stack per raptor, and a
//      Nine's Baby Raptor 36984 summoned where the caged raptor stood. The baby boards the player.
//   69704 is interrupted by mounting, entering a vehicle, stealth / invisibility / immunity and a map change (not
//   by a teleport on the same map: this core never raises that interrupt); the babies then drop off and run away.
//   The Velocistar 36527 casts 68822 "Cue from Rocket to Player" on a carrier
//   -> he casts 68823 "Cue from Player to Raptors"
//   -> each baby casts 68836 "Cancel Player Vehicle Aura" on him (kill credit 36534 + script effect: one stack off)
//      and leaves for the rocket.
// Ours (no source): radii, timings, the walk point and the flight of the launch scene.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "Vehicle.h"
#include "Player.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "ObjectAccessor.h"
#include "MoveSplineInit.h"
#pragma execution_character_set("UTF-8")

enum RaptorRaptorRocket
{
    QUEST_RAPTOR_RAPTOR_ROCKET          = 14422,

    NPC_SUBJECT_NINE                    = 36500,
    NPC_EXPERIMENTAL_RAPTOR             = 36509,
    NPC_THE_VELOCISTAR                  = 36527,
    NPC_NINES_BABY_RAPTOR               = 36984,

    QUEST_NINES_PLAN                    = 14408,
    GO_SECRET_LAB_ARCHIVES              = 196475,
    SPELL_SEE_BUZZER_SPARKLES           = 96302,
    DATA_ARCHIVES_OPEN                  = 1,

    SPELL_SELF_STUN_FOREVER             = 31539,
    SPELL_ROCKET_BLAST                  = 66110,
    SPELL_CUE_FROM_ROCKET_TO_PLAYER     = 68822,
    SPELL_CUE_FROM_PLAYER_TO_RAPTORS    = 68823,
    SPELL_CANCEL_PLAYER_VEHICLE_AURA    = 68836,
    SPELL_BABYSITTING_RAPTORS           = 69704,
    SPELL_UNLEASH_THE_RAPTOR            = 69707,

    MAX_BABY_RAPTORS                    = 5,        // 69704 stacks to 5, vehicle 523 has five seats

    RAPTOR_BACK_AFTER_OPENING           = 118,      // s; the cage closes again after 120
    ROCKET_BACK_AFTER_LEAVING           = 20,       // s after the rocket left the sky
    NINE_BACK_AFTER_BOARDING            = 40,       // s after she hopped in

    DATA_RAPTOR_RELEASED                = 1,
    ACTION_BABY_DELIVER                 = 1,
    ACTION_ROCKET_LAUNCH                = 1,

    SAY_NINE_PROGENY                    = 0,
    SAY_NINE_FAREWELL                   = 1,
    SAY_NINE_CANDLE                     = 2,
};

// The parked rocket (spawn 243938) and the spot beside it where Nine stops.
static Position const velocistarPos  = { 2595.4f,  -5704.25f, 111.057f, 0.0f };
static Position const nineAtRocketPos = { 2592.95f, -5703.73f, 110.9f,   0.0f };

static uint32 CarriedRaptors(Unit const* unit)
{
    if (Aura const* aura = unit->GetAura(SPELL_BABYSITTING_RAPTORS))
        return aura->GetStackAmount();
    return 0;
}

// Experimental Raptor 36509: sits in its Specimen Cage until the opener's cue arrives.
struct npc_azshara_experimental_raptor : public ScriptedAI
{
    npc_azshara_experimental_raptor(Creature* creature) : ScriptedAI(creature) { }

    bool released = false;
    uint32 sinceOpened = 0;     // ms since the cage was opened
    uint32 leaveAfter = 0;      // ms after the opening at which the raptor is gone

    void Reset() override
    {
        released = false;
        sinceOpened = 0;
        leaveAfter = 0;
        me->SetVisible(true);
        me->SetReactState(REACT_PASSIVE);
    }

    uint32 GetData(uint32 type) const override
    {
        return type == DATA_RAPTOR_RELEASED && released ? 1 : 0;
    }

    // From its cage (go_azshara_specimen_cage): this player has opened it.
    void SetGUID(ObjectGuid guid, int32 /*type*/) override
    {
        if (released)
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, guid);
        if (!player || !player->IsAlive())
            return;

        released = true;
        sinceOpened = 0;

        // A sixth raptor finds no room and runs away.
        if (CarriedRaptors(player) >= MAX_BABY_RAPTORS)
        {
            me->SetWalk(false);
            me->GetMotionMaster()->MovePoint(0, me->GetNearPosition(10.0f, frand(0.0f, float(2 * M_PI))));
            leaveAfter = 2500;
            return;
        }

        // Mounting drops the raptors, so nobody carries them mounted: the raptor in the face takes the rider off
        // his mount (ours). Dismounting later would also remove the vehicle kit under the aura (Unit::Dismount).
        if (player->IsMounted())
        {
            player->Dismount();
            player->RemoveAurasByType(SPELL_AURA_MOUNTED);
        }

        // 69704 summons the baby where this raptor stands (the cast chain runs at once); the baby takes its place.
        me->CastSpell(player, SPELL_UNLEASH_THE_RAPTOR, true);
        me->SetVisible(false);
        leaveAfter = 1000;
    }

    void UpdateAI(uint32 diff) override
    {
        if (!leaveAfter)
            return;

        sinceOpened += diff;
        if (sinceOpened < leaveAfter)
            return;

        // Back in the cage 118 s after the opening, two seconds before the cage closes again (auto-close 120 s).
        // The spawn's own time cannot give that: a despawned living creature returns after spawntimesecs plus the
        // corpse time (Creature::setDeathState).
        uint32 back = RAPTOR_BACK_AFTER_OPENING - std::min<uint32>(sinceOpened / IN_MILLISECONDS, RAPTOR_BACK_AFTER_OPENING - 1);
        leaveAfter = 0;
        me->DespawnOrUnsummon();
        me->SetRespawnTime(back);
        me->SaveRespawnTime();
    }
};

// Specimen Cage 196486: tells its own raptor who opened it, and does not stay open on nothing.
struct go_azshara_specimen_cage : public GameObjectAI
{
    go_azshara_specimen_cage(GameObject* go) : GameObjectAI(go) { }

    bool closeAgain = false;

    void OnStateChanged(uint32 state, Unit* unit) override
    {
        if (state != GO_ACTIVATED || !unit || !unit->IsPlayer())
            return;

        std::list<Creature*> raptors;
        me->GetCreatureListWithEntryInGrid(raptors, NPC_EXPERIMENTAL_RAPTOR, 4.0f);
        for (Creature* raptor : raptors)
        {
            if (!raptor->IsAlive() || !raptor->IsAIEnabled || raptor->AI()->GetData(DATA_RAPTOR_RELEASED))
                continue;

            raptor->AI()->SetGUID(unit->GetGUID(), 0);
            if (raptor->AI()->GetData(DATA_RAPTOR_RELEASED))
                return;
        }

        // Nobody home: close on the next update (GameObject::Use is still setting this opening up).
        closeAgain = true;
    }

    void UpdateAI(uint32 /*diff*/) override
    {
        if (!closeAgain)
            return;

        closeAgain = false;
        if (me->getLootState() == GO_ACTIVATED)
        {
            // as the goober's own auto-close does
            me->RemoveFlag(GAMEOBJECT_FIELD_FLAGS, GO_FLAG_IN_USE);
            me->SetLootState(GO_JUST_DEACTIVATED);
        }
    }
};

// Secret Lab Archives 196475 (Nine's Plan): the director and the Emergency Hatch Release open it through SetData.
// SmartAI's own "activate" sets the door ready first and so shuts a door that is still open.
struct go_azshara_secret_lab_archives : public GameObjectAI
{
    go_azshara_secret_lab_archives(GameObject* go) : GameObjectAI(go) { }

    bool wasOpen = false;

    void SetData(uint32 type, uint32 /*value*/) override
    {
        if (type == DATA_ARCHIVES_OPEN && me->getLootState() == GO_READY)
            me->UseDoorOrButton();
    }

    void UpdateAI(uint32 /*diff*/) override
    {
        bool open = me->getLootState() == GO_ACTIVATED;
        if (wasOpen && !open)
        {
            // The ring took the buzzer's sparkles away (68752 removes 96302); once the door has shut they mark the
            // buzzer again for whoever still needs the plans.
            std::list<Player*> players;
            me->GetPlayerListInGrid(players, 40.0f);
            for (Player* player : players)
                if (player->IsAlive() && player->GetQuestStatus(QUEST_NINES_PLAN) == QUEST_STATUS_INCOMPLETE &&
                    !player->HasAura(SPELL_SEE_BUZZER_SPARKLES))
                    player->CastSpell(player, SPELL_SEE_BUZZER_SPARKLES, true);
        }
        wasOpen = open;
    }
};

// Nine's Baby Raptor 36984: summoned by 69704 for one player, rides him until delivered or dropped.
struct npc_azshara_nines_baby_raptor : public ScriptedAI
{
    npc_azshara_nines_baby_raptor(Creature* creature) : ScriptedAI(creature) { }

    enum State
    {
        STATE_NONE,
        STATE_BOARDING,     // summoned, about to jump on the owner
        STATE_SEATING,      // ride aura cast, waiting for the seat
        STATE_RIDING,
        STATE_DONE,         // delivered or running off
    };

    ObjectGuid ownerGUID;
    State state = STATE_NONE;
    uint32 timer = 0;
    Position ownerPos;      // where the owner was at the last update while riding
    bool hasOwnerPos = false;

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void IsSummonedBy(Unit* summoner) override
    {
        if (!summoner || !summoner->IsPlayer())
        {
            me->DespawnOrUnsummon(1);
            return;
        }

        ownerGUID = summoner->GetGUID();
        state = STATE_BOARDING;
        timer = 400;
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_BABY_DELIVER || state != STATE_RIDING)
            return;

        state = STATE_DONE;

        // Credit and one stack off; the last stack takes the aura and the kit away, which unseats every baby.
        if (Player* owner = ObjectAccessor::GetPlayer(*me, ownerGUID))
            me->CastSpell(owner, SPELL_CANCEL_PLAYER_VEHICLE_AURA, true);

        me->ExitVehicle();
        me->GetMotionMaster()->MoveJump(velocistarPos, 20.0f, 10.0f);
        me->DespawnOrUnsummon(1500);
    }

    // The baby is not on its owner (any more) and was not delivered: it runs away.
    void RunOff()
    {
        state = STATE_DONE;
        me->ExitVehicle();
        me->SetWalk(false);
        me->GetMotionMaster()->MovePoint(0, me->GetNearPosition(12.0f, frand(0.0f, float(2 * M_PI))));
        me->DespawnOrUnsummon(3000);
    }

    void UpdateAI(uint32 diff) override
    {
        if (state == STATE_NONE || state == STATE_DONE)
            return;

        Player* owner = ObjectAccessor::GetPlayer(*me, ownerGUID);
        if (!owner)
        {
            state = STATE_DONE;
            me->DespawnOrUnsummon(1);
            return;
        }

        // The kit marks its owner as a player vehicle whenever a seat is free, and a group member could then click
        // himself onto the carrier's face (WorldSession::HandleEnterPlayerVehicle): the seats are the raptors'.
        owner->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_PLAYER_VEHICLE);

        switch (state)
        {
            case STATE_BOARDING:
                if (timer > diff)
                {
                    timer -= diff;
                    break;
                }

                if (!owner->IsAlive() || !owner->HasAura(SPELL_BABYSITTING_RAPTORS) || !owner->GetVehicleKit() ||
                    !owner->GetVehicleKit()->GetAvailableSeatCount())
                {
                    // one stack was added for this baby
                    owner->RemoveAuraFromStack(SPELL_BABYSITTING_RAPTORS);
                    RunOff();
                    break;
                }

                me->EnterVehicle(owner);
                state = STATE_SEATING;
                timer = 2000;
                break;
            case STATE_SEATING:
                if (me->GetVehicle())
                {
                    state = STATE_RIDING;
                    break;
                }

                if (timer > diff)
                {
                    timer -= diff;
                    break;
                }

                owner->RemoveAuraFromStack(SPELL_BABYSITTING_RAPTORS);
                RunOff();
                break;
            case STATE_RIDING:
                if (me->GetVehicle())
                {
                    // The raptors go with the quest: handed in or abandoned, they leave. And with a teleport: 69704
                    // has the interrupt for it (0x400000), which this core raises only on a map change; a hearth or
                    // a portal on the same map shows as a jump no run, fall or flight path makes in one update.
                    QuestStatus status = owner->GetQuestStatus(QUEST_RAPTOR_RAPTOR_ROCKET);
                    bool teleported = hasOwnerPos && owner->GetExactDist(&ownerPos) > 80.0f;
                    ownerPos = owner->GetPosition();
                    hasOwnerPos = true;
                    if (teleported || (status != QUEST_STATUS_INCOMPLETE && status != QUEST_STATUS_COMPLETE))
                    {
                        owner->RemoveAurasDueToSpell(SPELL_BABYSITTING_RAPTORS);
                        RunOff();
                        break;
                    }

                    // belt for the click above: a player who got onto the kit all the same is set down
                    if (Vehicle* kit = owner->GetVehicleKit())
                    {
                        std::vector<Player*> riders;
                        for (SeatMap::const_iterator itr = kit->Seats.begin(); itr != kit->Seats.end(); ++itr)
                            if (itr->second.Passenger.Guid.IsPlayer())
                                if (Player* rider = ObjectAccessor::GetPlayer(*me, itr->second.Passenger.Guid))
                                    riders.push_back(rider);

                        for (Player* rider : riders)
                            rider->ExitVehicle();
                    }
                    break;
                }

                // Unseated without a delivery: the aura went (mount, vehicle, stealth, teleport, death, clicked
                // off) or the kit went from under it. No baby stays behind on a stack.
                owner->RemoveAurasDueToSpell(SPELL_BABYSITTING_RAPTORS);
                RunOff();
                break;
            default:
                break;
        }
    }
};

// The Velocistar 36527: the parked rocket beside Subject Nine. Stunned (Self Stun Forever), so it gets no
// MoveInLineOfSight (UNIT_STATE_SIGHTLESS): it looks for carriers on a timer.
struct npc_azshara_velocistar : public ScriptedAI
{
    npc_azshara_velocistar(Creature* creature) : ScriptedAI(creature) { }

    TaskScheduler scheduler;
    bool launched = false;
    uint32 checkTimer = 1000;

    void Reset() override
    {
        scheduler.CancelAll();
        launched = false;
        checkTimer = 1000;
        me->SetReactState(REACT_PASSIVE);
        me->RemoveAurasDueToSpell(SPELL_ROCKET_BLAST);
        me->SetCanFly(false);
        me->SetDisableGravity(false);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_ROCKET_LAUNCH || launched)
            return;

        launched = true;
        me->RemoveAurasDueToSpell(SPELL_SELF_STUN_FOREVER);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_STUNNED);
        me->CastSpell(me, SPELL_ROCKET_BLAST, true);

        scheduler.Schedule(Milliseconds(1500), [this](TaskContext /*context*/)
        {
            me->SetCanFly(true);
            me->SetDisableGravity(true);

            Movement::MoveSplineInit init(me);
            init.MoveTo(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ() + 150.0f, false);
            init.SetFly();
            init.SetVelocity(18.0f);
            init.Launch();

            scheduler.Schedule(Milliseconds(8500), [this](TaskContext /*context*/)
            {
                // the spawn's own time would add the 60 s corpse time
                me->DespawnOrUnsummon();
                me->SetRespawnTime(ROCKET_BACK_AFTER_LEAVING);
                me->SaveRespawnTime();      // the time saved at the despawn was the spawn's long one
            });
        });
    }

    void UpdateAI(uint32 diff) override
    {
        scheduler.Update(diff);

        if (launched)
            return;

        if (checkTimer > diff)
        {
            checkTimer -= diff;
            return;
        }
        checkTimer = 1000;

        // At the rocket or at Subject Nine beside it (12 yd apart): the hand-over happens where she greets them.
        Creature* nine = me->FindNearestCreature(NPC_SUBJECT_NINE, 30.0f);
        std::list<Player*> players;
        me->GetPlayerListInGrid(players, 25.0f);
        for (Player* player : players)
        {
            if (!player->IsAlive() || !player->HasAura(SPELL_BABYSITTING_RAPTORS))
                continue;

            if (!me->IsWithinDist(player, 10.0f) && !(nine && nine->IsWithinDist(player, 10.0f)))
                continue;

            // Only for a player on the quest (the babies leave a player who handed it in or abandoned it).
            QuestStatus status = player->GetQuestStatus(QUEST_RAPTOR_RAPTOR_ROCKET);
            if (status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE)
                me->CastSpell(player, SPELL_CUE_FROM_ROCKET_TO_PLAYER, true);
        }
    }
};

// Subject Nine 36500: greets her progeny, and leaves on the rocket once Raptor Raptor Rocket is handed in.
struct npc_azshara_subject_nine : public ScriptedAI
{
    npc_azshara_subject_nine(Creature* creature) : ScriptedAI(creature) { }

    TaskScheduler scheduler;
    bool leaving = false;
    uint32 progenyCooldown = 0;

    void Reset() override
    {
        scheduler.CancelAll();
        leaving = false;
        progenyCooldown = 0;
        // also after an evade in the middle of her leaving
        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, me->GetCreatureTemplate()->npcflag);
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (!leaving && !progenyCooldown && who->IsPlayer() && who->IsAlive() &&
            who->HasAura(SPELL_BABYSITTING_RAPTORS) && me->IsWithinDistInMap(who, 15.0f))
        {
            Talk(SAY_NINE_PROGENY, who);
            progenyCooldown = 30000;
        }

        ScriptedAI::MoveInLineOfSight(who);
    }

    void OnQuestReward(Player* player, Quest const* quest, uint32 /*opt*/) override
    {
        if (quest->GetQuestId() != QUEST_RAPTOR_RAPTOR_ROCKET || leaving)
            return;

        leaving = true;
        Talk(SAY_NINE_FAREWELL, player);

        // She stays a quest giver and ender until she hops in: others can still hand in while she walks.
        scheduler.Schedule(Seconds(4), [this](TaskContext /*context*/)
        {
            me->SetWalk(true);
            me->GetMotionMaster()->MovePoint(1, nineAtRocketPos);
        });

        scheduler.Schedule(Milliseconds(9500), [this](TaskContext /*context*/)
        {
            if (Creature* rocket = me->FindNearestCreature(NPC_THE_VELOCISTAR, 40.0f))
                me->SetFacingToObject(rocket);
            Talk(SAY_NINE_CANDLE);
        });

        scheduler.Schedule(Milliseconds(11500), [this](TaskContext /*context*/)
        {
            me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, 0);
            me->GetMotionMaster()->MoveJump(velocistarPos, 10.0f, 8.0f);
        });

        scheduler.Schedule(Milliseconds(12500), [this](TaskContext /*context*/)
        {
            if (Creature* rocket = me->FindNearestCreature(NPC_THE_VELOCISTAR, 40.0f))
                rocket->AI()->DoAction(ACTION_ROCKET_LAUNCH);
            // back at her spot with her flags; the spawn's own time would add the 60 s corpse time
            me->DespawnOrUnsummon();
            me->SetRespawnTime(NINE_BACK_AFTER_BOARDING);
            me->SaveRespawnTime();          // the time saved at the despawn was the spawn's long one
        });
    }

    void UpdateAI(uint32 diff) override
    {
        scheduler.Update(diff);

        if (progenyCooldown)
            progenyCooldown = progenyCooldown > diff ? progenyCooldown - diff : 0;

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }
};

// Babysitting Raptors 69704: only for a raptor that has just been let out, and the baby appears where that raptor is.
class spell_azshara_babysitting_raptors : public SpellScript
{
    PrepareSpellScript(spell_azshara_babysitting_raptors);

    Creature* FindReleasedRaptor()
    {
        Unit* caster = GetCaster();
        std::list<Creature*> raptors;
        caster->GetCreatureListWithEntryInGrid(raptors, NPC_EXPERIMENTAL_RAPTOR, 13.0f);

        Creature* nearest = nullptr;
        float nearestDist = 0.0f;
        for (Creature* raptor : raptors)
        {
            if (!raptor->IsAlive() || !raptor->IsAIEnabled || !raptor->AI()->GetData(DATA_RAPTOR_RELEASED))
                continue;

            float dist = caster->GetExactDist(raptor);
            if (!nearest || dist < nearestDist)
            {
                nearest = raptor;
                nearestDist = dist;
            }
        }

        return nearest;
    }

    SpellCastResult CheckCast()
    {
        // Without one the summon has no destination; a sixth stack has no seat.
        if (CarriedRaptors(GetCaster()) >= MAX_BABY_RAPTORS || !FindReleasedRaptor())
            return SPELL_FAILED_BAD_TARGETS;

        return SPELL_CAST_OK;
    }

    void SelectRaptor(WorldObject*& target)
    {
        if (Creature* raptor = FindReleasedRaptor())
            target = raptor;
    }

    void HandleAfterCast()
    {
        // the new kit has free seats and flags the player as a vehicle others may board: see the baby's UpdateAI
        GetCaster()->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_PLAYER_VEHICLE);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_azshara_babysitting_raptors::CheckCast);
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_azshara_babysitting_raptors::SelectRaptor, EFFECT_1, TARGET_DEST_NEARBY_ENTRY);
        AfterCast += SpellCastFn(spell_azshara_babysitting_raptors::HandleAfterCast);
    }
};

// Cue from Player to Raptors 68823: its target type (105) is not implemented; the raptors are the caster's passengers.
class spell_azshara_cue_from_player_to_raptors : public SpellScript
{
    PrepareSpellScript(spell_azshara_cue_from_player_to_raptors);

    void HandleAfterCast()
    {
        Vehicle* kit = GetCaster()->GetVehicleKit();
        if (!kit)
            return;

        // collect first: the last delivery removes the kit
        std::vector<Creature*> babies;
        for (SeatMap::const_iterator itr = kit->Seats.begin(); itr != kit->Seats.end(); ++itr)
            if (Creature* passenger = ObjectAccessor::GetCreature(*GetCaster(), itr->second.Passenger.Guid))
                if (passenger->GetEntry() == NPC_NINES_BABY_RAPTOR && passenger->IsAIEnabled)
                    babies.push_back(passenger);

        for (Creature* baby : babies)
            baby->AI()->DoAction(ACTION_BABY_DELIVER);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_azshara_cue_from_player_to_raptors::HandleAfterCast);
    }
};

// Cancel Player Vehicle Aura 68836: effect 0 credits 36534, effect 1 takes one raptor's stack off the player.
class spell_azshara_cancel_player_vehicle_aura : public SpellScript
{
    PrepareSpellScript(spell_azshara_cancel_player_vehicle_aura);

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        if (Unit* target = GetHitUnit())
            target->RemoveAuraFromStack(SPELL_BABYSITTING_RAPTORS);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_azshara_cancel_player_vehicle_aura::HandleScript, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

void AddSC_azshara_b5()
{
    new creature_script<npc_azshara_experimental_raptor>("npc_azshara_experimental_raptor");
    new creature_script<npc_azshara_nines_baby_raptor>("npc_azshara_nines_baby_raptor");
    new creature_script<npc_azshara_velocistar>("npc_azshara_velocistar");
    new creature_script<npc_azshara_subject_nine>("npc_azshara_subject_nine");
    RegisterGameObjectAI(go_azshara_specimen_cage);
    RegisterGameObjectAI(go_azshara_secret_lab_archives);
    new spell_script<spell_azshara_babysitting_raptors>("spell_azshara_babysitting_raptors");
    new spell_script<spell_azshara_cue_from_player_to_raptors>("spell_azshara_cue_from_player_to_raptors");
    new spell_script<spell_azshara_cancel_player_vehicle_aura>("spell_azshara_cancel_player_vehicle_aura");
}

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
 * Stonetalon Mountains (Horde): the vehicles of Krom'gar Fortress.
 *
 *   26028 Mr. D's Wild Ride               Large Daddy 41954 (the player drives it), companion Clarissa 41984, Magnetic Pull / Toss
 *   26058 In Defense of Krom'gar Fortress  the Goblin Heavy Guns 41895, the gnome pilots who parachute from a downed plane
 *
 * Research: internal notes B.md (26028 event brief) and C.md (26058, event C-1), plan.md "S2"; this
 * coder's report is internal notes S2.md (state walks and what is ours). Neither TDB nor TCPP scripts
 * any of this. The spells, vehicle seats and broadcast texts are 5.4.8 data; timings, chances and the parachute descent are
 * ours and kept in the constants below.
 *
 * Vehicle pattern as proven in zone_ashenvale_vehicles.cpp: a seat with VEHICLE_SEAT_FLAG_CAN_CONTROL charms the vehicle,
 * so OnCharmed is overridden (CreatureAI::OnCharmed would switch this AI off; VehicleAIBase::OnCharmed would dismiss a static
 * gun after its first use and take its spellclick flag away).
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
#include "Map.h"
#include "ObjectMgr.h"
#include <algorithm>

enum StonetalonFortress
{
    // 26028 Mr. D's Wild Ride
    QUEST_MR_DS_WILD_RIDE           = 26028,
    NPC_LARGE_DADDY                 = 41954,   // VehicleId 847: seat 0 (7937) driver, seats 1-5 (7938-7942) the crusher arm
    NPC_CLARISSA_COMPANION          = 41984,   // summoned by 78257 effect 2 (SummonProperties 2946: personal minipet)
    NPC_GNOME_ENGINEER              = 35334,
    SPELL_CONTROL_LARGE_DADDY       = 78257,   // CONTROL_VEHICLE on the robot, DUMMY on the rider (effect 1), summons Clarissa
    SPELL_MAGNETIC_PULL_RIDE        = 76847,   // CONTROL_VEHICLE: the engineer boards a free arm seat
    SPELL_MAGNETIC_PULL_STUN        = 76848,
    SPELL_MAGNETIC_TOSS_KNOCK_BACK  = 76872,   // KNOCK_BACK on self, 10 yd/s out, 20 yd/s up
    TEXT_CLARISSA_HELLO             = 0,       // BT 41770
    TEXT_CLARISSA_HINT              = 1,       // BT 41771 "... launch 'em to their death! YAY!"
    TEXT_CLARISSA_CHEER             = 2,       // BT 41772-41777
    ACTION_CHEER                    = 1,

    // 26058 In Defense of Krom'gar Fortress
    QUEST_DEFENSE_OF_KROMGAR        = 26058,
    NPC_GNOME_WING_COMMANDER        = 42017,
    SPELL_PARACHUTE                 = 79404,   // FEATHER_FALL + DUMMY on self (ours: no source names the pilots' parachute)
    ACTION_PARACHUTE                = 2,
    POINT_LANDED                    = 1,
};

enum StonetalonFortressEvents
{
    EVENT_CHECK = 1,
    EVENT_HELLO,
    EVENT_HINT,
    EVENT_PARACHUTE_TIMEOUT,
};

static uint32 const ClarissaCheerChance     = 50;      // % per kill (ours)
static uint32 const ClarissaCheerCooldownMs = 5000;    // ours
static uint32 const TossKillDelayMs         = 2500;    // 76872 (10 yd/s out, 20 yd/s up) lands ~2.07 s after the 0.2 s start (ours)
static float  const ParachuteSpeedRate      = 0.35f;   // x 7 yd/s: ~2.5 yd/s down (ours)
static uint32 const ParachuteSlackMs        = 5000;    // timeout = fall time + this (ours)
static uint32 const ParachuteSummonMs       = 120000;  // the free pilot's summon duration, longer than any fall (ours)

static bool IsDrivenBy(Unit* vehicle, Player* player)
{
    return player && player->GetVehicleBase() == vehicle && player->GetTransSeat() == 0;
}

// ---------------------------------------------------------------------------------------------------------------------------
// 41954 Large Daddy (26028)
// What the player sees (sourced: wiki Notes, comments 2010-11-25 [+49], 2010-12-01 [+15], 2011-11-13 [+5]): on accepting the
// quest he is put into Large Daddy beside Clarissa's broken robot; the bar is 1 Incinerate, 2 Freezing Beam, 3 Magnetic Pull,
// 4 Magnetic Toss; the robot stays his until he leaves it (also after 5/5 and 20/20, to fight Cragjaw); leaving it sends it
// away (the core unsummons a player's vehicle on exit) together with Clarissa, and her option puts him back. Ours: the robot
// takes him out when the quest is abandoned or handed in, and the cheer chance / cooldown.
// ---------------------------------------------------------------------------------------------------------------------------
struct npc_stonetalon_large_daddy : public ScriptedAI
{
    npc_stonetalon_large_daddy(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (Player* player = summoner->ToPlayer())
            _playerGUID = player->GetGUID();
        _events.Reset();
        _events.ScheduleEvent(EVENT_CHECK, 2s);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    // Seat 7937 charms the robot: keep this AI
    void OnCharmed(bool apply) override
    {
        if (!apply)
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_PLAYER_CONTROLLED);
    }

    Player* GetOwnerPlayer() const { return ObjectAccessor::GetPlayer(*me, _playerGUID); }

    void PassengerBoarded(Unit* passenger, int8 seatId, bool apply) override
    {
        if (Player* player = passenger->ToPlayer())
        {
            // Off the driver's seat by any path (the exit button, death, a teleport, the robot going away): Control Large
            // Daddy's rider half goes with it, and with that Clarissa (spell_stonetalon_control_large_daddy)
            if (!apply && player->GetGUID() == _playerGUID)
                player->RemoveAurasDueToSpell(SPELL_CONTROL_LARGE_DADDY);
            return;
        }

        // An engineer on the crusher arm (Magnetic Pull): held there, stunned, until the toss or the robot goes
        if (Creature* gnome = passenger->ToCreature())
        {
            if (apply && seatId > 0)
            {
                gnome->AttackStop();
                gnome->SetReactState(REACT_PASSIVE);
                me->CastSpell(gnome, SPELL_MAGNETIC_PULL_STUN, true);
            }
            else if (!apply)
            {
                gnome->RemoveAurasDueToSpell(SPELL_MAGNETIC_PULL_STUN);
                gnome->RemoveAurasDueToSpell(SPELL_MAGNETIC_PULL_RIDE);   // effect 1's DUMMY on the engineer itself
                if (gnome->IsAlive() && !gnome->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE))
                    gnome->SetReactState(REACT_AGGRESSIVE);
            }
        }
    }

    void KilledUnit(Unit* /*victim*/) override
    {
        Player* player = GetOwnerPlayer();
        if (!player)
            return;
        std::list<Creature*> minions;
        player->GetAllMinionsByEntry(minions, NPC_CLARISSA_COMPANION);
        for (Creature* clarissa : minions)
            if (clarissa->IsAlive() && !clarissa->IsDestroyedObject() && clarissa->IsAIEnabled)
                clarissa->AI()->DoAction(ACTION_CHEER);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            if (eventId != EVENT_CHECK)
                continue;

            Player* player = GetOwnerPlayer();
            if (!player || !player->IsInWorld() || !IsDrivenBy(me, player))
            {
                // Never boarded, or left without the seat-exit hook (the core normally unsummons the robot on exit)
                if (player)
                    player->RemoveAurasDueToSpell(SPELL_CONTROL_LARGE_DADDY);
                me->DespawnOrUnsummon();
                return;
            }
            // Abandoned, or handed in (dossier B brief #7; the seat has no ALLOWS_INTERACTION, so this is a safety net)
            if (player->GetQuestStatus(QUEST_MR_DS_WILD_RIDE) == QUEST_STATUS_NONE || player->GetQuestRewardStatus(QUEST_MR_DS_WILD_RIDE))
            {
                player->ExitVehicle();
                return;
            }
            _events.ScheduleEvent(EVENT_CHECK, 1s);
        }
    }

private:
    EventMap _events;
    ObjectGuid _playerGUID;
};

// 41984 Clarissa, the companion of 26028 (personal; whispers to her owner only). Sourced texts (wiki Notes, comments
// 2010-11-28 [+35], 2010-11-26 [+75]): the greeting, the Magnetic Pull hint, a cheer on kills. Ours: 1 s / 11 s timing, the
// cheer chance and cooldown, and no quest flags on the companion (template npcflag 2 is a stray questender row of 25984).
struct npc_stonetalon_clarissa_companion : public ScriptedAI
{
    npc_stonetalon_clarissa_companion(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _ownerGUID = summoner->GetGUID();
        MakeHarmless();
        me->SetReactState(REACT_PASSIVE);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveFollow(summoner, PET_FOLLOW_DIST, me->GetFollowAngle());
        _events.Reset();
        _events.ScheduleEvent(EVENT_HELLO, 1s);
        _events.ScheduleEvent(EVENT_HINT, 11s);
        _lastCheer = 0;
    }

    // Level 1 and faction 1801, hostile to the gnomes, Pounders and Cragjaw she follows the robot into: nobody may fight
    // her (review W1), and she ends no quest (template npcflag 2 is a stray questender row of 25984). The minipet summon
    // code sets npcflags and battle-pet data again after IsSummonedBy when the player has a battle pet out (review M3),
    // hence the second pass on the first update.
    void MakeHarmless()
    {
        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_NONE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_PVP_ATTACKABLE);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }

    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        if (Player* owner = ObjectAccessor::GetPlayer(*me, _ownerGUID))
        {
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MoveFollow(owner, PET_FOLLOW_DIST, me->GetFollowAngle());
        }
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_CHEER)
            return;
        uint32 const now = getMSTime();
        if (_lastCheer && getMSTimeDiff(_lastCheer, now) < ClarissaCheerCooldownMs)
            return;
        if (!roll_chance_i(ClarissaCheerChance))
            return;
        _lastCheer = now;
        if (Player* owner = ObjectAccessor::GetPlayer(*me, _ownerGUID))
            Talk(TEXT_CLARISSA_CHEER, owner);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_madeHarmless)
        {
            _madeHarmless = true;
            MakeHarmless();
        }

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            Player* owner = ObjectAccessor::GetPlayer(*me, _ownerGUID);
            if (!owner)
                return;
            if (eventId == EVENT_HELLO)
                Talk(TEXT_CLARISSA_HELLO, owner);
            else if (eventId == EVENT_HINT)
                Talk(TEXT_CLARISSA_HINT, owner);
        }
    }

private:
    EventMap _events;
    ObjectGuid _ownerGUID;
    uint32 _lastCheer = 0;
    bool _madeHarmless = false;
};

// 78257 Control Large Daddy, effect 1 (DUMMY on the rider): when it goes (the seat is left by any path, the 15 min run out,
// it is cancelled), Clarissa goes too (dossier B claim 8: retail left her standing for an hour) and the rider is taken out.
// The aura is not saved at logout (SpellMgr marks every CONTROL_VEHICLE spell DONT_SAVE_AURA_TO_DB).
class spell_stonetalon_control_large_daddy : public AuraScript
{
    PrepareAuraScript(spell_stonetalon_control_large_daddy);

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        target->RemoveAllMinionsByEntry(NPC_CLARISSA_COMPANION);
        if (Unit* vehicle = target->GetVehicleBase())
            if (vehicle->GetEntry() == NPC_LARGE_DADDY)
                target->ExitVehicle();
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_stonetalon_control_large_daddy::AfterRemove, EFFECT_1, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 78180 Magnetic Pull (spell 3 of Large Daddy): SCRIPT_EFFECT bp 76847 on the Gnome Engineers in the 40 yd cone in front
// (conditions 13/3/78180). "Use your magnetic pull ... Once you've got 'em all sucked up, launch 'em" (BT 41771); "pulls the
// Gnome Engineers onto the crusher arm" (comment 2010-12-01 [+15]). Each engineer casts 76847 on the robot and boards the
// first free arm seat (seats 1-5 are CAN_ENTER_OR_EXIT); with all five taken the rest stay where they are.
class spell_stonetalon_magnetic_pull : public SpellScript
{
    PrepareSpellScript(spell_stonetalon_magnetic_pull);

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        Unit* robot = GetCaster();
        Creature* gnome = GetHitCreature();
        if (!robot || !gnome || !gnome->IsAlive() || gnome->GetEntry() != NPC_GNOME_ENGINEER || gnome->GetVehicle()
            || gnome->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE))
            return;
        Vehicle* kit = robot->GetVehicleKit();
        if (!kit || !kit->GetAvailableSeatCount())
            return;
        gnome->CastSpell(robot, SPELL_MAGNETIC_PULL_RIDE, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_stonetalon_magnetic_pull::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 78181 Magnetic Toss (spell 4 of Large Daddy): SCRIPT_EFFECT on self. Whatever hangs on the arm is thrown off "to their
// death" (BT 41771; comment 2010-12-01 [+15]): each engineer leaves the seat, is knocked away from the robot by its own 76872
// and dies once it has come down - killed by the robot, so the kill (and the quest credit) is the driver's. An engineer
// already marked is not grabbed again (NOT_SELECTABLE; a respawn resets the template flags).
class spell_stonetalon_magnetic_toss : public SpellScript
{
    PrepareSpellScript(spell_stonetalon_magnetic_toss);

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        Unit* robot = GetCaster();
        Vehicle* kit = robot ? robot->GetVehicleKit() : nullptr;
        if (!kit)
            return;

        ObjectGuid const robotGUID = robot->GetGUID();
        ObjectGuid const driverGUID = robot->GetCharmerOrOwnerGUID();
        for (int8 seat = 1; seat < MAX_VEHICLE_SEATS; ++seat)
        {
            Unit* passenger = kit->GetPassenger(seat);
            Creature* gnome = passenger ? passenger->ToCreature() : nullptr;
            if (!gnome || !gnome->IsAlive())
                continue;

            gnome->ExitVehicle();
            gnome->RemoveAurasDueToSpell(SPELL_MAGNETIC_PULL_STUN);
            gnome->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
            gnome->SetReactState(REACT_PASSIVE);
            gnome->AttackStop();

            // Face the robot so the knock back (pushed at the face) throws it away from the robot; not in the exit tick
            gnome->m_Events.AddLambdaEventAtOffset([gnome, robotGUID]()
            {
                if (!gnome->IsAlive())
                    return;
                if (Unit* robot = ObjectAccessor::GetUnit(*gnome, robotGUID))
                    gnome->SetOrientation(gnome->GetAngle(robot));
                gnome->CastSpell(gnome, SPELL_MAGNETIC_TOSS_KNOCK_BACK, true);
            }, 200);

            gnome->m_Events.AddLambdaEventAtOffset([gnome, robotGUID, driverGUID]()
            {
                if (!gnome->IsAlive())
                    return;
                gnome->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);   // the corpse stays lootable
                Unit* killer = ObjectAccessor::GetUnit(*gnome, robotGUID);
                if (!killer || !killer->IsAlive())
                    killer = ObjectAccessor::GetPlayer(*gnome, driverGUID);
                if (killer && killer->IsInMap(gnome))
                    killer->DealDamage(gnome, gnome->GetHealth(), nullptr, DIRECT_DAMAGE, SPELL_SCHOOL_MASK_NORMAL, nullptr, false);
                else
                    gnome->Kill(gnome);
            }, TossKillDelayMs);
        }
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_stonetalon_magnetic_toss::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// ---------------------------------------------------------------------------------------------------------------------------
// 41895 Goblin Heavy Gun (26058)
// What the player sees (sourced: quest text, comments 2011-01-27, 2012-04-19 [+13], 2012-02-25): he right-clicks a gun next to
// Bombgutz, is seated in it ("Control Goblin Heavy Gun") and fires Rocket Blast with 1, aiming with the mouse. Ours: 78286's two
// phase effects (mask 2 + phase 170, which would hide the fortress and every plane from the gunner and stay 10 min after he
// left the gun; dossier C walk) are not applied; the gun takes him out if 26058 leaves the log; the gun turns back to its
// spawn facing when left. It never fights and never despawns.
// ---------------------------------------------------------------------------------------------------------------------------
struct npc_stonetalon_goblin_heavy_gun : public ScriptedAI
{
    npc_stonetalon_goblin_heavy_gun(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }

    void OnCharmed(bool apply) override
    {
        if (!apply)
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_PLAYER_CONTROLLED);
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (!passenger->ToPlayer())
            return;
        if (apply)
        {
            _gunnerGUID = passenger->GetGUID();
            _events.ScheduleEvent(EVENT_CHECK, 1s);
        }
        else
        {
            _gunnerGUID.Clear();
            _events.Reset();
            me->SetFacingTo(me->GetHomePosition().GetOrientation());
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            if (eventId != EVENT_CHECK)
                continue;
            Player* gunner = ObjectAccessor::GetPlayer(*me, _gunnerGUID);
            if (!gunner || gunner->GetVehicleBase() != me)
                return;
            if (gunner->GetQuestStatus(QUEST_DEFENSE_OF_KROMGAR) == QUEST_STATUS_NONE)
            {
                gunner->ExitVehicle();
                return;
            }
            _events.ScheduleEvent(EVENT_CHECK, 1s);
        }
    }

private:
    EventMap _events;
    ObjectGuid _gunnerGUID;
};

// 78286 Control Goblin Heavy Gun (the guns' spellclick): effect 0 (PHASE on the caster) loses its target, so the clicker gets
// no aura of this spell at all; effect 1 (PHASE on the gun) is not applied. Effect 2 (CONTROL_VEHICLE) seats him as usual.
class spell_stonetalon_control_heavy_gun : public SpellScript
{
    PrepareSpellScript(spell_stonetalon_control_heavy_gun);

    void DropCaster(WorldObject*& target)
    {
        target = nullptr;
    }

    void Register() override
    {
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_stonetalon_control_heavy_gun::DropCaster, EFFECT_0, TARGET_UNIT_CASTER);
    }
};

class spell_stonetalon_control_heavy_gun_aura : public AuraScript
{
    PrepareAuraScript(spell_stonetalon_control_heavy_gun_aura);

    void PreventPhase(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        PreventDefaultAction();
    }

    void Register() override
    {
        OnEffectApply += AuraEffectApplyFn(spell_stonetalon_control_heavy_gun_aura::PreventPhase, EFFECT_0, SPELL_AURA_PHASE, AURA_EFFECT_HANDLE_REAL);
        OnEffectRemove += AuraEffectRemoveFn(spell_stonetalon_control_heavy_gun_aura::PreventPhase, EFFECT_0, SPELL_AURA_PHASE, AURA_EFFECT_HANDLE_REAL);
        OnEffectApply += AuraEffectApplyFn(spell_stonetalon_control_heavy_gun_aura::PreventPhase, EFFECT_1, SPELL_AURA_PHASE, AURA_EFFECT_HANDLE_REAL);
        OnEffectRemove += AuraEffectRemoveFn(spell_stonetalon_control_heavy_gun_aura::PreventPhase, EFFECT_1, SPELL_AURA_PHASE, AURA_EFFECT_HANDLE_REAL);
    }
};

// ---------------------------------------------------------------------------------------------------------------------------
// 42015 Gnomish Bomber / 42016 Gnomish Flying Machine (26058)
// "When a plane is hit its pilot parachutes out; shoot them in the air" (comments 2010-11-28 [+13], 2011-07-30 [+2],
// 2011-07-14). The pilot is the plane's accessory 42017; an accessory dies with its vehicle (Unit::_ExitVehicle) without a
// killer, so it would never count. On the killing blow the seated pilot is replaced by a free 42017 at the same spot, which
// floats down under a parachute (npc_stonetalon_gnome_wing_commander). Otherwise the planes behave as VehicleAI did: they
// never attack, never chase, and keep their paths.
// ---------------------------------------------------------------------------------------------------------------------------
struct npc_stonetalon_gnomish_aircraft : public ScriptedAI
{
    npc_stonetalon_gnomish_aircraft(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _bailedOut = false;
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }

    void BailOut(Position const& pos)
    {
        if (Creature* jumper = me->SummonCreature(NPC_GNOME_WING_COMMANDER, pos, TEMPSUMMON_TIMED_OR_CORPSE_DESPAWN, Milliseconds(ParachuteSummonMs)))
            if (jumper->IsAIEnabled)
                jumper->AI()->DoAction(ACTION_PARACHUTE);
    }

    // Fallback for a death that DamageTaken did not see coming (damage scaled down after the hook, review M5): the seated
    // pilot has died with the plane by now, so a free one comes out where the plane was
    void JustDied(Unit* /*killer*/) override
    {
        if (_bailedOut || !me->GetVehicleKit() || !sObjectMgr->GetVehicleAccessoryList(me->GetVehicleKit()))
            return;
        _bailedOut = true;
        BailOut(me->GetPosition());
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (_bailedOut || damage < me->GetHealth())
            return;
        _bailedOut = true;

        Vehicle* kit = me->GetVehicleKit();
        if (!kit)
            return;
        for (int8 seat = 0; seat < MAX_VEHICLE_SEATS; ++seat)
        {
            Unit* passenger = kit->GetPassenger(seat);
            Creature* pilot = passenger ? passenger->ToCreature() : nullptr;
            if (!pilot || !pilot->IsAlive() || pilot->GetEntry() != NPC_GNOME_WING_COMMANDER)
                continue;

            Position pos = pilot->GetPosition();
            pilot->DespawnOrUnsummon();
            BailOut(pos);
        }
    }

    void UpdateAI(uint32 /*diff*/) override { }

private:
    bool _bailedOut = false;
};

// 42017 Gnome Wing Commander. Seated in a plane it is left as it was (it cannot reach anyone). Bailed out (ACTION_PARACHUTE):
// a parachute, a slow drop straight down, no fighting, shootable all the way; it is gone 1.5 s after it lands (or once
// the fall time plus 5 s has passed).
// Ours: the parachute spell, the descent rate and the despawn (no source says what the pilots did on the ground).
struct npc_stonetalon_gnome_wing_commander : public ScriptedAI
{
    npc_stonetalon_gnome_wing_commander(Creature* creature) : ScriptedAI(creature) { }

    void DoAction(int32 action) override
    {
        if (action != ACTION_PARACHUTE || _parachute)
            return;
        _parachute = true;
        me->SetReactState(REACT_PASSIVE);
        me->CastSpell(me, SPELL_PARACHUTE, true);
        me->SetDisableGravity(true);
        me->SetSpeed(MOVE_RUN, ParachuteSpeedRate, true);
        me->SetSpeed(MOVE_WALK, ParachuteSpeedRate, true);
        me->SetSpeed(MOVE_FLIGHT, ParachuteSpeedRate, true);

        float const ground = me->GetMapHeight(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ(), true, 200.0f);
        if (ground <= INVALID_HEIGHT || ground >= me->GetPositionZ())
        {
            me->DespawnOrUnsummon(1500);
            return;
        }
        // Timeout = the fall at the descent speed plus some slack (review M4: pilots up to ~100 yd above the ground)
        float const speed = std::max(0.5f, me->GetSpeed(MOVE_RUN));
        uint32 const fallMs = uint32((me->GetPositionZ() - ground) / speed * IN_MILLISECONDS);
        _events.ScheduleEvent(EVENT_PARACHUTE_TIMEOUT, Milliseconds(fallMs + ParachuteSlackMs));
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(POINT_LANDED, me->GetPositionX(), me->GetPositionY(), ground + 0.1f, false);
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (!_parachute)
            ScriptedAI::MoveInLineOfSight(who);
    }

    void AttackStart(Unit* who) override
    {
        if (!_parachute)
            ScriptedAI::AttackStart(who);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (!_parachute)
            ScriptedAI::EnterEvadeMode(why);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (_parachute && type == POINT_MOTION_TYPE && id == POINT_LANDED)
            me->DespawnOrUnsummon(1500);
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (_parachute)
            me->DespawnOrUnsummon(3000);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_parachute)
        {
            _events.Update(diff);
            if (_events.ExecuteEvent() == EVENT_PARACHUTE_TIMEOUT)
                me->DespawnOrUnsummon();
            return;
        }

        if (!UpdateVictim())
            return;
        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
    bool _parachute = false;
};

void AddSC_stonetalon_fortress()
{
    new creature_script<npc_stonetalon_large_daddy>("npc_stonetalon_large_daddy");
    new creature_script<npc_stonetalon_clarissa_companion>("npc_stonetalon_clarissa_companion");
    new aura_script<spell_stonetalon_control_large_daddy>("spell_stonetalon_control_large_daddy");
    new spell_script<spell_stonetalon_magnetic_pull>("spell_stonetalon_magnetic_pull");
    new spell_script<spell_stonetalon_magnetic_toss>("spell_stonetalon_magnetic_toss");
    new creature_script<npc_stonetalon_goblin_heavy_gun>("npc_stonetalon_goblin_heavy_gun");
    RegisterSpellAndAuraScriptPair(spell_stonetalon_control_heavy_gun, spell_stonetalon_control_heavy_gun_aura);
    new creature_script<npc_stonetalon_gnomish_aircraft>("npc_stonetalon_gnomish_aircraft");
    new creature_script<npc_stonetalon_gnome_wing_commander>("npc_stonetalon_gnome_wing_commander");
}

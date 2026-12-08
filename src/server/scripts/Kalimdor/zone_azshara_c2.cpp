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

// Azshara, Ruins of Eldarath: the Gob Squad (Gob Squad Flare 49629 / 69310) of Extermination 14480, Head of the Snake
// 14484, Ticker Required 14485, Handling the Goods 14486 and Still Beating Heart 14487.
//
// Who holds what:
//  - The squad exists while its owner carries Gob Squad Master Heartbeat 69555. The aura's script
//    (spell_azshara_gob_squad_heartbeat) is the squad controller: it ticks once a second on the owner, wherever the
//    owner is, and ends the squad when its reason goes. Taking the aura off, by anything, sends the five away at once.
//  - The five goblins (npc_azshara_gob_squad_member) only follow, fight and talk. The squad's lifetime does not rest
//    on their own update; as a second line each leaves by himself when his owner has carried no heartbeat for 3 s.
//  - The flare (spell_azshara_gob_squad_flare) always starts from nothing: it takes the aura and every squad member
//    the player still owns away first, so a second flare gives a working squad whatever became of the first.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "SpellMgr.h"
#include "Spell.h"
#include "Player.h"
#include "ObjectAccessor.h"
#include "TemporarySummon.h"
#include "GameObject.h"
#include "MotionMaster.h"
#include "Map.h"
#include "DBCStores.h"
#include "Group.h"
#include <algorithm>
#include <mutex>
#include <unordered_map>
#include <vector>

namespace AzsharaGobSquad
{
enum GobSquad
{
    QUEST_EXTERMINATION             = 14480,
    QUEST_HEAD_OF_THE_SNAKE         = 14484,
    QUEST_TICKER_REQUIRED           = 14485,
    QUEST_HANDLING_THE_GOODS        = 14486,
    QUEST_STILL_BEATING_HEART       = 14487,

    NPC_TICKER                      = 36750,
    NPC_PATCH                       = 36780,
    NPC_VOLT                        = 36781,
    NPC_NEWT                        = 36782,
    NPC_GRIT                        = 36783,
    NPC_RUNESTONE_BUNNY             = 36843,
    NPC_SPITELASH_BATTLEMASTER      = 7885,
    NPC_SPITELASH_ENCHANTRESS       = 7886,
    NPC_SPITELASH_SERPENT_GUARD     = 6194,
    NPC_SPITELASH_MYRMIDON          = 6196,

    GO_SPITELASH_RUNESTONE          = 199333,

    SPELL_SUMMON_GRIT               = 69309,
    SPELL_SUMMON_PATCH              = 69311,
    SPELL_SUMMON_NEWT               = 69312,
    SPELL_SUMMON_VOLT               = 69313,
    SPELL_SUMMON_TICKER             = 69314,
    SPELL_MASTER_HEARTBEAT          = 69555,    // hidden, no duration, on the owner: "the squad is with you"
    SPELL_PARACHUTE                 = 76403,    // Cosmetic - Parachute

    SPELL_VOLT_FLAMETHROWER         = 69359,    // 6 s channel, 8 yd cone, 10 % of the target's health a second
    SPELL_VOLT_HOOKED_NET           = 69360,    // 10 yd, root 8 s, 7-8 % of the target's health
    SPELL_PATCH_HEAL_BOMB           = 69361,    // 30 yd, heals an ally for 67-82 % of its health
    SPELL_PATCH_SHOOT               = 69362,    // 30 yd, 13-16 % of the target's health
    SPELL_TICKER_AZSHARITE_GRENADE  = 69368,    // 5-30 yd, 18-21 % of health in 8 yd, 3 s stun in 3 yd
    SPELL_GRIT_SHOOT                = 69373,    // 10-40 yd, 18-21 % of the target's health
    SPELL_NEWT_SHOOT                = 69374,    // 10-70 yd, 27-32 damage

    SPELL_EXPLODING_RUNESTONE       = 69417,    // knockback within 10 yd of the caster, explosion visual
    SPELL_RUNESTONE_REMAINS         = 69418,    // 60 s visual on the caster
    SPELL_RUNESTONE_CREDIT          = 69432,    // kill credit 36843 to the caster's master and his whole group: not
                                                // cast, the credit is given player by player (see Detonate)

    SUMMON_PROPERTIES_GOB_SQUAD     = 2541,     // of 69309-69314: ally guardian, no summon slot, not personal

    ZONE_AZSHARA                    = 16,
    MAP_KALIMDOR                    = 1,

    // creature_text groups; 0-3 exist for all five
    SAY_SPOT                        = 0,
    SAY_KILL                        = 1,
    SAY_MEDIC                       = 2,
    SAY_GESTURE_REPLY               = 3,
    SAY_PATCH_REPORT                = 4,
    SAY_PATCH_ORDER                 = 5,
    SAY_PATCH_READY                 = 6,
    SAY_TICKER_ON_IT                = 4,
    SAY_TICKER_ALMOST_DONE          = 5,
    SAY_TICKER_SET                  = 6,
    SAY_TICKER_DOWN                 = 7,        // ours: an emote for the owner alone

    GOSSIP_MENU_PATCH               = 12253,
    GOSSIP_OPTION_DISMISSED         = 0,        // menu 12253
    GOSSIP_OPTION_HAND_GESTURES     = 1,

    POINT_LANDED                    = 1,
    POINT_PLANT                     = 2,
};

enum BarkType
{
    BARK_SPOT,
    BARK_KILL,
    BARK_MEDIC,
    BARK_MAX
};

struct MemberInfo
{
    uint32 Entry;
    uint32 SummonSpell;
    float FollowAngle;      // around the owner: Patch and Grit at his sides, Newt and Volt behind them, Ticker last
    float FollowDist;
    float ChaseDist;        // 0: fights in melee
};

MemberInfo const Members[] =
{
    { NPC_GRIT,   SPELL_SUMMON_GRIT,   float(3 * M_PI / 2), 2.5f, 20.0f },
    { NPC_PATCH,  SPELL_SUMMON_PATCH,  float(M_PI / 2),     2.5f, 18.0f },
    { NPC_NEWT,   SPELL_SUMMON_NEWT,   float(3 * M_PI / 4), 4.0f, 25.0f },
    { NPC_VOLT,   SPELL_SUMMON_VOLT,   float(5 * M_PI / 4), 4.0f, 0.0f  },
    { NPC_TICKER, SPELL_SUMMON_TICKER, float(M_PI),         3.5f, 15.0f },
};

uint32 const SquadQuests[] =
{
    QUEST_EXTERMINATION, QUEST_HEAD_OF_THE_SNAKE, QUEST_TICKER_REQUIRED, QUEST_HANDLING_THE_GOODS, QUEST_STILL_BEATING_HEART
};

float const DROP_HEIGHT             = 18.0f;    // ours: no source gives the height or the time of the drop
float const DROP_SPEED              = 8.0f;
float const SQUAD_REJOIN_DISTANCE   = 70.0f;    // 69551 Teleport to Master (Min Range): 70-150 yd
float const SQUAD_STUCK_DISTANCE    = 30.0f;    // ours: standing still this far from the owner, or out of his sight,
uint32 const SQUAD_STUCK_TICKS      = 3;        //       for 3 s, a goblin is brought to him
float const SQUAD_ASSIST_RANGE      = 40.0f;
float const SQUAD_BASE_SPEED_RATE   = 1.14286f; // creature_template.speed_run of the five
uint32 const SQUAD_TICK             = 1 * IN_MILLISECONDS;
uint32 const SQUAD_BARK_COOLDOWN    = 30 * IN_MILLISECONDS;
uint32 const SQUAD_CORPSE_TIME      = 10 * IN_MILLISECONDS;

float const RUNESTONE_NOTICE_RANGE  = 20.0f;    // the owner this close to a runestone starts the event
float const RUNESTONE_CLEAR_RANGE   = 30.0f;    // Wowhead: "clear the Naga from about 30 yards around the runestone"
float const RUNESTONE_LEASH_RANGE   = 50.0f;    // the owner leaving the runestone further than this calls it off
float const RUNESTONE_COLUMN_RANGE  = 4.0f;     // the Runestone Bunnies of a stone stand within 2.5 yd of its axis
uint32 const RUNESTONE_WALK_TIME    = 10 * IN_MILLISECONDS;
uint32 const RUNESTONE_PLANT_TIME   = 15 * IN_MILLISECONDS; // ours: no source gives the time
uint32 const RUNESTONE_FUSE_TIME    = 3 * IN_MILLISECONDS;
uint32 const RUNESTONE_RETRY_TIME   = 3 * IN_MILLISECONDS;
int32 const RUNESTONE_GONE_TIME     = 60;                   // seconds, as long as 69418 Runestone Remains Aura
uint32 const RUNESTONE_DEFENDERS    = 3;                    // ours: no source gives the number
uint32 const RUNESTONE_DEFENDER_TIME = 30 * IN_MILLISECONDS; // out of combat (TEMPSUMMON_TIMED_OR_DEAD_DESPAWN counts only then)

MemberInfo const* GetMemberInfo(uint32 entry)
{
    for (MemberInfo const& info : Members)
        if (info.Entry == entry)
            return &info;
    return nullptr;
}

// One of the five Eldarath quests in the log, finished or not
bool HasSquadQuest(Player* player)
{
    for (uint32 quest : SquadQuests)
    {
        QuestStatus status = player->GetQuestStatus(quest);
        if (status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE || status == QUEST_STATUS_FAILED)
            return true;
    }
    return false;
}

bool IsSquadQuest(uint32 quest)
{
    for (uint32 id : SquadQuests)
        if (id == quest)
            return true;
    return false;
}

// Every squad member the unit owns, wherever on the map it stands (the owner's control list, not a grid search)
void GetSquad(Unit* owner, std::vector<Creature*>& squad, bool aliveOnly)
{
    for (MemberInfo const& info : Members)
    {
        std::list<Creature*> minions;
        owner->GetAllMinionsByEntry(minions, info.Entry);
        for (Creature* minion : minions)
        {
            if (minion->IsDestroyedObject() || !minion->IsInWorld())
                continue;
            if (aliveOnly && !minion->IsAlive())
                continue;
            squad.push_back(minion);
        }
    }
}

// Unsummons at once (no delayed event: a member left far behind is not updated)
void DespawnSquadMembers(Unit* owner)
{
    std::vector<Creature*> squad;
    GetSquad(owner, squad, false);
    for (Creature* member : squad)
        member->DespawnOrUnsummon();
}

// The end of a squad from the owner's side: the aura's removal sends the members away and calls off a planting; the
// second call takes what a lost aura may have left behind.
void EndSquad(Player* player)
{
    // The owned aura, not its application: a banished owner keeps the aura and loses the application for a while
    player->RemoveOwnedAura(SPELL_MASTER_HEARTBEAT);
    DespawnSquadMembers(player);
}

struct npc_azshara_gob_squad_member;
npc_azshara_gob_squad_member* GetMemberAI(Creature* member);

// 69555 - Gob Squad Master Heartbeat, on the squad's owner: the squad controller.
// Ours: the DBC names it and gives it no duration; what the retail script did with it is not known. Here it stands for
// "this player has a squad out". A one-second tick on the owner
//  - ends the squad when the owner is dead, outside Azshara, or carries none of the five quests any more (the aura
//    also goes at death by itself; quest hand-in / abandon and zone changes also come through the PlayerScript below),
//  - ends it when no member is left alive,
//  - brings members that fell more than 70 yd behind to the owner once he stands on the ground (not while he flies,
//    falls, rides a vehicle or a flight path, or is being teleported); while he flies or rides a flight path they
//    wait where he left them, and while he sits in a vehicle (the gyrocopter, a mortar) they wait where they stand,
//  - brings a member that has stood still for 3 s more than 30 yd from him or out of his sight (a guardian gets none
//    of the core's path help for pets and stops where his path ends: a doorway, a ledge, the temple's entrance),
//  - runs the runestone event of Ticker Required.
class spell_azshara_gob_squad_heartbeat : public AuraScript
{
    PrepareAuraScript(spell_azshara_gob_squad_heartbeat);

public:
    // A line of the squad for its owner alone, at most one of each kind per 30 s for the whole squad
    void Bark(BarkType type, Creature* speaker, Player* owner);

    // The runestone Ticker is busy with (empty when he is not)
    ObjectGuid GetRunestone() const { return _state != RUNESTONE_IDLE ? _stoneGUID : ObjectGuid::Empty; }

private:
    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = SQUAD_TICK;
    }

    void OnPeriodic(AuraEffect const* /*aurEff*/);
    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/);
    void RejoinStragglers(Player* owner, std::vector<Creature*> const& squad);

    enum RunestoneState
    {
        RUNESTONE_IDLE,
        RUNESTONE_WALK,     // Ticker walks to the stone
        RUNESTONE_PLANT,    // Ticker works on the charge, the defenders come
        RUNESTONE_FUSE,     // "Get clear!"
    };

    void UpdateRunestone(Player* owner, std::vector<Creature*> const& squad);
    void TryStartRunestone(Player* owner, Creature* ticker, std::vector<Creature*> const& squad);
    void SummonDefenders(Creature* ticker);
    void Detonate(Player* owner, GameObject* stone);
    void AbortRunestone(Player* owner);
    bool TimerPassed();

    RunestoneState _state = RUNESTONE_IDLE;
    ObjectGuid _stoneGUID;
    Position _plantPos;
    uint32 _timer = 0;
    uint32 _retryTimer = 0;
    bool _halfWaySaid = false;
    ObjectGuid _doneStoneTold;      // the finished runestone Patch has already answered at
    ObjectGuid _failedStone;        // the runestone Ticker could not walk to; left alone until the owner has been away
    std::vector<ObjectGuid> _defenders;

    uint32 _barkCooldown[BARK_MAX] = { };

    void Register() override
    {
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_azshara_gob_squad_heartbeat::CalcPeriodic, EFFECT_0, SPELL_AURA_DUMMY);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_azshara_gob_squad_heartbeat::OnPeriodic, EFFECT_0, SPELL_AURA_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_gob_squad_heartbeat::AfterRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

char const* const HeartbeatScriptName = "spell_azshara_gob_squad_heartbeat";

spell_azshara_gob_squad_heartbeat* GetController(Unit* owner)
{
    if (Aura* aura = owner->GetOwnedAura(SPELL_MASTER_HEARTBEAT))
        return dynamic_cast<spell_azshara_gob_squad_heartbeat*>(aura->GetScriptByName(HeartbeatScriptName));
    return nullptr;
}

// 36783 Grit, 36780 Patch, 36782 Newt, 36781 Volt, 36750 Ticker - the Gob Squad at its owner's side.
// Sourced (wiki, Wowhead quest and item comments): they parachute in at the flare, follow the player about, help him
// fight the naga near him, talk, stay with him from one runestone to the next, and Patch dismisses the squad when told.
// As the core makes them (SummonProperties 2541): guardians of the player at his level and of his faction, seen by
// everybody; what they kill is the player's kill. A class pet is not touched (no summon slot, not the pet).
// Ours:
//  - Defensive: they never start a fight. They take on what attacks their owner, what their owner has selected and is
//    in combat with, and what attacks one of the squad; while the owner rides, only what has turned on themselves.
//  - Who uses which of the squad's spells (the block 69359-69374) and how often; the damage is what the spells give.
//  - Who says which of the unassigned lines (36681-36703); one line of a kind per 30 s for the whole squad. The
//    fight lines (spotted, kill, hurt) are heard by the owner alone: every squad in the ruins would otherwise talk
//    into everybody's chat. The landing, the runestone lines and the answers to the gestures are ordinary says.
//  - Against an elite or a rare the squad's spells, which take a share of the target's health, count that health as
//    an ordinary creature's of its level ("pretty hard to take down" is all the sources say of Lord Kassarus).
//  - The drop: 18 yd under Cosmetic - Parachute 76403 at 8 yd a second.
struct npc_azshara_gob_squad_member : public ScriptedAI
{
    npc_azshara_gob_squad_member(Creature* creature) : ScriptedAI(creature), _info(GetMemberInfo(creature->GetEntry())) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (!_info || summoner->GetTypeId() != TYPEID_PLAYER)
            return;

        _ownerGUID = summoner->GetGUID();

        // Guardian::InitStats left him aggressive: he would pull every pack the player passes
        me->SetReactState(REACT_DEFENSIVE);

        // A guardian is updated only while a player is near it; its owner can leave in one step (a hearthstone inside
        // Azshara, a flight). Active, he keeps following; his lifetime does not rest on this (see the controller).
        me->setActive(true, ActiveFlags::Script);

        if (me->HasUnitTypeMask(UNIT_MASK_MINION))
            static_cast<Minion*>(me)->SetFollowAngle(_info->FollowAngle);

        // Guardian::InitStatsForLevel took the base health of the owner's level and left the template's modifier out
        if (CreatureTemplate const* cinfo = me->GetCreatureTemplate())
            if (cinfo->ModHealth > 0.0f && cinfo->ModHealth != 1.0f)
            {
                me->SetCreateHealth(uint32(me->GetCreateHealth() * cinfo->ModHealth));
                me->UpdateMaxHealth();
                me->SetFullHealth();
            }

        StartDrop();
    }

    // CreatureAI's version runs on the first update and, for a summon that follows its owner, clears the motion
    // master and issues a follow: it would take the drop away after one tick. The landing gives the follow.
    void JustAppeared() override { }

    Player* GetOwnerPlayer() const
    {
        return ObjectAccessor::GetPlayer(*me, _ownerGUID);
    }

    bool IsDropping() const { return _dropping; }
    bool IsBusy() const { return _dropping || _planting; }
    bool IsHolding() const { return _holding; }

    // His own fight: a victim or somebody he is in combat with. Not the bare combat flag, which he also carries for
    // his owner's fights.
    bool IsFighting() const { return me->GetVictim() || me->GetCombatManager().HasCombat(); }

    // What the player sees: the goblin hangs under a parachute above the flare and sinks to the ground
    void StartDrop()
    {
        float const ground = me->GetMapHeight(me->GetPositionX(), me->GetPositionY(), me->GetPositionZ(), true, DROP_HEIGHT + 10.0f);
        if (ground <= INVALID_HEIGHT || me->GetPositionZ() - ground < 3.0f)
        {
            Landed();
            return;
        }

        _dropping = true;
        _landPos.Relocate(me->GetPositionX(), me->GetPositionY(), ground + 0.1f, me->GetOrientation());
        _dropTimer = uint32((me->GetPositionZ() - ground) / DROP_SPEED * IN_MILLISECONDS) + 1500;

        me->SetDisableGravity(true);
        me->CastSpell(me, SPELL_PARACHUTE, true);
        me->GetMotionMaster()->MoveLand(POINT_LANDED, _landPos, DROP_SPEED);
    }

    void Landed()
    {
        bool const dropped = _dropping;
        _dropping = false;
        me->RemoveAurasDueToSpell(SPELL_PARACHUTE);
        me->SetDisableGravity(false);

        if (dropped)
        {
            // The spline did not bring him down in time: put him there
            if (me->GetExactDist(&_landPos) > 2.0f)
                me->NearTeleportTo(_landPos.GetPositionX(), _landPos.GetPositionY(), _landPos.GetPositionZ(), _landPos.GetOrientation());
        }

        if (me->GetEntry() == NPC_PATCH)
            Talk(SAY_PATCH_REPORT);

        FollowOwner();
    }

    // On the ground. The landing itself waits for the next UpdateAI: this is called from inside the movement generator,
    // which resets the motion master when it ends (EffectMovementGenerator::Finalize) and would drop the follow.
    void MovementInform(uint32 type, uint32 id) override
    {
        if (_dropping && type == EFFECT_MOTION_TYPE && id == POINT_LANDED)
            _dropTimer = 0;
    }

    void FollowOwner()
    {
        if (_holding)
        {
            me->GetMotionMaster()->Clear(false);
            me->GetMotionMaster()->MoveIdle();
            return;
        }

        if (Player* owner = GetOwnerPlayer())
        {
            me->GetMotionMaster()->Clear(false);
            me->GetMotionMaster()->MoveFollow(owner, _info->FollowDist, _info->FollowAngle);
        }
    }

    void KeepFollowing()
    {
        if (!_holding && !me->HasUnitState(UNIT_STATE_CASTING) && me->GetMotionMaster()->GetCurrentMovementGeneratorType() != FOLLOW_MOTION_TYPE)
            FollowOwner();
    }

    // From the controller: the owner flew off (a flying mount, a flight path) and is more than 70 yd away, or sits in
    // a vehicle. He waits where he stands instead of running after him across the zone; Rejoin brings him when the
    // owner has landed or got out.
    void Hold()
    {
        if (_holding || IsBusy())
            return;

        _holding = true;
        if (!me->GetVictim())
        {
            me->StopMoving();
            FollowOwner();
        }
    }

    // From the controller: the owner is back within 70 yd
    void Release()
    {
        if (!_holding)
            return;

        _holding = false;
        if (!IsBusy() && !me->GetVictim())
            FollowOwner();
    }

    // From the controller, once a second while the owner is on the ground: has he stood still for 3 s away from the
    // owner (more than 30 yd, or more than 10 yd and out of his sight)? Not while he fights something he can reach from where he stands.
    bool IsStuck(Player* owner)
    {
        bool stuck = false;
        if (!me->isMoving() && !me->HasUnitState(UNIT_STATE_CASTING))
        {
            Unit* victim = me->GetVictim();
            if (!victim || !me->IsWithinDistInMap(victim, SQUAD_ASSIST_RANGE) || !me->IsWithinLOSInMap(victim))
                stuck = me->GetExactDist(owner) > SQUAD_STUCK_DISTANCE || (me->GetExactDist(owner) > 10.0f && !me->IsWithinLOSInMap(owner));
        }

        _stuckTicks = stuck ? _stuckTicks + 1 : 0;
        return _stuckTicks >= SQUAD_STUCK_TICKS;
    }

    // From the controller: the owner is on the ground and more than 70 yd away, or this goblin is stuck
    void Rejoin(Player* owner)
    {
        _holding = false;
        _stuckTicks = 0;
        if (me->IsInCombat() || me->GetVictim())
            EnterEvadeMode(EVADE_REASON_OTHER);

        Position pos = owner->GetNearPosition(_info->FollowDist, _info->FollowAngle);
        me->NearTeleportTo(pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), owner->GetOrientation());
        FollowOwner();
    }

    // Ticker only. From the controller: walk to the runestone and stay out of every fight until told otherwise.
    void StartPlant(Position const& pos)
    {
        _planting = true;
        me->AttackStop();
        me->InterruptNonMeleeSpells(false);
        me->GetMotionMaster()->Clear(false);
        me->GetMotionMaster()->MovePoint(POINT_PLANT, pos);
    }

    // What the player sees: Ticker stands at the stone, turned to it, working with both hands
    void StartWork(GameObject* stone)
    {
        me->StopMoving();
        me->GetMotionMaster()->Clear(false);
        me->GetMotionMaster()->MoveIdle();
        me->SetFacingToObject(stone);
        me->HandleEmoteStateCommand(EMOTE_STATE_USE_STANDING);
    }

    void StopPlant()
    {
        if (!_planting)
            return;

        _planting = false;
        me->HandleEmoteStateCommand(EMOTE_ONESHOT_NONE);
        if (me->IsAlive())
            FollowOwner();
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }

    void AttackStart(Unit* who) override
    {
        if (!who || !_info || IsBusy())
            return;

        // Riding past: only what has turned on him
        if (Player* owner = GetOwnerPlayer())
            if (owner->IsMounted() && who->GetVictim() != me)
                return;

        bool const wasFighting = me->GetVictim() != nullptr;

        if (_info->ChaseDist > 0.0f)
            AttackStartCaster(who, _info->ChaseDist);
        else
            ScriptedAI::AttackStart(who);

        if (!wasFighting && me->GetVictim())
            Bark(BARK_SPOT);
    }

    // The owner's side ends the fight; without an owner CreatureAI's version would walk him "home"
    void EnterEvadeMode(EvadeReason why) override
    {
        if (!_EnterEvadeMode(why))
            return;

        if (!IsBusy())
            FollowOwner();
    }

    void KilledUnit(Unit* victim) override
    {
        if (victim->GetTypeId() == TYPEID_UNIT)
            Bark(BARK_KILL);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (me->HealthBelowPctDamaged(30, damage) && damage < me->GetHealth())
            Bark(BARK_MEDIC);
    }

    // Ours: the share-of-health spells (69359, 69360, 69362, 69368, 69373) against an elite or a rare do what they
    // would do to an ordinary creature of its level. Unscaled, the five take about 12 % of any health a second and
    // Lord Kassarus (health x14) dies in ten seconds without his spines. Newt's shot is a plain 26 and stays.
    // (The combat log still shows the spell's own number.)
    void DamageDealt(Unit* victim, uint32& damage, DamageEffectType damageType) override
    {
        if (damageType == DIRECT_DAMAGE || !damage || me->GetEntry() == NPC_NEWT)
            return;

        Creature* creature = victim->ToCreature();
        if (!creature || creature->IsControlledByPlayer())
            return;

        CreatureTemplate const* cinfo = creature->GetCreatureTemplate();
        if (cinfo->rank != CREATURE_ELITE_NORMAL && cinfo->ModHealth > 1.0f)
            damage = std::max<uint32>(1, uint32(damage / cinfo->ModHealth));
    }

    void JustDied(Unit* /*killer*/) override
    {
        _dropping = false;
        _planting = false;
        _holding = false;

        // Ticker Required cannot go on without Ticker: the owner is told, in his chat alone
        if (me->GetEntry() == NPC_TICKER)
            if (Player* owner = GetOwnerPlayer())
                if (owner->GetQuestStatus(QUEST_TICKER_REQUIRED) == QUEST_STATUS_INCOMPLETE)
                    Talk(SAY_TICKER_DOWN, owner);

        // The squad goes on without him; the next flare brings all five again
        me->DespawnOrUnsummon(SQUAD_CORPSE_TIME);
    }

    void Bark(BarkType type)
    {
        if (Player* owner = GetOwnerPlayer())
            if (spell_azshara_gob_squad_heartbeat* controller = GetController(owner))
                controller->Bark(type, me, owner);
    }

    // Patch's menu belongs to his own player: anybody else gets the greeting without the two orders (the options'
    // conditions in the database can only tell which Patch it is, not whose)
    bool OnGossipHello(Player* player) override
    {
        if (me->GetEntry() != NPC_PATCH || player->GetGUID() == _ownerGUID)
            return false;

        ClearGossipMenuFor(player);
        SendGossipMenuFor(player, player->GetGossipTextId(GOSSIP_MENU_PATCH, me), me->GetGUID());
        return true;
    }

    // Patch's menu 12253: "Dismissed!" and "<Make a series of complicated hand gestures.>" (wiki: the first sends the
    // squad away, the second does nothing). Ours: the gestures get one of the replies 36927-36935 from a random member.
    // Only the squad's own player commands it.
    bool OnGossipSelect(Player* player, uint32 /*menuId*/, uint32 gossipListId) override
    {
        if (me->GetEntry() != NPC_PATCH)
            return false;

        CloseGossipMenuFor(player);
        if (player->GetGUID() != _ownerGUID)
            return true;

        if (gossipListId == GOSSIP_OPTION_DISMISSED)
            EndSquad(player);
        else if (gossipListId == GOSSIP_OPTION_HAND_GESTURES)
        {
            std::vector<Creature*> squad;
            GetSquad(player, squad, true);
            std::vector<Creature*> speakers;
            for (Creature* member : squad)
                if (npc_azshara_gob_squad_member* ai = GetMemberAI(member))
                    if (!ai->IsBusy() && member->IsWithinDistInMap(player, 30.0f))
                        speakers.push_back(member);

            if (!speakers.empty())
                speakers[urand(0, speakers.size() - 1)]->AI()->Talk(SAY_GESTURE_REPLY);
        }
        return true;
    }

    // What he may take on, in this order: his victim until it dies or he evades; what attacks his owner; what his
    // owner has selected and is in combat with (spells give the owner no victim); what attacks a squad mate; what
    // attacks him. A mounted owner fights nothing, so then only the last.
    Unit* SelectTarget(bool keepVictim) const
    {
        auto canFight = [this](Unit* target)
        {
            return target && target->IsAlive() && target->IsInWorld() && me->IsWithinDistInMap(target, SQUAD_ASSIST_RANGE) && me->IsValidAttackTarget(target);
        };

        if (keepVictim && canFight(me->GetVictim()))
            return me->GetVictim();

        Player* owner = GetOwnerPlayer();
        if (owner && owner->IsAlive() && !owner->IsMounted())
        {
            for (Unit* attacker : owner->getAttackers())
                if (canFight(attacker))
                    return attacker;

            if (owner->IsInCombat())
                if (Unit* selected = ObjectAccessor::GetUnit(*owner, owner->GetTarget()))
                    if (selected != owner && owner->IsInCombatWith(selected) && canFight(selected))
                        return selected;

            std::vector<Creature*> squad;
            GetSquad(owner, squad, true);
            for (Creature* mate : squad)
                if (mate != me)
                    for (Unit* attacker : mate->getAttackers())
                        if (canFight(attacker))
                            return attacker;
        }

        for (Unit* attacker : me->getAttackers())
            if (canFight(attacker))
                return attacker;

        return nullptr;
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_info)
            return;

        if (_dropping)
        {
            if (_dropTimer <= diff)
                Landed();
            else
                _dropTimer -= diff;
            return;
        }

        if (_checkTimer <= diff)
        {
            _checkTimer = SQUAD_TICK;

            // The controller ends the squad; this is for a member that outlived it (a few ticks of grace: the flare
            // gives the aura right after the summons)
            Player* owner = GetOwnerPlayer();
            if (!owner || !owner->IsInWorld() || !owner->GetOwnedAura(SPELL_MASTER_HEARTBEAT))
            {
                if (++_orphanTicks >= 3)
                {
                    me->DespawnOrUnsummon();
                    return;
                }
            }
            else
            {
                _orphanTicks = 0;

                // Keeps up with a mounted owner; his own pace in a fight
                float const rate = me->GetVictim() ? SQUAD_BASE_SPEED_RATE : std::max(SQUAD_BASE_SPEED_RATE, owner->GetSpeedRate(MOVE_RUN) * 1.05f);
                if (std::fabs(me->GetSpeedRate(MOVE_RUN) - rate) > 0.01f)
                    me->SetSpeed(MOVE_RUN, rate);

                if (!IsBusy() && !me->GetVictim())
                    if (Unit* target = SelectTarget(false))
                        AttackStart(target);

                // Between fights Patch patches up whoever is below 90 %, every 6 s
                if (me->GetEntry() == NPC_PATCH && !IsBusy() && !me->GetVictim())
                {
                    Tick(_abilityTimer[1], SQUAD_TICK);
                    if (!_abilityTimer[1] && !me->HasUnitState(UNIT_STATE_CASTING))
                        if (Unit* hurt = SelectHurtAlly(90.0f))
                        {
                            DoCast(hurt, SPELL_PATCH_HEAL_BOMB);
                            _abilityTimer[1] = 6000;
                        }
                }
            }
        }
        else
            _checkTimer -= diff;

        if (_planting)
            return;

        // Not UpdateVictim: for a guardian Creature::SelectVictim falls back to the owner's victim and to the attackers
        // of everything the owner controls, his pet included
        if (!me->IsInCombat() && !me->GetVictim())
        {
            KeepFollowing();
            return;
        }

        Unit* target = SelectTarget(true);
        if (target && target != me->GetVictim())
        {
            AttackStart(target);
            if (target != me->GetVictim())
                target = nullptr;       // refused: a mounted owner, an attack that cannot start
        }

        if (!target)
        {
            // Nothing of his to fight. With a victim that is the end of his fight. Without one he is only flagged: the
            // core flags a player's guardians when the player enters combat (Unit::SetInCombatState) and takes the
            // flag off a guardian only when a fight of its own ends. One that never got a fight (the owner killed
            // alone, rode through, the naga died first) would carry it for good and never regenerate, so it is taken
            // off here once he has no combat of his own and the owner's fight is over. Not an evade: he keeps his follow.
            if (me->GetVictim())
                EnterEvadeMode(EVADE_REASON_NO_HOSTILES);
            else
            {
                Player* owner = GetOwnerPlayer();
                if (!me->GetCombatManager().HasCombat() && (!owner || !owner->IsInCombat()))
                    me->ClearInCombat();
                KeepFollowing();
            }
            return;
        }

        UpdateAbilities(diff, target);
        DoMeleeAttackIfReady();
    }

    static void Tick(uint32& timer, uint32 diff)
    {
        timer = timer > diff ? timer - diff : 0;
    }

    void UpdateAbilities(uint32 diff, Unit* target)
    {
        Tick(_abilityTimer[0], diff);
        Tick(_abilityTimer[1], diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        float const dist = me->GetDistance(target);

        switch (me->GetEntry())
        {
            case NPC_GRIT:
                if (!_abilityTimer[0] && dist >= 10.0f && dist <= 40.0f)
                {
                    DoCast(target, SPELL_GRIT_SHOOT);
                    _abilityTimer[0] = 4000;
                }
                break;
            case NPC_NEWT:
                if (!_abilityTimer[0] && dist >= 10.0f && dist <= 70.0f)
                {
                    DoCast(target, SPELL_NEWT_SHOOT);
                    _abilityTimer[0] = 3000;
                }
                break;
            case NPC_PATCH:
                if (!_abilityTimer[1])
                {
                    _abilityTimer[1] = 2000;
                    if (Unit* hurt = SelectHurtAlly(50.0f))
                    {
                        DoCast(hurt, SPELL_PATCH_HEAL_BOMB);
                        _abilityTimer[1] = 12000;
                        break;
                    }
                }
                if (!_abilityTimer[0] && dist <= 30.0f)
                {
                    DoCast(target, SPELL_PATCH_SHOOT);
                    _abilityTimer[0] = 3500;
                }
                break;
            case NPC_VOLT:
                if (!_abilityTimer[0] && dist <= 10.0f && !target->HasAura(SPELL_VOLT_HOOKED_NET))
                {
                    DoCast(target, SPELL_VOLT_HOOKED_NET);
                    _abilityTimer[0] = urand(14000, 18000);
                }
                else if (!_abilityTimer[1] && dist <= 6.0f && !WouldPull(me, 10.0f))
                {
                    DoCast(target, SPELL_VOLT_FLAMETHROWER);
                    _abilityTimer[1] = urand(18000, 22000);
                }
                break;
            case NPC_TICKER:
                if (!_abilityTimer[0] && dist >= 5.0f && dist <= 30.0f && !WouldPull(target, 8.0f))
                {
                    DoCast(target, SPELL_TICKER_AZSHARITE_GRENADE);
                    _abilityTimer[0] = urand(9000, 11000);
                }
                break;
            default:
                break;
        }
    }

    // Volt's flamethrower and Ticker's grenade hit every enemy in their area: with a hostile creature there that is
    // in no fight yet they are not used, or the squad would pull what its owner left alone (ours)
    bool WouldPull(WorldObject* center, float range) const
    {
        std::list<Unit*> units;
        Trinity::AnyUnfriendlyUnitInObjectRangeCheck check(center, me, range);
        Trinity::UnitListSearcher<Trinity::AnyUnfriendlyUnitInObjectRangeCheck> searcher(center, units, check);
        center->VisitNearbyObject(range, searcher);
        for (Unit* unit : units)
            if (unit->GetTypeId() == TYPEID_UNIT && unit->IsAlive() && !unit->IsInCombat() && me->IsHostileTo(unit) && me->IsValidAttackTarget(unit))
                return true;
        return false;
    }

    // Patch's Heal Bomb: the owner or a squad member below the given health (half, in a fight) within 30 yd, the
    // worst off first
    Unit* SelectHurtAlly(float below) const
    {
        Player* owner = GetOwnerPlayer();
        if (!owner)
            return nullptr;

        Unit* hurt = nullptr;
        float lowest = below;
        auto consider = [&](Unit* unit)
        {
            if (unit->IsAlive() && unit->GetHealthPct() < lowest && me->IsWithinDistInMap(unit, 30.0f) && me->IsWithinLOSInMap(unit))
            {
                lowest = unit->GetHealthPct();
                hurt = unit;
            }
        };

        consider(owner);
        std::vector<Creature*> squad;
        GetSquad(owner, squad, true);
        for (Creature* mate : squad)
            consider(mate);
        return hurt;
    }

private:
    MemberInfo const* _info;
    ObjectGuid _ownerGUID;
    Position _landPos;
    uint32 _dropTimer = 0;
    uint32 _checkTimer = SQUAD_TICK;
    uint32 _orphanTicks = 0;
    uint32 _stuckTicks = 0;
    uint32 _abilityTimer[2] = { 2000, 6000 };
    bool _dropping = false;
    bool _planting = false;
    bool _holding = false;
};

npc_azshara_gob_squad_member* GetMemberAI(Creature* member)
{
    return member->IsAIEnabled ? dynamic_cast<npc_azshara_gob_squad_member*>(member->AI()) : nullptr;
}

void spell_azshara_gob_squad_heartbeat::Bark(BarkType type, Creature* speaker, Player* owner)
{
    if (type >= BARK_MAX || _barkCooldown[type] || !speaker->IsAlive() || !speaker->IsAIEnabled)
        return;

    _barkCooldown[type] = SQUAD_BARK_COOLDOWN;
    // creature_text TextRange 5: to the owner alone
    speaker->AI()->Talk(type == BARK_SPOT ? SAY_SPOT : type == BARK_KILL ? SAY_KILL : SAY_MEDIC, owner);
}

void spell_azshara_gob_squad_heartbeat::OnPeriodic(AuraEffect const* /*aurEff*/)
{
    PreventDefaultAction();

    Player* owner = GetTarget()->ToPlayer();
    if (!owner || !owner->IsInWorld())
        return;

    if (!owner->IsAlive() || owner->GetMapId() != MAP_KALIMDOR || owner->GetZoneId() != ZONE_AZSHARA || !HasSquadQuest(owner))
    {
        Remove();
        return;
    }

    std::vector<Creature*> squad;
    GetSquad(owner, squad, true);
    if (squad.empty())
    {
        // All five dead, or an aura that came back from the character's save without a squad
        Remove();
        return;
    }

    for (uint32& cooldown : _barkCooldown)
        cooldown = cooldown > SQUAD_TICK ? cooldown - SQUAD_TICK : 0;

    RejoinStragglers(owner, squad);
    UpdateRunestone(owner, squad);
}

void spell_azshara_gob_squad_heartbeat::RejoinStragglers(Player* owner, std::vector<Creature*> const& squad)
{
    // Not into the air, into a vehicle or to a place the client has not confirmed yet. A flying owner (a flying mount,
    // a flight path) is not run after either: left more than 70 yd behind they wait and are brought when he has landed.
    // An owner in a vehicle (the gyrocopter, a mortar, the rocketway) is waited for where they stand and joined, on
    // foot or brought, when he gets out.
    bool const flying = owner->IsFlying() || owner->IsInFlight();
    bool const riding = owner->GetVehicle() != nullptr;
    bool const noTeleport = flying || riding || owner->IsFalling() || owner->IsBeingTeleported();

    for (Creature* member : squad)
    {
        npc_azshara_gob_squad_member* ai = GetMemberAI(member);
        if (!ai || ai->IsBusy() || member->GetMap() != owner->GetMap())
            continue;

        bool const behind = member->GetExactDist(owner) > SQUAD_REJOIN_DISTANCE;
        if (riding || (flying && behind))
            ai->Hold();
        else if (behind)
        {
            if (!noTeleport)
                ai->Rejoin(owner);
        }
        else
        {
            ai->Release();
            if (!noTeleport && ai->IsStuck(owner))
                ai->Rejoin(owner);
        }
    }
}

// The aura left the owner: death, the flare used again, "Dismissed!", the controller's own checks, the PlayerScript,
// or anything else that takes it off (Unit::RemoveAurasDueToSpell and its kin unapply first and remove the aura
// afterwards, so the aura does not count as removed yet in here). The five go at once in every case.
// At logout and on leaving the map the core has already unsummoned the squad and the owner is no longer in the world.
// Not an end: the aura staying while its application is taken off for a while. That happens to an area aura while
// its owner is banished (UnitAura::FillTargetMap gives it no targets under UNIT_STATE_ISOLATED); the tick rests then
// and goes on afterwards. (A removal by somebody else during a banish looks the same in here; the goblins' own
// check sends them away 3 s later.)
void spell_azshara_gob_squad_heartbeat::AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
{
    Player* owner = GetTarget()->ToPlayer();
    if (!owner || !owner->IsInWorld())
        return;

    if (!GetAura()->IsRemoved() && owner->IsAlive() && owner->HasUnitState(UNIT_STATE_ISOLATED)
        && GetTargetApplication()->GetRemoveMode() != AURA_REMOVE_BY_DEATH)
        return;

    AbortRunestone(owner);
    DespawnSquadMembers(owner);
}

// Ticker Required 14485: the runestone event.
// Sourced (Wowhead 2010-11-23 and its reply, 2011-11-20, 2013-07-12; the wiki's quest page): with the squad out, go to
// a Spitelash Runestone; the squad waits until the naga within about 30 yd of it are dead; Patch orders ("Ticker, blow
// this thing."), Ticker answers "On it.", sets the charge ("Almost done.", "It's set. Get clear!") while naga come to
// defend the stone - their kills count for Extermination -; the stone blows up and counts. Three runestones.
// From the spell data: 69417 Exploding Runestone (knockback 10 yd, explosion), 69418 Runestone Remains Aura (60 s) and
// 69432 Spitelash Runestone Credit (credit 36843 to the caster's master and his group).
// "Bring Ticker into the ruins and cover him as he sets up bombs at 3 of the Spitelash Runestones" (the quest's log
// text), "then head for the next one" (2013-07-12): three different stones. A stone a player has had counted is
// remembered for him (below) and does not start the event for him again; Patch says "Lead the way." there.
// Ours: the distances that start and call off the event, 15 s of work, three Spitelash Battlemasters 22-28 yd out that
// go for Ticker, the 3 s fuse; a blown stone is gone for the minute its remains smoke (the Runestone Rubble objects
// 200284-200289 of the client data are not built) and closed to everybody for that time, as it is while another
// squad's Ticker works on it; any of the ten runestones serves (six have a Runestone Bunny column; at the other four a
// bunny is summoned for the explosion).

// The runestones each character has had counted for Ticker Required: character guid -> gameobject spawn guids.
// Kept here and not on the controller, which goes with every flare, death and "Dismissed!". Cleared when the quest
// leaves the log. It outlives a logout; a server restart loses it, after which the stones already counted would serve
// again for what is left of the three. Map threads and the login thread both use it.
static std::mutex DoneRunestonesLock;
static std::unordered_map<uint32, std::vector<uint32>> DoneRunestones;

static bool IsRunestoneDone(Player* player, GameObject* stone)
{
    std::lock_guard<std::mutex> guard(DoneRunestonesLock);
    auto itr = DoneRunestones.find(player->GetGUID().GetCounter());
    if (itr == DoneRunestones.end())
        return false;
    return std::find(itr->second.begin(), itr->second.end(), stone->GetDBTableGUIDLow()) != itr->second.end();
}

static void SetRunestoneDone(Player* player, GameObject* stone)
{
    std::lock_guard<std::mutex> guard(DoneRunestonesLock);
    std::vector<uint32>& done = DoneRunestones[player->GetGUID().GetCounter()];
    if (std::find(done.begin(), done.end(), stone->GetDBTableGUIDLow()) == done.end())
        done.push_back(stone->GetDBTableGUIDLow());
}

static void ClearDoneRunestones(Player* player)
{
    std::lock_guard<std::mutex> guard(DoneRunestonesLock);
    DoneRunestones.erase(player->GetGUID().GetCounter());
}

bool spell_azshara_gob_squad_heartbeat::TimerPassed()
{
    if (_timer > SQUAD_TICK)
    {
        _timer -= SQUAD_TICK;
        return false;
    }
    _timer = 0;
    return true;
}

// The Runestone Bunnies of a stone: the column of three up its axis and the one on the ground beside it
static void GetRunestoneBunnies(GameObject* stone, std::vector<Creature*>& bunnies)
{
    std::list<Creature*> nearby;
    stone->GetCreatureListWithEntryInGrid(nearby, NPC_RUNESTONE_BUNNY, 20.0f);
    for (Creature* bunny : nearby)
        if (bunny->IsAlive() && bunny->GetExactDist2d(stone) <= RUNESTONE_COLUMN_RANGE)
            bunnies.push_back(bunny);
}

static bool IsRunestoneInRemains(GameObject* stone)
{
    std::vector<Creature*> bunnies;
    GetRunestoneBunnies(stone, bunnies);
    for (Creature* bunny : bunnies)
        if (bunny->HasAura(SPELL_RUNESTONE_REMAINS))
            return true;
    return false;
}

// Another squad's Ticker at work on this stone
static bool IsRunestoneTaken(GameObject* stone, Player* owner)
{
    std::list<Creature*> tickers;
    stone->GetCreatureListWithEntryInGrid(tickers, NPC_TICKER, RUNESTONE_LEASH_RANGE + 10.0f);
    for (Creature* ticker : tickers)
    {
        if (!ticker->IsAlive() || ticker->GetOwnerGUID() == owner->GetGUID())
            continue;

        if (Unit* other = ticker->GetOwner())
            if (spell_azshara_gob_squad_heartbeat* controller = GetController(other))
                if (controller->GetRunestone() == stone->GetGUID())
                    return true;
    }
    return false;
}

static bool HasNagaNear(GameObject* stone)
{
    for (uint32 entry : { uint32(NPC_SPITELASH_BATTLEMASTER), uint32(NPC_SPITELASH_ENCHANTRESS), uint32(NPC_SPITELASH_SERPENT_GUARD), uint32(NPC_SPITELASH_MYRMIDON) })
    {
        std::list<Creature*> naga;
        stone->GetCreatureListWithEntryInGrid(naga, entry, RUNESTONE_CLEAR_RANGE);
        for (Creature* creature : naga)
            if (creature->IsAlive())
                return true;
    }
    return false;
}

void spell_azshara_gob_squad_heartbeat::UpdateRunestone(Player* owner, std::vector<Creature*> const& squad)
{
    Creature* ticker = nullptr;
    for (Creature* member : squad)
        if (member->GetEntry() == NPC_TICKER)
            ticker = member;

    if (_state == RUNESTONE_IDLE)
    {
        if (_retryTimer > SQUAD_TICK)
            _retryTimer -= SQUAD_TICK;
        else
        {
            _retryTimer = 0;
            if (ticker)
                TryStartRunestone(owner, ticker, squad);
        }
        return;
    }

    npc_azshara_gob_squad_member* tickerAI = ticker ? GetMemberAI(ticker) : nullptr;
    GameObject* stone = ObjectAccessor::GetGameObject(*owner, _stoneGUID);

    // Called off: the quest abandoned (or finished by a group member's stone), the stone gone, and, until the charge
    // is set, Ticker dead or gone or the owner off. After "Get clear!" the owner is meant to run and the charge needs
    // nobody.
    if (!stone || !stone->isSpawned() || owner->GetQuestStatus(QUEST_TICKER_REQUIRED) != QUEST_STATUS_INCOMPLETE
        || (_state != RUNESTONE_FUSE && (!tickerAI || !owner->IsWithinDistInMap(stone, RUNESTONE_LEASH_RANGE))))
    {
        AbortRunestone(owner);
        return;
    }

    switch (_state)
    {
        case RUNESTONE_WALK:
        {
            bool const arrived = ticker->GetExactDist(&_plantPos) <= 3.0f;
            if (!arrived && !TimerPassed())
                break;

            if (!arrived && ticker->GetExactDist(&_plantPos) > 10.0f)
            {
                // He could not get there (a stone he cannot path to): not tried again, and the two lines not said
                // again, until the owner has been away from it
                _failedStone = _stoneGUID;
                AbortRunestone(owner);
                break;
            }

            tickerAI->StartWork(stone);
            SummonDefenders(ticker);
            _state = RUNESTONE_PLANT;
            _timer = RUNESTONE_PLANT_TIME;
            _halfWaySaid = false;
            break;
        }
        case RUNESTONE_PLANT:
            if (!_halfWaySaid && _timer <= RUNESTONE_PLANT_TIME / 2)
            {
                _halfWaySaid = true;
                ticker->AI()->Talk(SAY_TICKER_ALMOST_DONE);
            }

            if (!TimerPassed())
                break;

            ticker->AI()->Talk(SAY_TICKER_SET);
            tickerAI->StopPlant();
            _state = RUNESTONE_FUSE;
            _timer = RUNESTONE_FUSE_TIME;
            break;
        case RUNESTONE_FUSE:
            if (!TimerPassed())
                break;

            Detonate(owner, stone);
            break;
        default:
            break;
    }
}

void spell_azshara_gob_squad_heartbeat::TryStartRunestone(Player* owner, Creature* ticker, std::vector<Creature*> const& squad)
{
    if (owner->GetQuestStatus(QUEST_TICKER_REQUIRED) != QUEST_STATUS_INCOMPLETE || owner->IsMounted() || owner->GetVehicle())
        return;

    npc_azshara_gob_squad_member* tickerAI = GetMemberAI(ticker);
    if (!tickerAI || tickerAI->IsBusy() || !ticker->IsWithinDistInMap(owner, 30.0f))
        return;

    // The nearest runestone that stands and has not counted for this player yet
    std::list<GameObject*> stones;
    owner->GetGameObjectListWithEntryInGrid(stones, GO_SPITELASH_RUNESTONE, RUNESTONE_NOTICE_RANGE);
    GameObject* stone = nullptr;
    GameObject* doneStone = nullptr;
    bool failedInRange = false;
    for (GameObject* candidate : stones)
    {
        if (!candidate->isSpawned())
            continue;

        if (candidate->GetGUID() == _failedStone)
        {
            failedInRange = true;
            continue;
        }

        GameObject*& best = IsRunestoneDone(owner, candidate) ? doneStone : stone;
        if (!best || owner->GetExactDist(candidate) < owner->GetExactDist(best))
            best = candidate;
    }

    if (!failedInRange)
        _failedStone.Clear();

    // A fight of the squad's own, not the combat flag: a goblin carries that for his owner's fights too
    bool fighting = owner->IsInCombat();
    for (Creature* member : squad)
        if (npc_azshara_gob_squad_member* ai = GetMemberAI(member))
            fighting |= ai->IsFighting();

    if (!stone)
    {
        // Only a stone that has counted already: Patch says so, once per visit, instead of the squad standing silent
        if (!doneStone)
            _doneStoneTold.Clear();
        else if (doneStone->GetGUID() != _doneStoneTold && !fighting)
        {
            _doneStoneTold = doneStone->GetGUID();
            for (Creature* member : squad)
                if (member->GetEntry() == NPC_PATCH && member->IsAIEnabled && member->IsWithinDistInMap(owner, 30.0f))
                    member->AI()->Talk(SAY_PATCH_READY);
        }
        return;
    }

    if (IsRunestoneInRemains(stone) || IsRunestoneTaken(stone, owner))
        return;

    // "The Gob Squad will just stand there waiting until you do": no fight going on and no naga left around the stone
    if (fighting || HasNagaNear(stone))
        return;

    // Ticker's place: the Runestone Bunny that stands on the ground beside the stone (the others are on its axis);
    // at a stone without bunnies, 2 yd from it on the owner's side
    std::vector<Creature*> bunnies;
    GetRunestoneBunnies(stone, bunnies);
    Creature* ground = nullptr;
    float off = 0.5f;
    for (Creature* bunny : bunnies)
        if (bunny->GetExactDist2d(stone) > off)
        {
            off = bunny->GetExactDist2d(stone);
            ground = bunny;
        }

    if (ground)
        _plantPos = ground->GetPosition();
    else
    {
        float const angle = stone->GetAbsoluteAngle(owner);
        float const x = stone->GetPositionX() + 2.0f * std::cos(angle);
        float const y = stone->GetPositionY() + 2.0f * std::sin(angle);
        float z = owner->GetMapHeight(x, y, owner->GetPositionZ() + 2.0f);
        if (z <= INVALID_HEIGHT || std::fabs(z - owner->GetPositionZ()) > 10.0f)
            z = owner->GetPositionZ();
        _plantPos.Relocate(x, y, z, 0.0f);
    }

    _stoneGUID = stone->GetGUID();
    _state = RUNESTONE_WALK;
    _timer = RUNESTONE_WALK_TIME;

    for (Creature* member : squad)
        if (member->GetEntry() == NPC_PATCH && member->IsAIEnabled)
            member->AI()->Talk(SAY_PATCH_ORDER);

    ticker->AI()->Talk(SAY_TICKER_ON_IT);
    tickerAI->StartPlant(_plantPos);
}

// What the player sees: three Spitelash Battlemasters come running from 22-28 yd out and go for Ticker
void spell_azshara_gob_squad_heartbeat::SummonDefenders(Creature* ticker)
{
    float const start = frand(0.0f, float(2 * M_PI));
    for (uint32 i = 0; i < RUNESTONE_DEFENDERS; ++i)
    {
        Position pos = ticker->GetFirstCollisionPosition(frand(22.0f, 28.0f), start + i * float(2 * M_PI / RUNESTONE_DEFENDERS));
        TempSummon* defender = ticker->SummonCreature(NPC_SPITELASH_BATTLEMASTER, pos, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, Milliseconds(RUNESTONE_DEFENDER_TIME));
        if (!defender)
            continue;

        _defenders.push_back(defender->GetGUID());
        if (defender->IsAIEnabled)
            defender->AI()->AttackStart(ticker);
    }
}

// What the player sees: the stone goes up (players within 10 yd are thrown back) and is gone, its remains smoke for a
// minute, then it stands again; the quest counts one runestone, for the owner and for the group members with him who
// have not had this stone counted before; it does not count for them a second time. The defenders still alive fight on; one that is out of combat for
// 30 s leaves.
void spell_azshara_gob_squad_heartbeat::Detonate(Player* owner, GameObject* stone)
{
    std::vector<Creature*> bunnies;
    GetRunestoneBunnies(stone, bunnies);
    if (bunnies.empty())
    {
        // One of the four runestones without a bunny column: a bunny for the explosion, gone after the remains
        Position pos = stone->GetPosition();
        pos.m_positionZ += 2.0f;
        if (TempSummon* bunny = stone->SummonCreature(NPC_RUNESTONE_BUNNY, pos, TEMPSUMMON_TIMED_DESPAWN, 65s))
            bunnies.push_back(bunny);
    }

    // One knockback, from the bunny on the ground beside the stone (the one furthest off its axis); the remains on all
    Creature* blast = nullptr;
    for (Creature* bunny : bunnies)
        if (!blast || bunny->GetExactDist2d(stone) > blast->GetExactDist2d(stone))
            blast = bunny;

    for (Creature* bunny : bunnies)
    {
        if (bunny == blast)
            bunny->CastSpell(bunny, SPELL_EXPLODING_RUNESTONE, true);
        bunny->CastSpell(bunny, SPELL_RUNESTONE_REMAINS, true);
    }

    // The credit, player by player: the owner and the group members with him who have the quest open and have not had
    // this stone counted. Spitelash Runestone Credit 69432 is not cast for it: it credits the caster's master and his
    // whole group at once, also a member whose own squad already blew this stone.
    std::vector<Player*> credited;
    credited.push_back(owner);
    if (Group* group = owner->GetGroup())
    {
        for (GroupReference* itr = group->GetFirstMember(); itr != nullptr; itr = itr->next())
            if (Player* member = itr->GetSource())
                if (member != owner && member->IsAtGroupRewardDistance(owner))
                    credited.push_back(member);
    }

    for (Player* player : credited)
    {
        if (player->GetQuestStatus(QUEST_TICKER_REQUIRED) != QUEST_STATUS_INCOMPLETE || IsRunestoneDone(player, stone))
            continue;

        SetRunestoneDone(player, stone);
        player->KilledMonsterCredit(NPC_RUNESTONE_BUNNY);
    }

    std::vector<Creature*> squad;
    GetSquad(owner, squad, true);
    for (Creature* member : squad)
        if (npc_azshara_gob_squad_member* ai = GetMemberAI(member))
            if (member->GetEntry() == NPC_PATCH && !ai->IsFighting())
                member->AI()->Talk(SAY_PATCH_READY);

    // The stone is gone while its remains smoke (a bunny it summoned above stays its 65 s)
    stone->SetRespawnTime(RUNESTONE_GONE_TIME);
    stone->SetLootState(GO_JUST_DEACTIVATED);

    _defenders.clear();
    _stoneGUID.Clear();
    _state = RUNESTONE_IDLE;
    _retryTimer = RUNESTONE_RETRY_TIME;
}

// No credit; Ticker comes back to the squad; a defender that is in no fight goes, one that is fighting is left to it
// and leaves 30 s after its fight
void spell_azshara_gob_squad_heartbeat::AbortRunestone(Player* owner)
{
    if (_state == RUNESTONE_IDLE)
        return;

    _state = RUNESTONE_IDLE;
    _stoneGUID.Clear();
    _retryTimer = RUNESTONE_RETRY_TIME;

    if (!owner->IsInWorld() || owner->GetMapId() != MAP_KALIMDOR)
    {
        // The defenders leave by themselves, 30 s after their fight
        _defenders.clear();
        return;
    }

    std::vector<Creature*> squad;
    GetSquad(owner, squad, false);
    for (Creature* member : squad)
        if (member->GetEntry() == NPC_TICKER)
            if (npc_azshara_gob_squad_member* ai = GetMemberAI(member))
                ai->StopPlant();

    for (ObjectGuid const& guid : _defenders)
    {
        Creature* defender = ObjectAccessor::GetCreature(*owner, guid);
        if (!defender || !defender->IsAlive() || defender->GetEntry() != NPC_SPITELASH_BATTLEMASTER)
            continue;

        if (defender->IsInCombat() || defender->GetVictim())
            continue;

        defender->DespawnOrUnsummon();
    }
    _defenders.clear();
}

// 69310 - Gob Squad Flare (item 49629, the start item of the five Eldarath quests)
// "Signals the Gob Squad to parachute in and come to your aid": a flare on the ground within 30 yd, castable in the
// Ruins of Eldarath only (the spell's area group; not inside the Temple of Zin-Malor). Its dummy effect had no handler
// and the five summons 69309 / 69311-69314 no caster.
// What the player sees: flare smoke at the spot, five goblins come down on parachutes around it, Patch reports.
// The summons are made as their spells make them (Spell::EffectSummonType -> SummonGuardian for SummonProperties 2541),
// only in the air above the flare instead of on the ground.
// Ours: using the flare with a squad out replaces it (sourced only as "summon the Squad again"); a player without one of
// the five quests in his log gets no squad.
class spell_azshara_gob_squad_flare : public SpellScript
{
    PrepareSpellScript(spell_azshara_gob_squad_flare);

    SpellCastResult CheckCast()
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player || !HasSquadQuest(player))
            return SPELL_FAILED_DONT_REPORT;
        return SPELL_CAST_OK;
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster()->ToPlayer();
        WorldLocation const* dest = GetExplTargetDest();
        SummonPropertiesEntry const* properties = sSummonPropertiesStore.LookupEntry(SUMMON_PROPERTIES_GOB_SQUAD);
        if (!player || !dest || !properties || !player->IsInWorld())
            return;

        // Whatever is left of an earlier squad goes first: with or without its aura, near or far, alive or dead
        EndSquad(player);

        uint32 index = 0;
        for (MemberInfo const& info : Members)
        {
            float const angle = float(2 * M_PI / 5) * index++;
            float const x = dest->GetPositionX() + 2.5f * std::cos(angle);
            float const y = dest->GetPositionY() + 2.5f * std::sin(angle);
            float ground = player->GetMapHeight(x, y, dest->GetPositionZ() + 2.0f);
            if (ground <= INVALID_HEIGHT || std::fabs(ground - dest->GetPositionZ()) > 6.0f)
                ground = dest->GetPositionZ();

            // Under a roof or an arch there is no sky to come from: he appears at the spot
            bool const openSky = player->GetMap()->isInLineOfSight(x, y, ground + 2.0f, x, y, ground + DROP_HEIGHT, player->GetPhaseMask(), VMAP::ModelIgnoreFlags::Nothing);
            float const z = openSky ? ground + DROP_HEIGHT : ground + 0.5f;

            Position pos;
            pos.Relocate(x, y, z, 0.0f);
            pos.SetOrientation(pos.GetAbsoluteAngle(player));
            player->GetMap()->SummonCreature(info.Entry, pos, properties, 0ms, player, info.SummonSpell);
        }

        player->CastSpell(player, SPELL_MASTER_HEARTBEAT, true);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_azshara_gob_squad_flare::CheckCast);
        OnEffectHit += SpellEffectFn(spell_azshara_gob_squad_flare::HandleDummy, EFFECT_1, SPELL_EFFECT_DUMMY);
    }
};

// The owner's side of the squad's lifetime, at the moment it happens: the last of the five quests leaving the log
// (hand-in or abandon) and leaving Azshara. The controller's tick would see the same a second later. A heartbeat that
// came back from the character's save is taken off at login (the squad went at logout). The runestones counted for
// Ticker Required are forgotten when that quest leaves the log.
class player_azshara_gob_squad : public PlayerScript
{
public:
    player_azshara_gob_squad() : PlayerScript("player_azshara_gob_squad") { }

    // Also runs at a hand-in (RewardQuest -> RemoveActiveQuest); the quest has left the log by then
    void OnQuestAbandoned(Player* player, Quest const* quest) override
    {
        if (quest && quest->GetQuestId() == QUEST_TICKER_REQUIRED)
            ClearDoneRunestones(player);

        if (quest && IsSquadQuest(quest->GetQuestId()) && !HasSquadQuest(player))
            EndSquad(player);
    }

    void OnQuestRewarded(Player* player, Quest const* quest) override
    {
        if (quest && quest->GetQuestId() == QUEST_TICKER_REQUIRED)
            ClearDoneRunestones(player);

        if (quest && IsSquadQuest(quest->GetQuestId()) && !HasSquadQuest(player))
            EndSquad(player);
    }

    void OnUpdateZone(Player* player, uint32 newZone, uint32 /*newArea*/) override
    {
        if (newZone != ZONE_AZSHARA && player->GetOwnedAura(SPELL_MASTER_HEARTBEAT))
            EndSquad(player);
    }

    void OnLogin(Player* player) override
    {
        player->RemoveOwnedAura(SPELL_MASTER_HEARTBEAT);

        // A record whose quest left the log while the hooks above could not see it
        if (player->GetQuestStatus(QUEST_TICKER_REQUIRED) != QUEST_STATUS_INCOMPLETE)
            ClearDoneRunestones(player);
    }
};
} // namespace AzsharaGobSquad

using namespace AzsharaGobSquad;

void AddSC_azshara_c2()
{
    new creature_script<npc_azshara_gob_squad_member>("npc_azshara_gob_squad_member");
    new aura_script<spell_azshara_gob_squad_heartbeat>(HeartbeatScriptName);
    new spell_script<spell_azshara_gob_squad_flare>("spell_azshara_gob_squad_flare");
    new player_azshara_gob_squad();
}

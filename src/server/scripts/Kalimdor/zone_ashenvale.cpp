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

/* ScriptData
SDName: Ashenvale
SD%Complete: 90
SDComment: Quest support: 6544, 6482, 6641, 13808 (second summon), 13871
SDCategory: Ashenvale Forest
EndScriptData */

/* ContentData
npc_ashenvale_escortAI (base: the escort quests fail on the escort's death, the party wandering off or the starter logging out)
npc_torek
npc_splintertree_raider
npc_ruul_snowhoof
npc_muglash
go_naga_brazier
player_ashenvale_escort_login
spell_ashenvale_summon_krokk
npc_kargathia_assassin_controller
EndContentData */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedEscortAI.h"
#include "SpellScript.h"
#include "Player.h"
#include "Group.h"
#include "GroupMgr.h"
#include "Chat.h"
#include "ObjectMgr.h"
#include "TemporarySummon.h"
#include "WorldPacket.h"
#include "WorldSession.h"
#include "Map.h"
#include <map>

/*####
# npc_ashenvale_escortAI
#
# Plan ruling R6 (Ashenvale pass, 2026-11-21): each escort here fails its own quest. npc_escortAI's JustDied fails only while
# STATE_ESCORT_JUMPING (never set by these walks) and its far check despawns without failing, so the quest stayed incomplete
# until abandoned. The core gap is listed in internal notes _core-issues.md; this base does it for the three Ashenvale escorts:
# - the escort dies: the quest fails for the starter and the group members on this map who hold it incomplete;
# - not in combat, the starter is not found (logout) or neither he nor a group member is within 50 yd: same, then despawn;
# - a starter who logged out gets the fail at his next login (player_ashenvale_escort_login) unless his escort still runs.
# A quest already complete is never failed (Player::FailQuest overwrites COMPLETE).
####*/

struct npc_ashenvale_escortAI : public npc_escortAI
{
    explicit npc_ashenvale_escortAI(Creature* creature) : npc_escortAI(creature)
    {
        SetDespawnAtFar(false); // the party check below replaces the base one
    }

    void StartQuestEscort(Player* player, Quest const* quest, bool run)
    {
        _questId = quest->GetQuestId();
        _starterGUID = player->GetGUID();
        _groupLowGuid = player->GetGroup() ? player->GetGroup()->GetGUID().GetCounter() : 0;
        _partyCheckTimer = 1000;
        _partyCheck = true;
        Start(true, run, player->GetGUID(), quest);
        _questOpen = HasEscortState(STATE_ESCORT_ESCORTING);
    }

    // The quest is done (credit given): nothing fails it any more; the party check may still send the escort home.
    void CloseQuest() { _questOpen = false; }
    // Stop the party check (an escort playing its own ending after the path).
    void StopPartyCheck() { _partyCheck = false; }

    // True while this escort can still complete the quest for that player (his own escort or his group's).
    bool KeepsQuestFor(Player* player)
    {
        if (!_questOpen || !HasEscortState(STATE_ESCORT_ESCORTING) || !me->IsAlive())
            return false;
        if (player->GetGUID() == _starterGUID)
            return true;
        Group* group = player->GetGroup();
        return group && _groupLowGuid && group->GetGUID().GetCounter() == _groupLowGuid;
    }

    uint32 GetEscortQuestId() const { return _questId; }

    void FailQuestForParty()
    {
        if (!_questOpen)
            return;
        _questOpen = false;

        uint32 const questId = _questId;
        auto failOne = [this, questId](Player* member)
        {
            if (member && member->IsInWorld() && member->IsInMap(me) && member->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE)
                member->FailQuest(questId);
        };

        Player* starter = ObjectAccessor::GetPlayer(*me, _starterGUID);
        Group* group = starter ? starter->GetGroup() : (_groupLowGuid ? sGroupMgr->GetGroupByGUID(_groupLowGuid) : nullptr);
        if (group)
            for (GroupReference* ref = group->GetFirstMember(); ref; ref = ref->next())
                failOne(ref->GetSource());
        failOne(starter);
    }

    // Cleanup of the script's own helpers when the escort ends badly (death, party gone).
    virtual void OnEscortAborted() { }

    void JustDied(Unit* /*killer*/) override
    {
        if (HasEscortState(STATE_ESCORT_ESCORTING))
        {
            FailQuestForParty();
            OnEscortAborted();
        }
    }

    void JustAppeared() override
    {
        _questOpen = false;
        _partyCheck = true;
        npc_escortAI::JustAppeared();
    }

    void UpdateAI(uint32 diff) override
    {
        if (_partyCheck && HasEscortState(STATE_ESCORT_ESCORTING) && !me->GetVictim() && !HasEscortState(STATE_ESCORT_RETURNING))
        {
            if (_partyCheckTimer <= diff)
            {
                _partyCheckTimer = 1000;
                if (!PartyInRange())
                {
                    TC_LOG_DEBUG("scripts", "Ashenvale escort %u: escort player / group too far or gone, quest %u fails", me->GetEntry(), _questId);
                    FailQuestForParty();
                    OnEscortAborted();
                    me->DespawnOrUnsummon();
                    return;
                }
            }
            else
                _partyCheckTimer -= diff;
        }

        npc_escortAI::UpdateAI(diff);
    }

private:
    // As npc_escortAI::IsPlayerOrGroupInRange: the starter must be on the map, and he or a group member within range.
    bool PartyInRange()
    {
        Player* starter = ObjectAccessor::GetPlayer(*me, _starterGUID);
        if (!starter)
            return false;
        if (Group* group = starter->GetGroup())
        {
            for (GroupReference* ref = group->GetFirstMember(); ref; ref = ref->next())
                if (Player* member = ref->GetSource())
                    if (member->IsInMap(me) && me->IsWithinDistInMap(member, GetMaxPlayerDistance()))
                        return true;
            return false;
        }
        return me->IsWithinDistInMap(starter, GetMaxPlayerDistance());
    }

    uint32 _questId = 0;
    ObjectGuid _starterGUID;
    ObjectGuid::LowType _groupLowGuid = 0;
    uint32 _partyCheckTimer = 1000;
    bool _questOpen = false;
    bool _partyCheck = true;
};

/*####
# npc_torek (6544 Torek's Assault)
#
# Seen by the player (wiki Notes, comments 2006-2024, both TDBs' SmartAI): Torek sits with three Splintertree Raiders and says
# ambient lines; on accept "Everyone ready?", the raiders stand up and run with him ("Ok, let's move out!"), fight beside him,
# "For the Horde!" at times on aggro; at the outpost's back Duriel Moonfire runs in with two guards and yells; "Silverwing is
# ours!" gives the credit; he stays 60 s and leaves with the raiders. His death fails the quest. Faction stays 83 as both TDBs
# (the escort faction 113 the script used is neutral to the Silverwing defenders: they never fought him).
####*/

enum TorekSays
{
    SAY_READY                  = 0,
    SAY_MOVE                   = 1,
    SAY_PREPARE                = 2,
    SAY_WIN                    = 3,
    SAY_END                    = 4,
    SAY_TOREK_AGGRO            = 5,
    SAY_TOREK_AMBIENT          = 6,

    SAY_DURIEL_SUMMONED        = 0,
    SAY_RAIDER_ENRAGE          = 0,
};

enum TorekSpells
{
    SPELL_REND                  = 11977,
    SPELL_THUNDERCLAP           = 8078,
    SPELL_RAIDER_ENRAGE         = 8599,
};

enum TorekMisc
{
    QUEST_TOREK_ASSULT          = 6544,

    ENTRY_SPLINTERTREE_RAIDER   = 12859,
    ENTRY_DURIEL                = 12860,
    ENTRY_SILVERWING_SENTINEL   = 12896,
    ENTRY_SILVERWING_WARRIOR    = 12897,

    ACTION_RAIDER_LEAVE         = 1,
};

float const TorekRaiderSearchRange = 15.0f;
float const TorekRaiderFollowDist  = 2.5f;
float const DurielGroupAggroRange  = 40.0f; // OURS: the nearest hostile within 40 yd of the door, else Torek
// OURS: the raiders walk behind Torek, left, middle and right (the TDB angles 45/315/360 read as radians in this core).
float const TorekRaiderFollowAngle[3] = { float(M_PI) * 0.75f, float(M_PI), float(M_PI) * 1.25f };

class npc_torek : public CreatureScript
{
    public:

        npc_torek() : CreatureScript("npc_torek")
        {
        }

        struct npc_torekAI : public npc_ashenvale_escortAI
        {
            npc_torekAI(Creature* creature) : npc_ashenvale_escortAI(creature) { }

            uint32 Rend_Timer;
            uint32 Thunderclap_Timer;
            uint32 AmbientTimer = urand(5000, 10000);
            GuidList Raiders;
            ObjectGuid DurielGUID;
            bool VictoryPending = false;
            bool DurielKilled = false;

            void SummonDurielGroup()
            {
                /// @todo verify location and creatures amount.
                DurielGUID.Clear();
                me->SummonCreature(ENTRY_DURIEL, 1776.73f, -2049.06f, 109.83f, 1.54f, TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 25000ms);
                me->SummonCreature(ENTRY_SILVERWING_SENTINEL, 1774.64f, -2049.41f, 109.83f, 1.40f, TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 25000ms);
                me->SummonCreature(ENTRY_SILVERWING_WARRIOR, 1778.73f, -2049.50f, 109.83f, 1.67f, TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 25000ms);
            }

            void SummonedCreatureDies(Creature* summoned, Unit* /*killer*/) override
            {
                if (summoned->GetGUID() == DurielGUID)
                    DurielKilled = true;
            }

            // "Silverwing is ours!", the credit and the walk on - once Duriel is killed (comments 2007-03-20 [+5],
            // 2008-02-05 [+1]: "After defeating them, Torek ordered me to report"; both TDBs credit on reaching wp 20).
            void ClaimVictory(Player* player)
            {
                VictoryPending = false;
                SetEscortPaused(false);
                Talk(SAY_WIN, player);
                SetRun(false); // both TDBs: run off at the balcony
                player->GroupEventHappens(QUEST_TOREK_ASSULT, me);
                CloseQuest();
            }

            bool DurielAlive() const
            {
                Creature* duriel = DurielGUID ? ObjectAccessor::GetCreature(*me, DurielGUID) : nullptr;
                return duriel && duriel->IsAlive();
            }

            void WaypointReached(uint32 waypointId) override
            {
                if (Player* player = GetPlayerForEscort())
                {
                    switch (waypointId)
                    {
                        case 1:
                            Talk(SAY_MOVE, player);
                            break;
                        case 8:
                            Talk(SAY_PREPARE, player);
                            break;
                        case 19:
                            SummonDurielGroup();
                            break;
                        case 20:
                            if (DurielKilled)
                                ClaimVictory(player);
                            else
                            {
                                VictoryPending = true; // waits here (paused) until she is killed
                                SetEscortPaused(true);
                            }
                            break;
                        case 21:
                            Talk(SAY_END, player);
                            break;
                    }
                }

                if (waypointId == 22) // last point: the raiders leave with him (both TDBs: data 2 2 -> despawn 1 s)
                    DismissRaiders();
            }

            void Reset() override
            {
                Rend_Timer = 5000;
                Thunderclap_Timer = 8000;
                if (!HasEscortState(STATE_ESCORT_ESCORTING))
                {
                    Raiders.clear();
                    DurielGUID.Clear();
                    VictoryPending = false;
                    DurielKilled = false;
                }
            }

            void JustEngagedWith(Unit* who) override
            {
                if (urand(0, 1)) // both TDBs: 50 % on aggro
                    Talk(SAY_TOREK_AGGRO, who);
            }

            void JustSummoned(Creature* summoned) override
            {
                if (summoned->GetEntry() == ENTRY_DURIEL)
                {
                    DurielGUID = summoned->GetGUID();
                    summoned->AI()->Talk(SAY_DURIEL_SUMMONED);
                }
                // both TDBs summon the group with no target; sources: they attack whoever is nearest, often the player
                Unit* target = summoned->SelectNearestTarget(DurielGroupAggroRange);
                summoned->AI()->AttackStart(target ? target : me);
            }

            void GatherRaiders()
            {
                Raiders.clear();
                std::list<Creature*> raiders;
                me->GetCreatureListWithEntryInGrid(raiders, ENTRY_SPLINTERTREE_RAIDER, TorekRaiderSearchRange);
                uint8 index = 0;
                for (Creature* raider : raiders)
                {
                    if (!raider->IsAlive() || raider->IsInCombat() || index >= 3)
                        continue;
                    raider->AI()->SetGUID(me->GetGUID(), index++);
                    Raiders.push_back(raider->GetGUID());
                }
            }

            void DismissRaiders()
            {
                for (ObjectGuid const& guid : Raiders)
                    if (Creature* raider = ObjectAccessor::GetCreature(*me, guid))
                        if (raider->IsAlive())
                            raider->AI()->DoAction(ACTION_RAIDER_LEAVE);
                Raiders.clear();
            }

            void OnEscortAborted() override
            {
                DismissRaiders();
            }

            void UpdateEscortAI(uint32 const diff) override
            {
                if (VictoryPending)
                {
                    if (DurielKilled)
                    {
                        if (Player* player = GetPlayerForEscort())
                            ClaimVictory(player);
                    }
                    // she reset and despawned alive (25 s out of combat): no credit without the kill - the defenders come
                    // in again by the door (OURS)
                    else if (!DurielAlive() && !me->IsInCombat())
                        SummonDurielGroup();
                }

                // both TDBs: ambient lines every 20-30 s while he waits for a raid (event phase 1 until the quest is taken)
                if (!HasEscortState(STATE_ESCORT_ESCORTING) && !me->IsInCombat())
                {
                    if (AmbientTimer <= diff)
                    {
                        Talk(SAY_TOREK_AMBIENT);
                        AmbientTimer = urand(20000, 30000);
                    }
                    else
                        AmbientTimer -= diff;
                }

                if (!UpdateVictim())
                    return;

                if (Rend_Timer <= diff)
                {
                    DoCastVictim(SPELL_REND);
                    Rend_Timer = 20000;
                } else Rend_Timer -= diff;

                if (Thunderclap_Timer <= diff)
                {
                    DoCast(me, SPELL_THUNDERCLAP);
                    Thunderclap_Timer = 30000;
                } else Thunderclap_Timer -= diff;

                DoMeleeAttackIfReady();
            }
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new npc_torekAI(creature);
        }

        bool OnQuestAccept(Player* player, Creature* creature, Quest const* quest) override
        {
            if (quest->GetQuestId() == QUEST_TOREK_ASSULT)
            {
                if (npc_torekAI* torekAI = CAST_AI(npc_torekAI, creature->AI()))
                {
                    creature->AI()->Talk(SAY_READY, player);
                    torekAI->StartQuestEscort(player, quest, true);
                    if (torekAI->HasEscortState(STATE_ESCORT_ESCORTING))
                        torekAI->GatherRaiders();
                }
            }

            return true;
        }
};

/*####
# npc_splintertree_raider (Torek's three raiders)
#
# Kneel at the camp (template addon). Called by Torek (SetGUID): stand, follow him, fight what he fights; after a fight they go
# back to following him, not home (the home position moves with them, as the TDBs' "OOC - set home position" every 1 s, or
# they would leash ~200 yd from the camp). Enrage at 30 % as their old SmartAI rows. Torek's end, death or failure despawns them;
# they respawn kneeling at the camp.
####*/

struct npc_splintertree_raider : public ScriptedAI
{
    npc_splintertree_raider(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _homeTimer = 1000;
        _enraged = false;
    }

    void JustAppeared() override
    {
        _torekGUID.Clear();
        ScriptedAI::JustAppeared();
    }

    void SetGUID(ObjectGuid guid, int32 id) override
    {
        _torekGUID = guid;
        _followAngle = TorekRaiderFollowAngle[std::min<int32>(std::max<int32>(id, 0), 2)];
        me->SetStandState(UNIT_STAND_STATE_STAND);
        me->SetReactState(REACT_AGGRESSIVE);
        FollowTorek();
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_RAIDER_LEAVE)
        {
            _torekGUID.Clear();
            me->DespawnOrUnsummon(1000);
        }
    }

    Creature* GetTorek() const
    {
        if (!_torekGUID)
            return nullptr;
        Creature* torek = ObjectAccessor::GetCreature(*me, _torekGUID);
        return torek && torek->IsAlive() ? torek : nullptr;
    }

    void FollowTorek()
    {
        if (Creature* torek = GetTorek())
        {
            me->GetMotionMaster()->Clear(false);
            me->GetMotionMaster()->MoveFollow(torek, TorekRaiderFollowDist, _followAngle);
        }
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (!GetTorek())
        {
            ScriptedAI::EnterEvadeMode(why);
            return;
        }

        if (!_EnterEvadeMode(why)) // reloads the addon: kneeling again
            return;

        me->SetStandState(UNIT_STAND_STATE_STAND);
        me->SetHomePosition(me->GetPosition());
        FollowTorek();
        Reset();
    }

    void UpdateAI(uint32 diff) override
    {
        if (Creature* torek = GetTorek())
        {
            if (!me->IsInCombat())
            {
                if (_homeTimer <= diff)
                {
                    _homeTimer = 1000;
                    me->SetHomePosition(me->GetPosition());
                    if (me->GetMotionMaster()->GetCurrentMovementGeneratorType() != FOLLOW_MOTION_TYPE)
                        FollowTorek();
                }
                else
                    _homeTimer -= diff;

                if (Unit* victim = torek->GetVictim())
                    if (me->IsValidAttackTarget(victim))
                        AttackStart(victim);
            }
        }

        if (!UpdateVictim())
            return;

        if (!_enraged && HealthBelowPct(30))
        {
            _enraged = true;
            DoCast(me, SPELL_RAIDER_ENRAGE);
            Talk(SAY_RAIDER_ENRAGE);
        }

        DoMeleeAttackIfReady();
    }

private:
    ObjectGuid _torekGUID;
    float _followAngle = float(M_PI);
    uint32 _homeTimer = 1000;
    bool _enraged = false;
};

/*####
# npc_ruul_snowhoof (6482 Freedom to Ruul)
#
# Seen by the player (wiki Notes; comments 2006-2019; both TDBs): a polar bear in the cage (aura 20514 from the template addon),
# untouchable while caged; on accept the cage opens and he walks out; furbolgs fight him (IMMUNE_TO_PC dropped, or no creature
# could pick him as a victim) and two ambushes come; out of the gate he turns tauren, "Thank you for freeing me. Speak with my
# sister in Splintertree. I... I must find a place to rest...", turns bear again and runs off. His death fails the quest.
####*/

enum RuulSnowhoof
{
    NPC_THISTLEFUR_URSA         = 3921,
    NPC_THISTLEFUR_TOTEMIC      = 3922,
    NPC_THISTLEFUR_PATHFINDER   = 3926,

    QUEST_FREEDOM_TO_RUUL       = 6482,

    GO_CAGE                     = 178147,

    SPELL_RUUL_SHAPECHANGE      = 20514,
    SAY_RUUL_FAREWELL           = 0,
    POINT_RUUL_LEAVE            = 100,
    FACTION_RUUL_ESCORT         = 113, // hostile to the Thistlefur (82) both ways; friendly to both player teams
};

uint32 const RuulBearAgainDelay  = 6000; // OURS: tauren while he speaks, then the bear again
uint32 const RuulDespawnDelay    = 4000; // OURS: runs ~20 yd off, then gone
float const  RuulRunOffDistance  = 20.0f;
// OURS: an ambusher left standing (failed run) goes after 2 min out of combat; was DEAD_DESPAWN (stayed for good, piled up)
Milliseconds const RuulAmbushLife = 120000ms;

Position const RuulSnowhoofSummonsCoord[6] =
{
    {3449.218018f, -587.825073f, 174.978867f, 4.714445f},
    {3446.384521f, -587.830872f, 175.186279f, 4.714445f},
    {3444.218994f, -587.835327f, 175.380600f, 4.714445f},
    {3508.344482f, -492.024261f, 186.929031f, 4.145029f},
    {3506.265625f, -490.531006f, 186.740128f, 4.239277f},
    {3503.682373f, -489.393799f, 186.629684f, 4.349232f}
};

class npc_ruul_snowhoof : public CreatureScript
{
    public:
        npc_ruul_snowhoof() : CreatureScript("npc_ruul_snowhoof") { }

        struct npc_ruul_snowhoofAI : public npc_ashenvale_escortAI
        {
            npc_ruul_snowhoofAI(Creature* creature) : npc_ashenvale_escortAI(creature) { }

            uint32 FarewellTimer = 0;
            uint8 FarewellStep = 0;

            void WaypointReached(uint32 waypointId) override
            {
                Player* player = GetPlayerForEscort();
                if (!player)
                    return;

                switch (waypointId)
                {
                    case 0:
                        me->SetUInt32Value(UNIT_FIELD_BYTES_1, 0);
                        if (GameObject* Cage = me->FindNearestGameObject(GO_CAGE, 20))
                            Cage->SetGoState(GO_STATE_ACTIVE);
                        break;
                    case 13:
                        me->SummonCreature(NPC_THISTLEFUR_TOTEMIC, RuulSnowhoofSummonsCoord[0], TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, RuulAmbushLife);
                        me->SummonCreature(NPC_THISTLEFUR_URSA, RuulSnowhoofSummonsCoord[1], TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, RuulAmbushLife);
                        me->SummonCreature(NPC_THISTLEFUR_PATHFINDER, RuulSnowhoofSummonsCoord[2], TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, RuulAmbushLife);
                        break;
                    case 19:
                        me->SummonCreature(NPC_THISTLEFUR_TOTEMIC, RuulSnowhoofSummonsCoord[3], TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, RuulAmbushLife);
                        me->SummonCreature(NPC_THISTLEFUR_URSA, RuulSnowhoofSummonsCoord[4], TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, RuulAmbushLife);
                        me->SummonCreature(NPC_THISTLEFUR_PATHFINDER, RuulSnowhoofSummonsCoord[5], TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, RuulAmbushLife);
                        break;
                    case 21:
                        player->GroupEventHappens(QUEST_FREEDOM_TO_RUUL, me);
                        CloseQuest();
                        // the farewell plays out here; the script ends the escort itself (DespawnAtEnd off)
                        StopPartyCheck();
                        SetDespawnAtEnd(false);
                        me->RemoveAurasDueToSpell(SPELL_RUUL_SHAPECHANGE);
                        Talk(SAY_RUUL_FAREWELL, player);
                        FarewellStep = 1;
                        FarewellTimer = RuulBearAgainDelay;
                        break;
                }
            }

            void MovementInform(uint32 moveType, uint32 pointId) override
            {
                // the run-off point is ours, not a waypoint (the base would read past the end of its list)
                if (moveType == POINT_MOTION_TYPE && pointId == POINT_RUUL_LEAVE)
                    return;
                npc_ashenvale_escortAI::MovementInform(moveType, pointId);
            }

            void JustEngagedWith(Unit* /*who*/) override { }

            void Reset() override
            {
                if (HasEscortState(STATE_ESCORT_ESCORTING))
                    return;

                FarewellStep = 0;
                FarewellTimer = 0;
                // caged again: untouchable (this core's respawn reloads npcflags, not unit_flags)
                me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
                if (GameObject* Cage = me->FindNearestGameObject(GO_CAGE, 20))
                    Cage->SetGoState(GO_STATE_READY);
            }

            void EnterEvadeMode(EvadeReason why) override
            {
                npc_ashenvale_escortAI::EnterEvadeMode(why); // RemoveAllAuras: the bear form goes too
                if (FarewellStep != 1 && me->IsAlive() && !me->HasAura(SPELL_RUUL_SHAPECHANGE))
                    DoCast(me, SPELL_RUUL_SHAPECHANGE, true);
            }

            void JustSummoned(Creature* summoned) override
            {
                summoned->AI()->AttackStart(me);
            }

            // The farewell runs here, not in UpdateEscortAI: after the last point's 4 s wait npc_escortAI::UpdateAI returns
            // early on every tick when DespawnAtEnd is off (ScriptedEscortAI.cpp 242-276) and never reaches UpdateEscortAI.
            void UpdateAI(uint32 diff) override
            {
                if (FarewellStep)
                {
                    if (FarewellTimer <= diff)
                    {
                        if (FarewellStep == 1)
                        {
                            DoCast(me, SPELL_RUUL_SHAPECHANGE, true);
                            me->SetWalk(false);
                            Position pos = me->GetNearPosition(RuulRunOffDistance, 0.0f);
                            me->GetMotionMaster()->MovePoint(POINT_RUUL_LEAVE, pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ());
                            FarewellStep = 2;
                            FarewellTimer = RuulDespawnDelay;
                        }
                        else
                        {
                            FarewellStep = 0;
                            me->DespawnOrUnsummon();
                            return;
                        }
                    }
                    else
                        FarewellTimer -= diff;
                }

                npc_ashenvale_escortAI::UpdateAI(diff);
            }
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new npc_ruul_snowhoofAI(creature);
        }

        bool OnQuestAccept(Player* player, Creature* creature, Quest const* quest) override
        {
            if (quest->GetQuestId() == QUEST_FREEDOM_TO_RUUL)
            {
                if (npc_ruul_snowhoofAI* ruulAI = CAST_AI(npc_ruul_snowhoofAI, creature->AI()))
                {
                    creature->SetFaction(FACTION_RUUL_ESCORT);
                    creature->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
                    ruulAI->StartQuestEscort(player, quest, false);
                    if (!ruulAI->HasEscortState(STATE_ESCORT_ESCORTING))
                    {
                        creature->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC);
                        creature->RestoreFaction();
                    }
                }
            }

            return true;
        }
};

/*####
# npc_muglash (6641 Vorsha the Lasher, dossier D-4)
#
# Seen by the player (wiki text list, comments): accept -> walk -> "This is the brazier" -> the player puts it out -> "Now we
# must wait" -> "Be on your guard" + 3 naga -> "Perhaps we will get a moment to rest..." -> "Be on your guard" + 3 naga ->
# "I sense that the great beast draws near..." -> "Look, just at the water's surface!" + Vorsha -> Vorsha dies -> "We have done
# it!" -> gratitude, patrol, return lines -> leaves. Fails when Muglash dies or the party does not follow. The victory needs
# Vorsha's death: if she despawns alive she comes again. Gaps of 10 s between the steps, as the script had (ours / TC).
####*/

enum Muglash
{
    SAY_MUG_START1          = 0,
    SAY_MUG_START2          = 1,
    SAY_MUG_BRAZIER         = 2,
    SAY_MUG_BRAZIER_WAIT    = 3,
    SAY_MUG_ON_GUARD        = 4,
    SAY_MUG_REST            = 5,
    SAY_MUG_DONE            = 6,
    SAY_MUG_GRATITUDE       = 7,
    SAY_MUG_PATROL          = 8,
    SAY_MUG_RETURN          = 9,
    SAY_MUG_BEAST           = 10,
    SAY_MUG_SURFACE         = 11,

    QUEST_VORSHA            = 6641,

    GO_NAGA_BRAZIER         = 178247,

    NPC_WRATH_RIDER         = 3713,
    NPC_WRATH_SORCERESS     = 3717,
    NPC_WRATH_RAZORTAIL     = 3712,

    NPC_WRATH_PRIESTESS     = 3944,
    NPC_WRATH_MYRMIDON      = 3711,
    NPC_WRATH_SEAWITCH      = 3715,

    NPC_VORSHA              = 12940,
    NPC_MUGLASH             = 12717
};

uint32 const MuglashWaveGap = 10000;

Position const FirstNagaCoord[3] =
{
    {3603.504150f, 1122.631104f, 1.635f, 0.0f},         // rider
    {3589.293945f, 1148.664063f, 5.565f, 0.0f},         // sorceress
    {3609.925537f, 1168.759521f, -1.168f, 0.0f}         // razortail
};

Position const SecondNagaCoord[3] =
{
    {3609.925537f, 1168.759521f, -1.168f, 0.0f},        // witch
    {3645.652100f, 1139.425415f, 1.322f, 0.0f},         // priest
    {3583.602051f, 1128.405762f, 2.347f, 0.0f}          // myrmidon
};

Position const VorshaCoord = {3633.056885f, 1172.924072f, -5.388f, 0.0f};

class npc_muglash : public CreatureScript
{
    public:
        npc_muglash() : CreatureScript("npc_muglash") { }

        struct npc_muglashAI : public npc_ashenvale_escortAI
        {
            npc_muglashAI(Creature* creature) : npc_ashenvale_escortAI(creature), Summons(creature) { }

            uint8 WaveId;
            uint32 EventTimer;
            bool IsBrazierExtinguished;
            bool VorshaDead;
            bool Victory;
            SummonList Summons;

            void JustSummoned(Creature* summoned) override
            {
                Summons.Summon(summoned);
                summoned->AI()->AttackStart(me);
            }

            void SummonedCreatureDies(Creature* summoned, Unit* /*killer*/) override
            {
                Summons.Despawn(summoned);
                if (summoned->GetEntry() == NPC_VORSHA)
                {
                    VorshaDead = true;
                    EventTimer = MuglashWaveGap;
                    return;
                }

                if (Summons.empty())
                {
                    if (WaveId == 1)
                        Talk(SAY_MUG_REST);
                    else if (WaveId == 2)
                        Talk(SAY_MUG_BEAST);
                }
            }

            void SummonedCreatureDespawn(Creature* summoned) override
            {
                Summons.Despawn(summoned);
                // Vorsha gone without dying (out-of-combat despawn): she comes again on the next step, no victory
                if (summoned->GetEntry() == NPC_VORSHA && !VorshaDead && WaveId >= 3)
                    WaveId = 2;
            }

            void WaypointReached(uint32 waypointId) override
            {
                if (Player* player = GetPlayerForEscort())
                {
                    switch (waypointId)
                    {
                        case 0:
                            Talk(SAY_MUG_START2, player);
                            break;
                        case 24:
                            Talk(SAY_MUG_BRAZIER, player);

                            if (GameObject* go = GetClosestGameObjectWithEntry(me, GO_NAGA_BRAZIER, INTERACTION_DISTANCE*2))
                            {
                                go->RemoveFlag(GAMEOBJECT_FIELD_FLAGS, GO_FLAG_NOT_SELECTABLE);
                                SetEscortPaused(true);
                            }
                            break;
                        case 25:
                            Talk(SAY_MUG_GRATITUDE);
                            player->GroupEventHappens(QUEST_VORSHA, me);
                            CloseQuest();
                            break;
                        case 26:
                            Talk(SAY_MUG_PATROL);
                            break;
                        case 27:
                            Talk(SAY_MUG_RETURN);
                            break;
                    }
                }
            }

            void Reset() override
            {
                if (HasEscortState(STATE_ESCORT_ESCORTING))
                    return;

                EventTimer = MuglashWaveGap;
                WaveId = 0;
                IsBrazierExtinguished = false;
                VorshaDead = false;
                Victory = false;
                Summons.clear();
                // back home: immune to NPCs again as the template (Start removed it; this core's respawn does not restore it)
                if (me->GetCreatureTemplate()->unit_flags & UNIT_FLAG_IMMUNE_TO_NPC)
                    me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
            }

            void ResetBrazier()
            {
                if (GameObject* go = GetClosestGameObjectWithEntry(me, GO_NAGA_BRAZIER, 30.0f))
                    go->SetFlag(GAMEOBJECT_FIELD_FLAGS, GO_FLAG_NOT_SELECTABLE);
            }

            void OnEscortAborted() override
            {
                if (HasEscortState(STATE_ESCORT_PAUSED))
                    ResetBrazier();
            }

            void DoWaveSummon()
            {
                Player* player = GetPlayerForEscort();
                switch (WaveId)
                {
                    case 1:
                        Talk(SAY_MUG_ON_GUARD, player);
                        me->SummonCreature(NPC_WRATH_RIDER,     FirstNagaCoord[0], TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 60000ms);
                        me->SummonCreature(NPC_WRATH_SORCERESS, FirstNagaCoord[1], TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 60000ms);
                        me->SummonCreature(NPC_WRATH_RAZORTAIL, FirstNagaCoord[2], TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 60000ms);
                        break;
                    case 2:
                        Talk(SAY_MUG_ON_GUARD, player);
                        me->SummonCreature(NPC_WRATH_PRIESTESS, SecondNagaCoord[0], TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 60000ms);
                        me->SummonCreature(NPC_WRATH_MYRMIDON,  SecondNagaCoord[1], TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 60000ms);
                        me->SummonCreature(NPC_WRATH_SEAWITCH,  SecondNagaCoord[2], TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 60000ms);
                        break;
                    case 3:
                        Talk(SAY_MUG_SURFACE);
                        me->SummonCreature(NPC_VORSHA, VorshaCoord, TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, 60000ms);
                        break;
                }
            }

            void UpdateEscortAI(uint32 const diff) override
            {
                // UpdateVictim as the base: picks the next attacker, evades when the fight is over (the escort then walks back
                // to where it started and goes on; paused at the brazier he stays paused)
                if (!UpdateVictim())
                {
                    if (HasEscortState(STATE_ESCORT_PAUSED) && IsBrazierExtinguished && !Victory)
                    {
                        // the next step only once the last wave is gone (dead or despawned)
                        if (VorshaDead || Summons.empty())
                        {
                            if (EventTimer <= diff)
                            {
                                EventTimer = MuglashWaveGap;
                                if (VorshaDead)
                                {
                                    Victory = true;
                                    ResetBrazier();
                                    SetEscortPaused(false);
                                    Talk(SAY_MUG_DONE);
                                }
                                else if (WaveId < 3)
                                {
                                    ++WaveId;
                                    DoWaveSummon();
                                }
                            }
                            else
                                EventTimer -= diff;
                        }
                    }
                    return;
                }
                DoMeleeAttackIfReady();
            }
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new npc_muglashAI(creature);
        }

        bool OnQuestAccept(Player* player, Creature* creature, Quest const* quest) override
        {
            if (quest->GetQuestId() == QUEST_VORSHA)
            {
                if (npc_muglashAI* pEscortAI = CAST_AI(npc_muglashAI, creature->AI()))
                {
                    creature->AI()->Talk(SAY_MUG_START1);
                    creature->SetFaction(113);

                    pEscortAI->StartQuestEscort(player, quest, false);
                    if (!pEscortAI->HasEscortState(STATE_ESCORT_ESCORTING))
                        creature->RestoreFaction();
                }
            }
            return true;
        }
};

class go_naga_brazier : public GameObjectScript
{
    public:
        go_naga_brazier() : GameObjectScript("go_naga_brazier") { }

        bool OnGossipHello(Player* /*player*/, GameObject* go) override
        {
            if (Creature* creature = GetClosestCreatureWithEntry(go, NPC_MUGLASH, INTERACTION_DISTANCE*2))
            {
                if (npc_muglash::npc_muglashAI* pEscortAI = CAST_AI(npc_muglash::npc_muglashAI, creature->AI()))
                {
                    if (pEscortAI->IsBrazierExtinguished || !pEscortAI->HasEscortState(STATE_ESCORT_PAUSED))
                        return true;
                    // still out from an earlier event (the button stays active 10 min, data2 600000): nothing happens and
                    // Muglash waits until it is lit again (comment 2023-11-01 [+32])
                    if (go->GetGoState() != GO_STATE_READY)
                        return true;

                    creature->AI()->Talk(SAY_MUG_BRAZIER_WAIT);

                    pEscortAI->IsBrazierExtinguished = true;
                    pEscortAI->EventTimer = MuglashWaveGap;
                    return false;
                }
            }

            return true;
        }
};

/*####
# player_ashenvale_escort_login
#
# R6, logout: the starter is gone when his escort notices it, so FailQuest cannot reach him then (and OnPlayerLogout runs
# after the save). At login an escort quest still incomplete fails unless its escort is still running for him or his group.
####*/

struct AshenvaleEscortQuest
{
    uint32 QuestId;
    uint32 EscortEntry;
};

AshenvaleEscortQuest const AshenvaleEscortQuests[] =
{
    { QUEST_TOREK_ASSULT,    12858 },
    { QUEST_FREEDOM_TO_RUUL, 12818 },
    { QUEST_VORSHA,          NPC_MUGLASH },
};

class player_ashenvale_escort_login : public PlayerScript
{
    public:
        player_ashenvale_escort_login() : PlayerScript("player_ashenvale_escort_login") { }

        void OnLogin(Player* player) override
        {
            for (AshenvaleEscortQuest const& escort : AshenvaleEscortQuests)
            {
                if (player->GetQuestStatus(escort.QuestId) != QUEST_STATUS_INCOMPLETE)
                    continue;

                bool running = false;
                if (Map* map = player->GetMap())
                {
                    for (auto const& pair : map->GetCreatureBySpawnIdStore())
                    {
                        Creature* creature = pair.second;
                        if (!creature || creature->GetEntry() != escort.EscortEntry || !creature->IsAlive() || !creature->IsAIEnabled)
                            continue;
                        if (npc_ashenvale_escortAI* ai = dynamic_cast<npc_ashenvale_escortAI*>(creature->AI()))
                            if (ai->KeepsQuestFor(player))
                                running = true;
                    }
                }

                if (!running)
                    player->FailQuest(escort.QuestId);
            }
        }
};

/*####
# spell_ashenvale_summon_krokk (63942 Summon Krokk, 13808 Mission Improbable)
#
# Ruling R3: the powder brings the player's own Krokk (personal summon, 120 s); a second use while he is out summons no second one.
####*/

enum Krokk
{
    NPC_KROKK               = 33889,
};

float const KrokkSearchRange = 100.0f;

class spell_ashenvale_summon_krokk : public SpellScript
{
    PrepareSpellScript(spell_ashenvale_summon_krokk);

    SpellCastResult CheckCast()
    {
        Unit* caster = GetCaster();
        std::list<Creature*> krokks;
        caster->GetCreatureListWithEntryInGrid(krokks, NPC_KROKK, KrokkSearchRange);
        for (Creature* krokk : krokks)
            if (krokk->IsAlive() && krokk->IsSummon() && krokk->ToTempSummon()->GetSummonerGUID() == caster->GetGUID())
                return SPELL_FAILED_DONT_REPORT;
        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_ashenvale_summon_krokk::CheckCast);
    }
};

/*####
# npc_kargathia_assassin_controller (13871 Security!)
#
# Seen by the player (wiki Notes; comments 2010-11-24 [+131], 2010-11-25 [+15], 2010-11-29 [+284] and many): while he wanders in
# and around Kargathia Keep with the quest, chat emotes hint at someone watching ("You have a feeling someone is watching
# you....", "You hear a shuffling noise nearby, but see nothing.", "You think you see a shadowy figure out of the corner of your
# eye.", "A kaldorei assassin evades <name>'s gaze and slips into the shadows."); then "A kaldorei assassin leaps from the
# shadows and attacks <name>!" and she appears behind him. He loots her head. The emotes go to that player only.
# OURS: the trigger running it, the area, 2-5 hints 12-20 s apart, the assassin 5 yd behind, 60 s for her corpse / an evade,
# 30 s before the hints start again after she vanished alive. She is not a private summon: pets fight her (comments).
####*/

enum KargathiaAssassin
{
    QUEST_SECURITY              = 13871,
    ITEM_KALDOREI_ASSASSIN_HEAD = 46147,
    NPC_KALDOREI_ASSASSIN       = 34206,

    BT_HINT_WATCHED             = 34412,
    BT_HINT_SHUFFLING           = 34413,
    BT_HINT_SHADOWY_FIGURE      = 34414,
    BT_HINT_EVADES_GAZE         = 34402,
    BT_ASSASSIN_LEAPS           = 34415,
};

uint32 const KargathiaHints[4] = { BT_HINT_WATCHED, BT_HINT_SHUFFLING, BT_HINT_SHADOWY_FIGURE, BT_HINT_EVADES_GAZE };

// The watched area (OURS): the keep, 80 yd around its centre, and the north-east hill where Ashenvale Assassin Bunny 34212
// 238005 stands (116 yd out) and two comments were attacked (2010-11-24 reply [+4] "on the hills"; 2014-02-07 [+2] 88.7,56.8).
struct KargathiaCircle { float X, Y, Radius; };
KargathiaCircle const KargathiaArea[2] =
{
    { 2432.0f, -3535.0f, 80.0f },   // the keep
    { 2493.0f, -3427.0f, 35.0f },   // the hill
};
float const  KargathiaSearchRange    = 170.0f; // from the controller in the keep to the far edge of the hill circle
float const  KargathiaKeepMinZ       = 85.0f;
float const  KargathiaKeepMaxZ       = 115.0f;
uint32 const KargathiaHintMinMs      = 12000;
uint32 const KargathiaHintMaxMs      = 20000;
uint32 const KargathiaHintsMin       = 2;
uint32 const KargathiaHintsMax       = 5;
uint32 const KargathiaAssassinLifeMs = 60000; // out of combat (corpse or evade) before she goes
uint32 const KargathiaAfterDeathMs   = 60000; // before new hints if the head was not looted
uint32 const KargathiaAfterEvadeMs   = 30000;
float const  KargathiaAssassinBehind = 5.0f;

// A broadcast text as a monster emote to one player only (no creature_text: the speaker is the trigger or the assassin).
static void SendPersonalEmote(WorldObject* source, Player* player, uint32 broadcastTextId)
{
    BroadcastText const* text = sObjectMgr->GetBroadcastText(broadcastTextId);
    if (!text || !player->GetSession())
        return;

    LocaleConstant locale = player->GetSession()->GetSessionDbLocaleIndex();
    WorldPacket data;
    ChatHandler::BuildChatPacket(data, CHAT_MSG_MONSTER_EMOTE, LANG_UNIVERSAL, source, player, text->GetText(locale, GENDER_FEMALE), 0, "", locale);
    player->SendDirectMessage(&data);
}

struct npc_kargathia_assassin_controller : public ScriptedAI
{
    npc_kargathia_assassin_controller(Creature* creature) : ScriptedAI(creature) { }

    struct Watch
    {
        uint32 Timer;
        uint32 HintsLeft;
        ObjectGuid Assassin;
    };

    void Reset() override
    {
        _scanTimer = 1000;
        // keep ticking while a watched player is on the hill, beyond the range that keeps the keep's grid active
        me->setActive(true, ActiveFlags::Script);
    }

    static void StartHints(Watch& watch, uint32 delay)
    {
        watch.Timer = delay;
        watch.HintsLeft = urand(KargathiaHintsMin, KargathiaHintsMax);
        watch.Assassin.Clear();
    }

    static bool InKeep(Player* player)
    {
        if (player->GetPositionZ() < KargathiaKeepMinZ || player->GetPositionZ() > KargathiaKeepMaxZ)
            return false;
        for (KargathiaCircle const& circle : KargathiaArea)
            if (player->GetExactDist2d(circle.X, circle.Y) <= circle.Radius)
                return true;
        return false;
    }

    static bool Eligible(Player* player)
    {
        return player && player->IsInWorld() && player->IsAlive() && !player->IsGameMaster() && !player->IsInFlight()
            && player->GetQuestStatus(QUEST_SECURITY) == QUEST_STATUS_INCOMPLETE
            && !player->HasItemCount(ITEM_KALDOREI_ASSASSIN_HEAD, 1, true) && InKeep(player);
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        for (auto& pair : _watched)
            if (pair.second.Assassin == summon->GetGUID())
                StartHints(pair.second, KargathiaAfterDeathMs);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        for (auto& pair : _watched)
            if (pair.second.Assassin == summon->GetGUID())
                StartHints(pair.second, KargathiaAfterEvadeMs);
    }

    void DespawnAssassin(Watch const& watch)
    {
        if (watch.Assassin)
            if (Creature* assassin = ObjectAccessor::GetCreature(*me, watch.Assassin))
                if (assassin->IsAlive())
                    assassin->DespawnOrUnsummon();
    }

    void UpdateAI(uint32 diff) override
    {
        if (_scanTimer > diff)
        {
            _scanTimer -= diff;
            return;
        }
        uint32 const elapsed = 1000 + (diff - _scanTimer);
        _scanTimer = 1000;

        std::list<Player*> players;
        me->GetPlayerListInGrid(players, KargathiaSearchRange);
        for (Player* player : players)
            if (Eligible(player) && !_watched.count(player->GetGUID()))
                StartHints(_watched[player->GetGUID()], urand(KargathiaHintMinMs, KargathiaHintMaxMs));

        for (auto itr = _watched.begin(); itr != _watched.end();)
        {
            Player* player = ObjectAccessor::GetPlayer(*me, itr->first);
            Watch& watch = itr->second;
            if (!Eligible(player))
            {
                // left the keep, died, abandoned, looted the head, logged out: his assassin goes with him
                DespawnAssassin(watch);
                itr = _watched.erase(itr);
                continue;
            }

            if (!watch.Assassin)
            {
                if (watch.Timer > elapsed)
                    watch.Timer -= elapsed;
                else if (watch.HintsLeft)
                {
                    SendPersonalEmote(me, player, KargathiaHints[urand(0, 3)]);
                    --watch.HintsLeft;
                    watch.Timer = urand(KargathiaHintMinMs, KargathiaHintMaxMs);
                }
                else
                {
                    // behind him, short of any wall or pillar in between (collision-checked, ground z)
                    Position pos = player->GetPosition();
                    player->MovePositionToFirstCollision(pos, KargathiaAssassinBehind, float(M_PI));
                    pos.SetOrientation(pos.GetAngle(player));
                    if (Creature* assassin = me->SummonCreature(NPC_KALDOREI_ASSASSIN, pos, TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, Milliseconds(KargathiaAssassinLifeMs)))
                    {
                        watch.Assassin = assassin->GetGUID();
                        SendPersonalEmote(assassin, player, BT_ASSASSIN_LEAPS);
                        assassin->AI()->AttackStart(player);
                    }
                    else
                        StartHints(watch, KargathiaAfterEvadeMs);
                }
            }
            ++itr;
        }
    }

private:
    std::map<ObjectGuid, Watch> _watched;
    uint32 _scanTimer = 1000;
};

void AddSC_ashenvale()
{
    new npc_torek();
    RegisterCreatureAI(npc_splintertree_raider);
    new npc_ruul_snowhoof();
    new npc_muglash();
    new go_naga_brazier();
    new player_ashenvale_escort_login();
    RegisterSpellScript(spell_ashenvale_summon_krokk);
    RegisterCreatureAI(npc_kargathia_assassin_controller);
}

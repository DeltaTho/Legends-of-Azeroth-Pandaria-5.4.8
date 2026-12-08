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

#include "ScriptPCH.h"
#include "CombatAI.h"
#include "GameObjectAI.h"
#include "GossipDef.h"
#include "Item.h"
#include "Log.h"
#include "MapManager.h"
#include "MoveSplineInit.h"
#include "MovementTypedefs.h"
#include "ObjectAccessor.h"
#include "ScriptedEscortAI.h"
#include "SpellAuraEffects.h"
#include "SpellAuras.h"
#include "TemporarySummon.h"
#include "CombatAI.h"
#include "DBCStores.h"
#include "ReputationMgr.h"
#include "Vehicle.h"
#include <ctime>
#include <list>
#include <map>

// Lost Isles (map 648, zone 4720), part 1: crash landing -> naga arc (#438).
//
// Quests: 14239 Don't Go Into the Light!, 14021 Miner Troubles, 14236 Weed Whacker, 14238 Infrared = Infradead,
// 14240 To the Cliffs, 14242 Precious Cargo, 14243 Warchief's Revenge, 14244 Up, Up & Away!, 24864 Irresistible
// Pool Pony, 24868 Surrender or Else!.  The DB half is sql/updates/world/2026_10_04_15_world_goblin_lost_isles.sql.
//
// Ported from the GPL-licensed MoPCore lost_isles.cpp (the MoP lineage) and AshamaneCore
// lost_isles.cpp, adapted to this core; the ScriptNames follow the MoP ones where the entry is bound.
//
// Every type here lives in an anonymous namespace (zone_lost_isles_volcano.cpp and zone_kezan.cpp are separate
// translation units that also define script structs).
//
// Core traps handled here:
//  * Creature::Update runs AI()->JustAppeared() on the FIRST update of a summon, i.e. after SummonCreature returned and
//    after a synchronous vehicle boarding. npc_escortAI::JustAppeared() resets the escort state, so an escort Start() issued
//    from PassengerBoarded / right after SummonCreature is lost. loi_escort_base therefore only queues the start and
//    performs it from UpdateEscortAI (which runs after JustAppeared).
//  * Vehicle AIs override OnCharmed (CreatureAI::OnCharmed disables the AI when a driver boards, #207).

namespace
{

enum LostIslesIds
{
    // 14239 Don't Go Into the Light!
    QUEST_DONT_GO_INTO_THE_LIGHT        = 14239,
    NPC_GEARGRINDER_GIZMO               = 36600,
    SPELL_NEAR_DEATH                    = 69010,
    SPELL_JUMPER_CABLES                 = 69022,

    // 14001 / 14474 Goblin Escape Pods
    SPELL_TRADE_PRINCE_CONTROLLER       = 67433,
    OBJECTIVE_ESCAPE_PODS_MALE          = 267194,   // quest_objective of 14001 (34748 x6)
    OBJECTIVE_ESCAPE_PODS_FEMALE        = 267213,   // quest_objective of 14474

    // 14019 Monkey Business
    NPC_BOMB_THROWING_MONKEY            = 34699,
    SPELL_EXPLODING_BANANAS             = 67919,
    POINT_MONKEY_LAUNCH                 = 67919,    // MoveJump id; SAI 34699 id 1 kills the monkey on this landing

    // 14021 Miner Troubles
    QUEST_MINER_TROUBLES                = 14021,
    NPC_FRIGHTENED_MINER                = 35813,
    NPC_MINER_ORE_CART                  = 35814,
    NPC_SMART_MINING_MONKEY             = 35812,
    NPC_MINER_TROUBLES_CREDIT           = 35816,
    SPELL_ORE_CART_CHAIN                = 68122,
    GOSSIP_MENU_DAMPWICK                = 10677,    // option 0 "Er, Dampwick, I need another miner...." -> menu 10712
    GOSSIP_OPTION_ANOTHER_MINER         = 0,

    // 14236 Weed Whacker
    QUEST_WEED_WHACKER                  = 14236,
    SPELL_WEED_WHACKER_AURA             = 68212,
    NPC_VINE_ORC_SCOUT                  = 36042,    // vehicle_template_accessory of the Strangle Vine 35995

    // 14238 / 14240 Kilag Gorefang (Wild Overlook)
    QUEST_INFRARED_INFRADEAD            = 14238,
    QUEST_TO_THE_CLIFFS                 = 14240,
    NPC_ORC_SCOUT_COMPANION             = 36100,
    NPC_BASTIA_RIDE                     = 36585,
    SPELL_INFRARED_QUEST_ACCEPT         = 68344,
    SPELL_INFRARED_ORC_SCOUT            = 68338,
    SPELL_INFRARED_SUMMON_ORC_SCOUT     = 68336,
    SPELL_INFRARED_HEAT_FOCALS          = 69303,
    GOSSIP_MENU_KILAG_OVERLOOK          = 10708,    // option 0 "Kilag, I... uh, somehow... er, lost my scout." -> menu 10711
    GOSSIP_OPTION_LOST_SCOUT            = 0,

    // 14242 Precious Cargo
    QUEST_PRECIOUS_CARGO                = 14242,
    NPC_GYROCHOPPA_VEHICLE              = 36143,
    SPELL_GYROCHOPPA_EXPLOSION          = 66127,    // "Up, Up & Away!: Kill Credit + Explosion" (retail via 69081)

    // 14243 Warchief's Revenge
    QUEST_WARCHIEFS_REVENGE             = 14243,
    NPC_THRALL_WARCHIEF                 = 36161,
    NPC_CYCLONE_OF_THE_ELEMENTS         = 36178,
    SPELL_CYCLONE_RIDE                  = 68436,
    SPELL_ROPE_LADDER_A_COVER           = 68838,    // GO 196396 -> jump 68488 (spell_target_position: the lower deck)
    SPELL_ROPE_LADDER_B_COVER           = 68840,    // GO 196397 -> jump 68489
    SPELL_ROPE_LADDER_A                 = 68488,
    SPELL_ROPE_LADDER_B                 = 68489,
    TEXT_THRALL_STORM_YELLS             = 2,        // 36161: the four other Warchief's Revenge yells (random)
    TEXT_CYCLONE_HEADING_TO_OVERLOOK    = 0,        // 36178: "Heading to the Wild Overlook." (broadcast 40144)

    // 14244 Up, Up & Away!
    QUEST_UP_UP_AND_AWAY                = 14244,
    QUEST_TOWN_IN_A_BOX                 = 14245,
    NPC_SLING_ROCKET_PLAYER             = 36505,
    NPC_UP_UP_AND_AWAY_CREDIT           = 50046,

    // 24864 / 24868 naga arc
    QUEST_IRRESISTIBLE_POOL_PONY        = 24864,
    QUEST_SURRENDER_OR_ELSE             = 24868,
    QUEST_GET_BACK_TO_TOWN              = 24897,
    NPC_NAGA_HATCHLING_COMPANION        = 44589,
    NPC_NAGA_HATCHLING_CREDIT           = 38413,
    NPC_ACE_COMPANION                   = 39198,
    NPC_FACELESS_OF_THE_DEEP            = 38448,
    SPELL_POOL_PONY_AURA                = 71914,
    SPELL_HATCHLING_PROXIMITY_MASTER    = 71917,
    SPELL_PHASE_QUEST_ZONE_06           = 68481,
};

// Summons of 'owner' with the given entry (works whether the summon spell made a minion or a plain summon).
static std::list<Creature*> FindSummonsOf(Unit* owner, uint32 entry, float range)
{
    std::list<Creature*> found;
    std::list<Creature*> all;
    owner->GetCreatureListWithEntryInGrid(all, entry, range);
    for (Creature* creature : all)
        if (creature->IsSummon() && creature->ToTempSummon()->GetSummonerGUID() == owner->GetGUID())
            found.push_back(creature);

    return found;
}

// Base of every escorted summon below (see the file comment: Start() has to wait for the first update).
struct loi_escort_base : public npc_escortAI
{
    explicit loi_escort_base(Creature* creature) : npc_escortAI(creature), _startPending(false), _startRun(true), _startLoop(false) { }

    void AttackStart(Unit* /*who*/) override { }
    void EnterCombat(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }
    void OnCharmed(bool /*apply*/) override { }

    void QueueStart(ObjectGuid playerGuid, bool run, bool loop)
    {
        _startPending = true;
        _startGuid = playerGuid;
        _startRun = run;
        _startLoop = loop;
    }

    void UpdateEscortAI(uint32 diff) override
    {
        if (_startPending && !HasEscortState(STATE_ESCORT_ESCORTING))
        {
            _startPending = false;
            Start(false, _startRun, _startGuid, nullptr, false, _startLoop);
        }

        EscortTick(diff);
    }

protected:
    virtual void EscortTick(uint32 /*diff*/) { }

private:
    bool _startPending;
    bool _startRun;
    bool _startLoop;
    ObjectGuid _startGuid;
};

// ---------------------------------------------------------------------------------------------------------------
// 14239 Don't Go Into the Light!   (Doc Zapnozzle 36608, static spawn in phase 2)
// The player wakes up with 69010 "Near Death!". Doc revives him with jumper cables while talking to Gizmo, then the
// quest is offered; the reward spell 69013 removes the aura. After the turn-in he swims away.
// MoPCore npc_Zapnozzle, timings/lines from AshamaneCore npc_zapnozzle (lost_isles.cpp:67-178), text from Wowpedia.
// ---------------------------------------------------------------------------------------------------------------
enum ZapnozzleIds
{
    QUEST_LIFE_SAVINGS                  = 14126,
    SPELL_SEE_INVIS_NORMAL              = 76226,    // detect invisibility type 7, amount 999999, permanent
    ZAPNOZZLE_SPAWN_RANGE               = 20,       // yd from the static spawner (the 74100 landing point is 2.7 yd away)
    ZAPNOZZLE_LEASH_RANGE               = 60,       // the private copy leaves when its player is farther than this
    ZAPNOZZLE_COPY_LIFETIME_MS          = 900000,   // TempSummon failsafe (15 min); the AI normally ends it earlier
    ZAPNOZZLE_WAIT_MS                   = 600000,   // the copy waits 10 min for the accept / hand-in
    ZAPNOZZLE_REOFFER_MS                = 30000,
    ZAPNOZZLE_MOVIE_WAIT_MS             = 240000,   // longest wait for movie 22 to end before the scene starts anyway    // the quest window is pushed again this often while it is not done
};

struct loi_npc_zapnozzle : public ScriptedAI
{
    enum State
    {
        STATE_IDLE,
        STATE_INTRO,
        STATE_WAIT_REWARD,
        STATE_OUTRO,
        STATE_LEAVING
    };

    explicit loi_npc_zapnozzle(Creature* creature) : ScriptedAI(creature), _state(STATE_IDLE), _timer(1000), _step(0), _waitLeft(0),
        _rewardOffered(false), _init(false) { }

    // #995: the static spawn (guid 371521, 5 min respawn) is only a SPAWNER: invisible, it never runs the scene itself.
    // For every goblin on the beach who still needs 14239 it summons a PRIVATE copy (visible only to that player) that
    // plays the scene, offers 14239, takes the hand-in and swims away. Retail does the same per player: aura 69010
    // casts 69018 "Summon Doc Zapnozzle" and 69043 despawns him (Haven/Legion-style cores).
    // me->IsPrivateObject() selects the private copy mode.
    //
    // Traps (#995 root cause, live on v17):
    //  * 69010 is stun + MOD_INVISIBILITY type 7 (amount 100000). WorldObject::CanDetectInvisibilityOf (Object.cpp:2468) lets
    //    an invisible seer see a unit only if that unit detects the seer's invisibility, so without a detection aura the
    //    copy existed (cansee samephase=2) but the player never saw it (seen=0) and could not take the quest. The copy
    //    carries 76226 (Gizmo 375711 gets it from creature_addon, sql 2026_10_29_995).
    //  * 69010 is not saved: after a relog the player has no Near Death, so the spawner must not require the aura, only
    //    "14126 rewarded and 14239 not rewarded".
    //  * The stunned player cannot click Doc, so the copy pushes the quest window (details, then the reward window).
    void Reset() override
    {
        _init = false;
    }

    void OnQuestAccept(Player* player, Quest const* quest) override
    {
        if (!me->IsPrivateObject() || quest->GetQuestId() != QUEST_DONT_GO_INTO_THE_LIGHT)
            return;

        // no objectives: the accept handler already completed it; open the hand-in window right away
        OfferReward(player);
    }

    void OnQuestReward(Player* player, Quest const* quest, uint32 /*opt*/) override
    {
        if (!me->IsPrivateObject() || quest->GetQuestId() != QUEST_DONT_GO_INTO_THE_LIGHT)
            return;

        _playerGuid = player->GetGUID();
        me->RemoveNpcFlag(UNIT_NPC_FLAG_QUESTGIVER);
        _state = STATE_OUTRO;
        _step = 0;
        _timer = 1000;
    }

    void MovementInform(uint32 /*type*/, uint32 id) override
    {
        if (id == 1 && _state == STATE_LEAVING)
            me->DespawnOrUnsummon(500);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_init)
        {
            _init = true;
            _step = 0;
            _playerGuid.Clear();
            _copies.clear();
            _movieWait.clear();
            me->RemoveNpcFlag(UNIT_NPC_FLAG_QUESTGIVER);
            if (me->IsPrivateObject())
            {
                _playerGuid = me->GetPrivateObjectOwner();
                me->AddAura(SPELL_SEE_INVIS_NORMAL, me);
                Player* player = ObjectAccessor::GetPlayer(*me, _playerGuid);
                // a player who already took the quest (relog before the hand-in) gets the window again, no second revival
                if (player && player->GetQuestStatus(QUEST_DONT_GO_INTO_THE_LIGHT) != QUEST_STATUS_NONE)
                    StartWaiting(player);
                else
                {
                    _state = STATE_INTRO;
                    _timer = 500;
                }
            }
            else
            {
                _state = STATE_IDLE;
                _timer = 1000;
                me->SetVisible(false);
            }
            return;
        }

        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }

        switch (_state)
        {
            case STATE_IDLE:
                _timer = 1000;
                SpawnerTick();
                break;
            case STATE_INTRO:
                if (!OwnerStillHere())
                {
                    me->DespawnOrUnsummon();
                    return;
                }
                RunIntroStep();
                break;
            case STATE_WAIT_REWARD:
                WaitTick();
                break;
            case STATE_OUTRO:
                RunOutroStep();
                break;
            case STATE_LEAVING:
                me->DespawnOrUnsummon();
                break;
        }
    }

private:
    // spawner: one private Doc per goblin within ZAPNOZZLE_SPAWN_RANGE who still needs 14239; a new one as soon as the
    // previous copy is gone (despawned after the hand-in, timed out, or left with a logged-out player)
    void SpawnerTick()
    {
        for (std::map<ObjectGuid, ObjectGuid>::iterator itr = _copies.begin(); itr != _copies.end();)
        {
            Creature* copy = ObjectAccessor::GetCreature(*me, itr->second);
            if (!copy || !copy->IsAlive())
                itr = _copies.erase(itr);
            else
                ++itr;
        }

        std::list<Player*> players;
        me->GetPlayerListInGrid(players, float(ZAPNOZZLE_SPAWN_RANGE));
        for (Player* player : players)
        {
            if (!NeedsDoc(player) || _copies.find(player->GetGUID()) != _copies.end())
                continue;

            // The 14126 reward lands him here while movie 22 is still playing (91847 -> 74100 on cast): the revival scene
            // waits for the movie to end (CMSG_COMPLETE_MOVIE clears Player::GetMovie()), at most as long as the Kezan
            // side waits for it (zone_kezan.cpp LIFE_SAVINGS_TIMEOUT_MS, 4 min) in case the client never answers. The
            // movie id is not saved, so a player who logs back in mid-movie gets the scene at once.
            if (player->GetMovie())
            {
                uint32& waited = _movieWait[player->GetGUID()];
                if (waited < ZAPNOZZLE_MOVIE_WAIT_MS)
                {
                    waited += 1000;
                    continue;
                }
            }
            _movieWait.erase(player->GetGUID());

            if (TempSummon* copy = me->SummonCreature(me->GetEntry(), me->GetPositionX(), me->GetPositionY(), me->GetPositionZ(),
                me->GetOrientation(), TEMPSUMMON_TIMED_DESPAWN, Milliseconds(uint32(ZAPNOZZLE_COPY_LIFETIME_MS)), player->GetGUID()))
                _copies[player->GetGUID()] = copy->GetGUID();
        }
    }

    static bool NeedsDoc(Player* player)
    {
        return player->GetQuestRewardStatus(QUEST_LIFE_SAVINGS) && player->GetQuestStatus(QUEST_DONT_GO_INTO_THE_LIGHT) != QUEST_STATUS_REWARDED;
    }

    Player* OwnerStillHere()
    {
        Player* player = ObjectAccessor::GetPlayer(*me, _playerGuid);
        if (!player || !player->IsInWorld() || !me->IsWithinDistInMap(player, float(ZAPNOZZLE_LEASH_RANGE)))
            return nullptr;
        return player;
    }

    void StartWaiting(Player* player)
    {
        me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_QUESTGIVER);
        _state = STATE_WAIT_REWARD;
        _waitLeft = ZAPNOZZLE_WAIT_MS;
        _timer = 1000;
        _rewardOffered = false;
        if (player)
            OfferWindow(player);
    }

    // the stunned player cannot click Doc: push the accept window (quest not taken) or the hand-in window (taken)
    void OfferWindow(Player* player)
    {
        Quest const* quest = sObjectMgr->GetQuestTemplate(QUEST_DONT_GO_INTO_THE_LIGHT);
        if (!quest)
            return;

        if (player->GetQuestStatus(QUEST_DONT_GO_INTO_THE_LIGHT) == QUEST_STATUS_NONE)
            player->PlayerTalkClass->SendQuestGiverQuestDetails(quest, me->GetGUID(), true);
        else
            OfferReward(player);
    }

    void OfferReward(Player* player)
    {
        if (player->GetQuestStatus(QUEST_DONT_GO_INTO_THE_LIGHT) != QUEST_STATUS_COMPLETE)
            return;

        if (Quest const* quest = sObjectMgr->GetQuestTemplate(QUEST_DONT_GO_INTO_THE_LIGHT))
        {
            player->PlayerTalkClass->SendQuestGiverOfferReward(quest, me->GetGUID(), true);
            _rewardOffered = true;
        }
    }

    // private copy: stays while its player is here and the quest is not handed in, at most ZAPNOZZLE_WAIT_MS
    void WaitTick()
    {
        _timer = 1000;
        Player* player = OwnerStillHere();
        if (!player || player->GetQuestStatus(QUEST_DONT_GO_INTO_THE_LIGHT) == QUEST_STATUS_REWARDED || _waitLeft <= 1000)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _waitLeft -= 1000;
        // window closed without a choice: push it again every ZAPNOZZLE_REOFFER_MS; accepted through a path that did not
        // run OnQuestAccept (e.g. a quest share): show the hand-in at once
        if ((ZAPNOZZLE_WAIT_MS - _waitLeft) % ZAPNOZZLE_REOFFER_MS == 0)
            OfferWindow(player);
        else if (!_rewardOffered && player->GetQuestStatus(QUEST_DONT_GO_INTO_THE_LIGHT) == QUEST_STATUS_COMPLETE)
            OfferReward(player);
    }

    void RunIntroStep()
    {
        Player* player = ObjectAccessor::GetPlayer(*me, _playerGuid);
        switch (_step)
        {
            case 0:
                Talk(0, player);
                _timer = 5000;
                break;
            case 1:
                Talk(1, player);
                _timer = 4000;
                break;
            case 2:
                if (Creature* gizmo = me->FindNearestCreature(NPC_GEARGRINDER_GIZMO, 20.0f))
                    gizmo->AI()->Talk(1, player);
                _timer = 6000;
                break;
            case 3:
                Talk(2, player);
                _timer = 6000;
                break;
            case 4:
                if (player)
                    me->CastSpell(player, SPELL_JUMPER_CABLES, true);
                _timer = 6000;
                break;
            case 5:
                Talk(3, player);
                _timer = 4000;
                break;
            case 6:
                if (player)
                    me->CastSpell(player, SPELL_JUMPER_CABLES, true);
                _timer = 6000;
                break;
            default:
                Talk(4, player);
                StartWaiting(player);
                return;
        }

        ++_step;
    }

    void RunOutroStep()
    {
        Player* player = ObjectAccessor::GetPlayer(*me, _playerGuid);
        switch (_step)
        {
            case 0:
                Talk(5, player);
                _timer = 4000;
                break;
            case 1:
                Talk(6, player);
                _timer = 2000;
                break;
            default:
                me->SetSpeed(MOVE_SWIM, 2.0f);
                me->GetMotionMaster()->MovePoint(1, 578.49f, 3132.37f, 0.26f);
                _state = STATE_LEAVING;
                _timer = 20000;
                return;
        }

        ++_step;
    }

    State _state;
    uint32 _timer;
    uint32 _step;
    uint32 _waitLeft;
    bool _rewardOffered;
    bool _init;
    ObjectGuid _playerGuid;
    std::map<ObjectGuid, ObjectGuid> _copies;   // spawner only: player -> his private Doc
    std::map<ObjectGuid, uint32> _movieWait;    // spawner only: player -> ms waited for his landing movie to end
};

// ---------------------------------------------------------------------------------------------------------------
// 14001 / 14474 Goblin Escape Pods: the first pod the player opens holds Gallywix (pod SAI 195188: invoker has 67433, then
// removes it). 67433 is a link of the Thermohydratic Flippers 68258 (spell_linked_spell type 2), so a relog (68258 is
// saved and re-applied) or leaving the zone and coming back (spell_area re-casts 68258) gave it back and the next pod held
// Gallywix again (walk LW1-M4). Any progress on the objective means a pod has been opened, and the first one always held
// Gallywix: then 67433 goes again as soon as it lands. The quest data is not all loaded while saved auras are, so the
// check runs on the player's next update. An abandon resets the count, so a retake gets Gallywix again (a new attempt).
// ---------------------------------------------------------------------------------------------------------------
class loi_aura_trade_prince_controller : public AuraScript
{
    PrepareAuraScript(loi_aura_trade_prince_controller);

    void AfterApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget() ? GetTarget()->ToPlayer() : nullptr;
        if (!player)
            return;

        player->m_Events.Schedule(1, [player]()
        {
            if (player->GetQuestObjectiveCounter(OBJECTIVE_ESCAPE_PODS_MALE) || player->GetQuestObjectiveCounter(OBJECTIVE_ESCAPE_PODS_FEMALE))
                player->RemoveAurasDueToSpell(SPELL_TRADE_PRINCE_CONTROLLER);
        });
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(loi_aura_trade_prince_controller::AfterApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// ---------------------------------------------------------------------------------------------------------------
// 14019 Monkey Business: item 49028 casts 67917 Nitro-Potassium Bananas at a Bomb-Throwing Monkey 34699 (condition 17).
// The monkey "explodes into the sky as soon as you throw the banana ... they fall back down after awhile" (comments
// 2010-07-20, 2010-12-07; completion text "They launched up into the air when they ate the bananas?!"). Retail did it with
// 67919 Exploding Bananas (KNOCK_BACK 750 straight up + a dummy aura), but this core moves no creature on a knock-back with
// no horizontal speed (MotionMaster::MoveKnockbackFrom, #972). So the monkey casts 67919 on itself for the aura and visual
// and is thrown up with MoveJump: speedZ 75 = 750 x 0.1 (the factor Spell::EffectKnockBack applies), about 145 yd high,
// landing 2 yd away after ~7.8 s. SAI 34699 credits 35760 on every banana hit (so two quick bananas give two credits, comment
// 2010-12-13) and kills the monkey when this jump lands (dying on impact is ours; no source says what happened after).
// The monkey stays attackable in the air: a fireball cast at the launch "goes skyward along with the monkey" (2011-01-19).
// A monkey killed on its way (that comment's own advice) would stop dead in mid-air: Unit::setDeathState clears the motion
// and the spline of a creature that dies off a seat-less flight. So while it flies it is watched, and a corpse in the air
// falls to the ground.
// ---------------------------------------------------------------------------------------------------------------
static void WatchLaunchedMonkey(Creature* monkey, uint32 left)
{
    if (!monkey->IsInWorld())
        return;

    if (!monkey->IsAlive())
    {
        // the corpse keeps running Unit::Update (Creature::Update CORPSE), so a spline started now carries it down
        float const ground = monkey->GetMapHeight(monkey->GetPositionX(), monkey->GetPositionY(), monkey->GetPositionZ(), true,
            MAX_FALL_DISTANCE);
        if (ground > INVALID_HEIGHT && monkey->GetPositionZ() - ground > 0.5f)
        {
            Movement::MoveSplineInit init(monkey);
            init.MoveTo(monkey->GetPositionX(), monkey->GetPositionY(), ground, false);
            init.SetFall();
            init.Launch();
        }
        return;
    }

    // landed alive (SAI 34699 id 1 kills it on landing) or out of time
    if (left < 250 || monkey->GetMotionMaster()->GetCurrentMovementGeneratorType() != EFFECT_MOTION_TYPE)
        return;

    monkey->m_Events.Schedule(250, [monkey, left]()
    {
        WatchLaunchedMonkey(monkey, left - 250);
    });
}

class loi_spell_nitro_potassium_bananas : public SpellScript
{
    PrepareSpellScript(loi_spell_nitro_potassium_bananas);

    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        Creature* monkey = GetHitCreature();
        if (!monkey || monkey->GetEntry() != NPC_BOMB_THROWING_MONKEY || !monkey->IsAlive())
            return;

        // already on its way up: the hit still credits (SAI), but it is not launched twice
        if (monkey->GetMotionMaster()->GetCurrentMovementGeneratorType() == EFFECT_MOTION_TYPE)
            return;

        monkey->CastSpell(monkey, SPELL_EXPLODING_BANANAS, true);

        float const angle = frand(0.0f, 2.0f * float(M_PI));
        float x = monkey->GetPositionX() + 2.0f * std::cos(angle);
        float y = monkey->GetPositionY() + 2.0f * std::sin(angle);
        float z = monkey->GetPositionZ();
        monkey->UpdateAllowedPositionZ(x, y, z);

        float const speedZ = 75.0f;
        float const flightTime = float(2.0 * speedZ / Movement::gravity);    // ~7.8 s up and down
        monkey->GetMotionMaster()->MoveJump(x, y, z, 2.0f / flightTime, speedZ, POINT_MONKEY_LAUNCH);
        monkey->m_Events.Schedule(250, [monkey, flightTime]()
        {
            WatchLaunchedMonkey(monkey, uint32(flightTime * 1000.0f) + 1000);
        });
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(loi_spell_nitro_potassium_bananas::HandleHit, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// ---------------------------------------------------------------------------------------------------------------
// 14021 Miner Troubles   (Foreman Dampwick 35769 = npc_Mechumide, miner 35813 = npc_mineur_gob)
// Accept summons the Frightened Miner and his ore cart and walks the miner through the Kaja'mite Cavern along the
// script_waypoint path; the walk pauses while a Smart Mining Monkey is within 10 yd. Credit 35816 at the end.
// Quest-miner entry 35813 (the DBC summon 68059 and the entry that has the creature_text) instead of MoPCore's 35810
// (the static scenery miners share that entry).
// ---------------------------------------------------------------------------------------------------------------
// He fights: "Keep the monkeys off him" / he helps you when they attack (quest text, comment 2011-02-11 [+5]); template
// faction 775 as TDB 1210 (2026_12_12_85), which the Smart Mining Monkeys (14) attack and which is friendly to the Horde.
// Unlike the other escorted rides he takes the escort AI's own combat handling back: he hits back, the path holds while he
// has a victim (npc_escortAI::UpdateAI), and after the fight he walks back to his last point (EnterEvadeMode ->
// ReturnToLastPoint). He is not an active attacker (Start(false, ...)): he does not go for monkeys that leave him alone.
// If he dies, his cart goes (loi_npc_miner_ore_cart) and Dampwick's gossip gives another.
struct loi_npc_frightened_miner : public loi_escort_base
{
    explicit loi_npc_frightened_miner(Creature* creature) : loi_escort_base(creature), _holdTimer(1000)
    {
        // only fights back (delta review: with faction 775 he went for every monkey and the Witchdoctor on sight)
        me->SetReactState(REACT_DEFENSIVE);
    }

    // no aggro and no assist on sight (npc_escortAI::MoveInLineOfSight does both); an attack still reaches AttackStart
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void AttackStart(Unit* who) override { npc_escortAI::AttackStart(who); }
    void EnterEvadeMode(EvadeReason why) override { npc_escortAI::EnterEvadeMode(why); }

    void UpdateEscortAI(uint32 diff) override
    {
        // kept defensive whatever re-initialises the react state (entry init, respawn paths)
        if (!me->HasReactState(REACT_DEFENSIVE))
            me->SetReactState(REACT_DEFENSIVE);

        loi_escort_base::UpdateEscortAI(diff);

        if (UpdateVictim())
            DoMeleeAttackIfReady();
    }

    void WaypointReached(uint32 pointId) override
    {
        Player* player = GetPlayerForEscort();
        switch (pointId)
        {
            case 6:
            case 12:
                me->HandleEmoteCommand(467);
                if (pointId == 12)
                    Talk(2, player);
                break;
            case 9:
                Talk(1, player);
                me->HandleEmoteCommand(467);
                break;
            case 17:
                Talk(3, player);
                me->HandleEmoteCommand(467);
                break;
            case 18:
                Talk(4, player);
                if (player)
                    player->KilledMonsterCredit(NPC_MINER_TROUBLES_CREDIT);
                // his own cart only (another player's escort may be passing)
                if (Creature* cart = ObjectAccessor::GetCreature(*me, _cartGuid))
                    cart->DespawnOrUnsummon();
                break;
            default:
                break;
        }
    }

protected:
    void EscortTick(uint32 diff) override
    {
        if (_holdTimer > diff)
        {
            _holdTimer -= diff;
            return;
        }

        _holdTimer = 1000;
        // wait for the player to clear the monkeys around the miner
        Creature* monkey = me->FindNearestCreature(NPC_SMART_MINING_MONKEY, 10.0f, true);
        SetEscortPaused(monkey != nullptr);
    }

public:
    void SetGUID(ObjectGuid guid, int32 /*id*/) override { _cartGuid = guid; }

private:
    uint32 _holdTimer;
    ObjectGuid _cartGuid;
};

// 35814 Miner Troubles Ore Cart: follows its miner and goes when he goes. The miner leaves by the escort's far-check
// (the player ran ahead or logged out), at the end of his path, or when Dampwick hands out a new one; the cart, a
// manual-despawn summon, stayed behind in all of these until the next accept (dossier L1 B2 iv). Ours.
struct loi_npc_miner_ore_cart : public ScriptedAI
{
    explicit loi_npc_miner_ore_cart(Creature* creature) : ScriptedAI(creature), _checkTimer(1000), _orphanTime(0) { }

    void SetGUID(ObjectGuid guid, int32 /*id*/) override { _minerGuid = guid; }

    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = 1000;

        Creature* miner = _minerGuid.IsEmpty() ? nullptr : ObjectAccessor::GetCreature(*me, _minerGuid);
        if (miner && miner->IsAlive())
            return;

        // a cart that never got a miner (summon failed half-way) waits a few seconds, one that lost its miner goes at once
        if (_minerGuid.IsEmpty() && (_orphanTime += 1000) < 5000)
            return;

        me->DespawnOrUnsummon();
    }

private:
    uint32 _checkTimer;
    uint32 _orphanTime;
    ObjectGuid _minerGuid;
};

struct loi_npc_foreman_dampwick : public ScriptedAI
{
    explicit loi_npc_foreman_dampwick(Creature* creature) : ScriptedAI(creature) { }

    void OnQuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() != QUEST_MINER_TROUBLES)
            return;

        Talk(0, player);
        SummonMinerFor(player);
    }

    // "Er, Dampwick, I need another miner...." (menu 10677 option 0, shown while 14021 is in the log; the reply menu 10712
    // "What?! You think I'm made out of miners? ..." comes from the option's ActionMenuID, so this returns false). Sourced:
    // both TDBs, Wowhead comment 2011-02-07 [+29], retail spell 68069 "New Miner from Gossip".
    bool OnGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != GOSSIP_MENU_DAMPWICK || gossipListId != GOSSIP_OPTION_ANOTHER_MINER
            || player->PlayerTalkClass->GetGossipMenu().GetMenuId() != menuId || !me->IsWithinDistInMap(player, 10.0f)
            || player->GetQuestStatus(QUEST_MINER_TROUBLES) != QUEST_STATUS_INCOMPLETE)
            return false;

        SummonMinerFor(player);
        return false;
    }

    // "On behalf of the Bilgewater Cartel, I lay claim to this mine!" (TDB creature_text 35769 group 1, emote 4)
    void OnQuestReward(Player* player, Quest const* quest, uint32 /*opt*/) override
    {
        if (quest->GetQuestId() == QUEST_MINER_TROUBLES)
            Talk(1, player);
    }

    // the player's miner and cart; also used by the abandon hook below
    static void DismissMinerOf(Player* player)
    {
        for (Creature* old : FindSummonsOf(player, NPC_FRIGHTENED_MINER, 200.0f))
            old->DespawnOrUnsummon();
        for (Creature* old : FindSummonsOf(player, NPC_MINER_ORE_CART, 200.0f))
            old->DespawnOrUnsummon();
    }

private:
    void SummonMinerFor(Player* player)
    {
        // a miner left over from an earlier accept would walk the path a second time
        for (Creature* old : FindSummonsOf(player, NPC_FRIGHTENED_MINER, 200.0f))
            old->DespawnOrUnsummon();
        for (Creature* old : FindSummonsOf(player, NPC_MINER_ORE_CART, 200.0f))
            old->DespawnOrUnsummon();

        TempSummon* miner = player->SummonCreature(NPC_FRIGHTENED_MINER, player->GetPositionX() + 2.0f, player->GetPositionY(),
            player->GetPositionZ() + 1.0f, player->GetOrientation(), TEMPSUMMON_MANUAL_DESPAWN);
        TempSummon* cart = player->SummonCreature(NPC_MINER_ORE_CART, player->GetPositionX() - 2.0f, player->GetPositionY(),
            player->GetPositionZ() + 1.0f, player->GetOrientation(), TEMPSUMMON_MANUAL_DESPAWN);
        if (!miner || !cart)
        {
            if (miner)
                miner->DespawnOrUnsummon();
            if (cart)
                cart->DespawnOrUnsummon();
            return;
        }

        miner->AddUnitState(UNIT_STATE_IGNORE_PATHFINDING);
        cart->AddUnitState(UNIT_STATE_IGNORE_PATHFINDING);
        miner->AI()->SetGUID(cart->GetGUID());
        cart->AI()->SetGUID(miner->GetGUID());
        miner->CastSpell(cart, SPELL_ORE_CART_CHAIN, true);
        cart->GetMotionMaster()->MoveFollow(miner, 1.0f, float(M_PI));

        if (loi_npc_frightened_miner* minerAI = dynamic_cast<loi_npc_frightened_miner*>(miner->AI()))
            minerAI->QueueStart(player->GetGUID(), false, false);

        miner->AI()->Talk(0, player);
    }
};

// ---------------------------------------------------------------------------------------------------------------
// 14236 Weed Whacker: item 49108 casts 68211, which toggles the whacker form (aura 68212 = vehicle id 493 + periodic
// 68213 that damages the plants around). The kill credit is the plain kill of Freezya 35897. The script is bound to 68211.
// ---------------------------------------------------------------------------------------------------------------
class loi_spell_weed_whacker : public SpellScript
{
    PrepareSpellScript(loi_spell_weed_whacker);

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Item* item = GetCastItem();
        if (!item)
            return;

        Player* player = item->GetOwner();
        if (!player)
            return;

        if (player->HasAura(SPELL_WEED_WHACKER_AURA))
            player->RemoveAurasDueToSpell(SPELL_WEED_WHACKER_AURA);
        else if (player->GetQuestStatus(QUEST_WEED_WHACKER) == QUEST_STATUS_INCOMPLETE)
            player->CastSpell(player, SPELL_WEED_WHACKER_AURA, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(loi_spell_weed_whacker::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 35995 Strangle Vine (vehicle 500): each holds an Orc Scout 36042 (vehicle_template_accessory, minion 0, corpse-timed
// summon). Killing the vine frees him: "about half live and thank you while the other half die" (comment 2010-12-10 [+18];
// the five thank-you lines = 36042 creature_text groups 0-4, wiki Weed Whacker notes). Before, the core only ejected him
// (minion 0 = no accessory mask, so _ExitVehicle neither kills nor unsummons him): a silent, unselectable scout stood there
// until the grid unloaded, one more after every respawn of the vine (dossier L2 F5).
// Ours: the even split, the freed scout running ~12 yd off and leaving after 8 s; the dead one's corpse goes with the
// accessory's own 30 s corpse timer. Otherwise the vine stays the plain VehicleAI it had (no attacks, CIVILIAN).
struct loi_npc_strangle_vine : public VehicleAI
{
    explicit loi_npc_strangle_vine(Creature* creature) : VehicleAI(creature) { }

    void JustDied(Unit* killer) override
    {
        // the death has already ejected him (Unit::setDeathState -> the ride aura on the vine goes)
        Player* player = killer ? killer->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
        ObjectGuid const playerGuid = player ? player->GetGUID() : ObjectGuid::Empty;

        for (Creature* scout : FindSummonsOf(me, NPC_VINE_ORC_SCOUT, 10.0f))
        {
            if (!scout->IsAlive() || scout->GetVehicle())
                continue;

            if (urand(0, 1))
            {
                // freed: thanks the player (a moment after landing from the seat), runs off, leaves
                scout->m_Events.AddLambdaEventAtOffset([scout, playerGuid]()
                {
                    if (!scout->IsAlive())
                        return;

                    Player* thanked = playerGuid.IsEmpty() ? nullptr : ObjectAccessor::GetPlayer(*scout, playerGuid);
                    scout->AI()->Talk(uint8(urand(0, 4)), thanked);

                    float x, y, z;
                    scout->GetNearPoint(scout, x, y, z, 12.0f, frand(0.0f, 2.0f * float(M_PI)));
                    scout->SetWalk(false);
                    scout->GetMotionMaster()->MovePoint(1, x, y, z);
                    scout->DespawnOrUnsummon(8000);
                }, 1000);
            }
            else
            {
                // too late for this one
                scout->m_Events.AddLambdaEventAtOffset([scout]()
                {
                    if (scout->IsAlive())
                        scout->Kill(scout);
                }, 500);
            }
        }
    }
};

// ---------------------------------------------------------------------------------------------------------------
// 14238 Infrared = Infradead / 14240 To the Cliffs   (Kilag Gorefang 35917 = npc_killag_sangrecroc)
// 14238: accept casts 68344 (-> aura 68338 -> summons the Orc Scout 36100 companion); the reward removes the aura
//        (AshamaneCore lost_isles.cpp:541-588, MoPCore :543-582). A scout lost on the way (player died, scout died, a
//        login outside the glen where the summon 68336 cannot be cast) comes back through Kilag's gossip "Kilag, I... uh,
//        somehow... er, lost my scout." (wiki Infrared = Infradead; retail spell 68346 "New Orc Scout from Gossip").
// 14240: accept puts the player on Bastia 36585 who runs the path to Scout Brax.
// ---------------------------------------------------------------------------------------------------------------
struct loi_npc_kilag_overlook : public ScriptedAI
{
    explicit loi_npc_kilag_overlook(Creature* creature) : ScriptedAI(creature) { }

    // A fresh scout for the player: the old aura and any scout of his go first (a retake after an abandon, or a second
    // gossip, gave two scouts before), then 68344 as on the accept.
    static void GiveNewScout(Unit* caster, Player* player)
    {
        player->RemoveAurasDueToSpell(SPELL_INFRARED_ORC_SCOUT);    // loi_aura_infrared_orc_scout despawns his scout
        for (Creature* old : FindSummonsOf(player, NPC_ORC_SCOUT_COMPANION, 200.0f))
            old->DespawnOrUnsummon();

        caster->CastSpell(player, SPELL_INFRARED_QUEST_ACCEPT, true);
    }

    void OnQuestAccept(Player* player, Quest const* quest) override
    {
        switch (quest->GetQuestId())
        {
            case QUEST_INFRARED_INFRADEAD:
                Talk(0, player);
                GiveNewScout(me, player);
                break;
            case QUEST_TO_THE_CLIFFS:
            {
                Talk(1, player);
                for (Creature* old : FindSummonsOf(player, NPC_BASTIA_RIDE, 100.0f))
                    old->DespawnOrUnsummon();

                TempSummon* bastia = player->SummonCreature(NPC_BASTIA_RIDE, player->GetPositionX(), player->GetPositionY(),
                    player->GetPositionZ(), player->GetOrientation(), TEMPSUMMON_TIMED_DESPAWN, Milliseconds(300000));
                if (bastia)
                    player->CastCustomSpell(VEHICLE_SPELL_RIDE_HARDCODED, SPELLVALUE_BASE_POINT0, 1, bastia, true);
                break;
            }
            default:
                break;
        }
    }

    void OnQuestReward(Player* player, Quest const* quest, uint32 /*opt*/) override
    {
        if (quest->GetQuestId() == QUEST_INFRARED_INFRADEAD)
        {
            player->RemoveAurasDueToSpell(SPELL_INFRARED_ORC_SCOUT);
            player->RemoveAurasDueToSpell(SPELL_INFRARED_HEAT_FOCALS);
        }
    }

    // menu 10708 option 0 (LI-Q1's row, shown while 14238 is incomplete) -> reply menu 10711 "You two be more careful! There
    // are only so many of us!" through the option's ActionMenuID, so this returns false. Kilag stands in area 4781, where
    // 68336's AreaGroup (4781/4782) lets the summon through.
    bool OnGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != GOSSIP_MENU_KILAG_OVERLOOK || gossipListId != GOSSIP_OPTION_LOST_SCOUT
            || player->PlayerTalkClass->GetGossipMenu().GetMenuId() != menuId || !me->IsWithinDistInMap(player, 10.0f)
            || player->GetQuestStatus(QUEST_INFRARED_INFRADEAD) != QUEST_STATUS_INCOMPLETE)
            return false;

        GiveNewScout(me, player);
        return false;
    }
};

// 68338: the scout goes away with the aura
class loi_aura_infrared_orc_scout : public AuraScript
{
    PrepareAuraScript(loi_aura_infrared_orc_scout);

    void OnRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        if (!target)
            return;

        for (Creature* scout : FindSummonsOf(target, NPC_ORC_SCOUT_COMPANION, 200.0f))
            scout->DespawnOrUnsummon();
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(loi_aura_infrared_orc_scout::OnRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 14238: the Infrared aura 68338 (whose effect 1 force-casts the scout summon 68336) is not saved with the character,
// and the scout is a temporary summon, so after a relog during the quest the player had neither and the scout was lost.
class loi_player_infrared_orc_scout_login : public PlayerScript
{
public:
    loi_player_infrared_orc_scout_login() : PlayerScript("loi_player_infrared_orc_scout_login") { }

    void OnLogin(Player* player) override
    {
        // The scout never survives a relog, so key on the quest and on the scout (not on the aura: one left without its
        // scout, e.g. by a login outside the glen where 68336 cannot be cast, blocked every later login) and re-run what the
        // quest accept did: 68344 applies 68338 again, which summons the scout.
        if (player->GetQuestStatus(QUEST_INFRARED_INFRADEAD) != QUEST_STATUS_INCOMPLETE)
            return;

        if (FindSummonsOf(player, NPC_ORC_SCOUT_COMPANION, 200.0f).empty())
            loi_npc_kilag_overlook::GiveNewScout(player, player);
    }
};

// 36585 Bastia (npc_pant_gob): rides the 18 script_waypoint points, the last one ends the ride
struct loi_npc_bastia : public loi_escort_base
{
    explicit loi_npc_bastia(Creature* creature) : loi_escort_base(creature) { }

    void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
    {
        if (apply && who->GetTypeId() == TYPEID_PLAYER)
            QueueStart(who->GetGUID(), true, false);
    }

    void WaypointReached(uint32 pointId) override
    {
        if (pointId == 17)
            me->DespawnOrUnsummon();
    }
};

// ---------------------------------------------------------------------------------------------------------------
// 14242 Precious Cargo   (Gyrochoppa 36127 = npc_gyrocoptere_quest_giver, flying seat 36143 = npc_girocoptere)
// Accept puts the player into a Gyrochoppa that flies the six points to the Vengeance Wake; the credit is the
// Alliance Wizard kill (SAI 36621). MoPCore summoned 39074 here, which is the 25066 bomber.
// ---------------------------------------------------------------------------------------------------------------
struct loi_npc_gyrochoppa_giver : public ScriptedAI
{
    explicit loi_npc_gyrochoppa_giver(Creature* creature) : ScriptedAI(creature) { }

    void OnQuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() != QUEST_PRECIOUS_CARGO)
            return;

        for (Creature* old : FindSummonsOf(player, NPC_GYROCHOPPA_VEHICLE, 200.0f))
            old->DespawnOrUnsummon();

        TempSummon* copter = player->SummonCreature(NPC_GYROCHOPPA_VEHICLE, me->GetPositionX(), me->GetPositionY(),
            me->GetPositionZ() + 1.0f, me->GetOrientation(), TEMPSUMMON_TIMED_DESPAWN, Milliseconds(300000));
        if (copter)
            player->CastCustomSpell(VEHICLE_SPELL_RIDE_HARDCODED, SPELLVALUE_BASE_POINT0, 1, copter, true);
    }
};

struct loi_npc_gyrochoppa : public loi_escort_base
{
    explicit loi_npc_gyrochoppa(Creature* creature) : loi_escort_base(creature) { }

    void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
    {
        if (!apply || who->GetTypeId() != TYPEID_PLAYER)
            return;

        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->SetSpeed(MOVE_FLIGHT, 3.0f);
        QueueStart(who->GetGUID(), true, false);
    }

    void WaypointReached(uint32 pointId) override
    {
        if (pointId != 6)
            return;

        // "Find the Precious Cargo!" when the gyrochoppa sets him down on the deck (wiki Precious Cargo notes), not on boarding
        if (Player* player = GetPlayerForEscort())
            Talk(0, player);

        if (Vehicle* kit = me->GetVehicleKit())
            kit->RemoveAllPassengers();

        // ... and it blows up on the deck (wiki notes). Retail: 69081 makes the player cast 66127 "Kill Credit + Explosion";
        // cast by the gyrochoppa on itself the spell shows its explosion and its KILL_CREDIT effect (target: caster, a
        // creature) gives nobody 50046, the Up, Up & Away! credit. Ours: who casts it.
        me->CastSpell(me, SPELL_GYROCHOPPA_EXPLOSION, true);
        me->DespawnOrUnsummon(1000);
    }
};

// ---------------------------------------------------------------------------------------------------------------
// 14243 Warchief's Revenge   (Thrall 36161, cyclone 36178 = npc_tornade_gob)
// Accept turns the player into the Cyclone of the Elements (vehicle bar: Lightning Strike 68445), which circles the
// Alliance ships along 32 script_waypoint points while the player slays 50 Alliance Sailors. When the quest is
// complete the cyclone flies up to the Wild Overlook (AshamaneCore lost_isles.cpp:715-781, MoPCore :741-845).
// ---------------------------------------------------------------------------------------------------------------
// 14243 places (dossier L2 F2): Thrall's accept point (smart_scripts 36161 id 3), a spot on deck 3 yd from him for a player
// who abandons in the air (ours), and the Wild Overlook landing the finished ride ends at.
static Position const CycloneAcceptPos   = { 980.924f, 3823.16f, 11.27f, 0.0f };
static Position const CycloneAbandonPos  = { 977.5f, 3822.5f, 11.3f, 0.0f };
static Position const CycloneOverlookPos = { 871.797f, 2768.51f, 119.17f, 3.0f };

// Where a logout in mid-air puts the other rides' players (OnLoadFromDB below): the gyrochoppa's drop point on the deck
// (script_waypoint 36143 point 6), 3 yd from the Rocket Sling GO 196439, the Town-In-A-Box plunger GO 201938, and 2 yd
// from the town's Foreman Dampwick 36471 (spawn 232714, phase 2048).
static Position const GyrochoppaDeckPos    = { 971.5f, 3802.3f, 14.4f, 0.0f };
static Position const RocketSlingPos       = { 876.0f, 2743.0f, 122.6f, 5.0f };
static Position const TownInABoxPlungerPos = { 913.6f, 2329.9f, 11.2f, 0.0f };
static Position const TownInABoxLandingPos = { 930.2f, 2335.5f, 5.06f, 0.0f };

// The player's cyclone: older ones go, a new one is summoned at 'where' and the player boarded (68436 = ride + the periodic
// dummy). It ends when its rider leaves (loi_npc_cyclone::EscortTick), so it is a manual-despawn summon: the old 15-min
// timer dropped a slow player into the sea by the ships in mid-quest.
static void SummonCycloneFor(Player* player, Position const& where)
{
    for (Creature* old : FindSummonsOf(player, NPC_CYCLONE_OF_THE_ELEMENTS, 300.0f))
        old->DespawnOrUnsummon();

    if (TempSummon* cyclone = player->SummonCreature(NPC_CYCLONE_OF_THE_ELEMENTS, where.GetPositionX(), where.GetPositionY(),
        where.GetPositionZ(), where.GetOrientation(), TEMPSUMMON_MANUAL_DESPAWN))
        player->CastSpell(cyclone, SPELL_CYCLONE_RIDE, true);
}

// 14243: a rider killed off his cyclone (dossier review round 1). Polled on the player (a dead player's events still run):
// once he is alive again within 300 yd of the ships with the quest still open and no vehicle - resurrected at his corpse,
// by a spell, or by the spirit healer near enough - he gets a new cyclone where he stands. Given up after 30 min or when he
// comes back far away (then the ladders, Thrall's retake after an abandon, or a relog). Ours.
static void WaitForResurrection(Player* player, uint32 waited)
{
    if (!player->IsInWorld() || player->GetMapId() != 648 || waited > 30 * MINUTE * IN_MILLISECONDS
        || player->GetQuestStatus(QUEST_WARCHIEFS_REVENGE) != QUEST_STATUS_INCOMPLETE)
        return;

    if (player->IsAlive() && !player->IsBeingTeleported())
    {
        if (!player->GetVehicle()
            && player->GetExactDist2d(CycloneAcceptPos.GetPositionX(), CycloneAcceptPos.GetPositionY()) <= 300.0f)
            SummonCycloneFor(player, player->GetPosition());
        return;
    }

    player->m_Events.Schedule(1000, [player, waited]()
    {
        WaitForResurrection(player, waited + 1000);
    });
}

struct loi_npc_thrall_warchief : public ScriptedAI
{
    explicit loi_npc_thrall_warchief(Creature* creature) : ScriptedAI(creature) { }

    void OnQuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() != QUEST_WARCHIEFS_REVENGE)
            return;

        Talk(uint8(urand(0, 1)), player);
        SummonCycloneFor(player, CycloneAcceptPos);
    }
};

// 68838 / 68840 "Warchief's Revenge: Rope Ladder A/B - Cover": cast on the player who clicks the Rope Ladder 196396 / 196397
// at the hull of the Vengeance Wake (GO type 22, phase 1032). The script effect makes him climb: he casts the matching jump
// 68488 / 68489 (JUMP_DEST to spell_target_position: the lower deck beside each ladder). Without it a player who fell or
// was dropped into the sea during 14243 could not get back to Thrall (dossier L2 F1). Sourced: the GO -> spell -> jump
// pairing by name and id block; the destinations are mop's rows (MoPCore lineage, not in either TDB).
class loi_spell_rope_ladder_cover : public SpellScript
{
    PrepareSpellScript(loi_spell_rope_ladder_cover);

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        Unit* target = GetHitUnit();
        if (!target || target->GetTypeId() != TYPEID_PLAYER || target->GetVehicle())
            return;

        target->CastSpell(target, GetSpellInfo()->Id == SPELL_ROPE_LADDER_A_COVER ? SPELL_ROPE_LADDER_A : SPELL_ROPE_LADDER_B, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(loi_spell_rope_ladder_cover::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

struct loi_npc_cyclone : public loi_escort_base
{
    enum Points
    {
        POINT_FINISH_1  = 1001,
        POINT_FINISH_2  = 1002
    };

    explicit loi_npc_cyclone(Creature* creature) : loi_escort_base(creature), _checkTimer(1000), _boardWait(10000), _yellTimer(15000),
        _finishing(false), _hadPassenger(false) { }

    // the abandon hook leaves the finishing flight alone (the quest is complete then, the player is flown to the Overlook)
    bool IsFinishing() const { return _finishing; }

    void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
    {
        if (!apply || who->GetTypeId() != TYPEID_PLAYER)
            return;

        _hadPassenger = true;
        _riderGuid = who->GetGUID();
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->SetSpeed(MOVE_FLIGHT, 3.0f);
        QueueStart(who->GetGUID(), true, true);
    }

    void WaypointReached(uint32 /*pointId*/) override { }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (id == POINT_FINISH_1)
        {
            me->GetMotionMaster()->MovePoint(POINT_FINISH_2, 863.672180f, 2778.023193f, 126.243454f, false);
            return;
        }

        if (id == POINT_FINISH_2)
        {
            Finish();
            return;
        }

        npc_escortAI::MovementInform(type, id);
    }

protected:
    void EscortTick(uint32 diff) override
    {
        if (_finishing)
            return;

        if (!_hadPassenger)
        {
            // the ride cast failed (player gone, already seated): nobody else will ever board this one
            if (_boardWait > diff)
                _boardWait -= diff;
            else
                me->DespawnOrUnsummon();
            return;
        }

        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }

        _checkTimer = 1000;

        Vehicle* kit = me->GetVehicleKit();
        Unit* passenger = kit ? kit->GetPassenger(0) : nullptr;
        Player* player = passenger ? passenger->ToPlayer() : nullptr;
        if (!player)
        {
            // the driver left (dismounted, died, logged out); a rider who died gets a new cyclone once he is alive again
            if (Player* rider = ObjectAccessor::GetPlayer(*me, _riderGuid))
                if (!rider->IsAlive() && rider->GetQuestStatus(QUEST_WARCHIEFS_REVENGE) == QUEST_STATUS_INCOMPLETE)
                    WaitForResurrection(rider, 0);
            me->DespawnOrUnsummon();
            return;
        }

        if (player->GetQuestStatus(QUEST_WARCHIEFS_REVENGE) == QUEST_STATUS_COMPLETE)
        {
            _finishing = true;
            // "Heading to the Wild Overlook." (broadcast 40144, the cyclone's emote to its rider)
            Talk(TEXT_CYCLONE_HEADING_TO_OVERLOOK, player);
            SetEscortPaused(true);
            me->SetSpeed(MOVE_FLIGHT, 5.0f);
            me->GetMotionMaster()->MovePoint(POINT_FINISH_1, 885.869568f, 3104.882324f, 175.560944f, false);
            return;
        }

        // Thrall calls the storm while the player flies (wiki Warchief's Revenge notes: six yells; groups 0/1 are said on
        // accept, group 2 holds the other four). Personal to the rider, one every 15 s; the timing is ours.
        if (_yellTimer > 1000)
            _yellTimer -= 1000;
        else
        {
            _yellTimer = 15000;
            if (Creature* thrall = me->FindNearestCreature(NPC_THRALL_WARCHIEF, 300.0f))
                thrall->AI()->Talk(TEXT_THRALL_STORM_YELLS, player);
        }
    }

private:
    void Finish()
    {
        if (Vehicle* kit = me->GetVehicleKit())
        {
            if (Unit* passenger = kit->GetPassenger(0))
            {
                if (Player* player = passenger->ToPlayer())
                {
                    kit->RemoveAllPassengers();
                    // the Wild Overlook landing the old hack used (LoA 36161 smart_scripts id 1)
                    player->NearTeleportTo(CycloneOverlookPos.GetPositionX(), CycloneOverlookPos.GetPositionY(),
                        CycloneOverlookPos.GetPositionZ(), CycloneOverlookPos.GetOrientation());
                }
            }
        }

        me->DespawnOrUnsummon(500);
    }

    uint32 _checkTimer;
    uint32 _boardWait;
    uint32 _yellTimer;
    ObjectGuid _riderGuid;
    bool _finishing;
    bool _hadPassenger;
};

// ---------------------------------------------------------------------------------------------------------------
// 14244 Up, Up & Away!   (GO 196439 = gob_fronde_gobelin, rockets 36505 / 36514 = npc_fusee_gob)
// The Rocket Sling gossip option (menu 10808 "Up, Up & Away!") seats the player in a Sling Rocket 36505 that flies the
// four points to the Landing Site; the credit (50046) is given on arrival. Gallywix's own rocket 36514
// (summoned by his SAI via 68819, npc_fusee_gob) flies the same path without a passenger.
// ---------------------------------------------------------------------------------------------------------------
struct loi_go_rocket_sling : public GameObjectAI
{
    explicit loi_go_rocket_sling(GameObject* go) : GameObjectAI(go) { }

    bool OnGossipSelect(Player* player, uint32 /*sender*/, uint32 action) override
    {
        if (action != 0)
            return false;

        player->PlayerTalkClass->SendCloseGossip();

        if (player->GetQuestStatus(QUEST_UP_UP_AND_AWAY) == QUEST_STATUS_NONE || player->GetVehicle())
            return true;

        TempSummon* rocket = player->SummonCreature(NPC_SLING_ROCKET_PLAYER, me->GetPositionX(), me->GetPositionY(),
            me->GetPositionZ() + 3.0f, me->GetOrientation(), TEMPSUMMON_TIMED_DESPAWN, Milliseconds(120000));
        if (rocket)
            player->CastCustomSpell(VEHICLE_SPELL_RIDE_HARDCODED, SPELLVALUE_BASE_POINT0, 1, rocket, true);

        return true;
    }
};

struct loi_npc_sling_rocket : public loi_escort_base
{
    explicit loi_npc_sling_rocket(Creature* creature) : loi_escort_base(creature) { }

    void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
    {
        if (!apply || who->GetTypeId() != TYPEID_PLAYER)
            return;

        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->SetSpeed(MOVE_FLIGHT, 5.0f);
        QueueStart(who->GetGUID(), true, false);
    }

    void WaypointReached(uint32 pointId) override
    {
        if (pointId != 3)
            return;

        if (Player* player = GetPlayerForEscort())
            player->KilledMonsterCredit(NPC_UP_UP_AND_AWAY_CREDIT);

        if (Vehicle* kit = me->GetVehicleKit())
            kit->RemoveAllPassengers();
        me->DespawnOrUnsummon(1000);
    }
};

// 36514 Gallywix's own Sling Rocket (68819 -> 68817, accessory Gallywix 36403): "Gallywix runs to the rocket sling and takes
// off" (wiki). It used to fly the player's four points (script_waypoint 36514 = 36505's) and come down beside Dampwick at the
// Landing Site, where a player who had already landed saw him arrive and vanish (walk LW3-M5). It now climbs away from the
// sling to the west, out over the sea and well away from the player's route, and is gone. Ours: the course; no source says
// where he went.
struct loi_npc_gallywix_rocket : public ScriptedAI
{
    enum Points
    {
        POINT_CLIMB     = 1,
        POINT_AWAY      = 2,
    };

    explicit loi_npc_gallywix_rocket(Creature* creature) : ScriptedAI(creature), _launchTimer(1500), _launched(false) { }

    void Reset() override
    {
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->SetSpeed(MOVE_FLIGHT, 5.0f);
    }

    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }
    void OnCharmed(bool /*apply*/) override { }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE)
            return;

        if (id == POINT_CLIMB)
            me->GetMotionMaster()->MovePoint(POINT_AWAY, me->GetPositionX() - 320.0f, me->GetPositionY() - 180.0f, 330.0f, false);
        else if (id == POINT_AWAY)
            me->DespawnOrUnsummon();
    }

    void UpdateAI(uint32 diff) override
    {
        if (_launched)
            return;

        // give the accessory (Gallywix) a moment to take his seat
        if (_launchTimer > diff)
        {
            _launchTimer -= diff;
            return;
        }

        _launched = true;
        me->GetMotionMaster()->MovePoint(POINT_CLIMB, me->GetPositionX() - 25.0f, me->GetPositionY() - 30.0f, me->GetPositionZ() + 90.0f,
            false);
    }

private:
    uint32 _launchTimer;
    bool _launched;
};

// ---------------------------------------------------------------------------------------------------------------
// LI-C2 (goblin start pass, 2026-12; internal notes lost-isles dossiers L3 / L5): the naga arc (24864 / 24868), the
// Town-in-a-Box scenes (24671 clucker flight, 24741 raptor at the trap), the Dire Strait boundary (24817) and the
// Gallywix Labor Mine followers (25110-25184). The ids below are used by these classes only.
// ---------------------------------------------------------------------------------------------------------------
enum LostIslesC2Ids
{
    // 24858 / 24864 / 24868
    QUEST_BILGEWATER_CARTEL_REPRESENT   = 24858,
    NPC_ACE_ESCORT                      = 38455,    // 72058 "Surrender Or Else!: Summon Ace" (retail; 39198 is 25122's follower)
    NPC_NAGA_HATCHLING_ESCORT           = 38457,    // 72073 "Surrender Or Else!: Summon Naga Hatchlings", bp 12
    SPELL_GOBLIN_BANNER_AURA            = 72077,
    FACTION_VASHJELAN_NAGA              = 960,      // Faction.dbc of FactionTemplate 1771 (Vashj'elan Warrior / Siren)
    FACTION_TEMPLATE_VASHJELAN_NAGA     = 1771,
    FACTION_TEMPLATE_MONSTER            = 14,
    FACTION_TEMPLATE_FRIENDLY           = 35,
    ZONE_LOST_ISLES                     = 4720,
    SURRENDER_HATCHLINGS                = 12,

    // Ace 38455 creature_text groups (broadcast 38356-38381, TextRange 5: Ace is a personal summon)
    ACE_SAY_LEASH                       = 0,
    ACE_SAY_READY                       = 1,
    ACE_YELL_MARCH                      = 2,        // random of four
    ACE_YELL_COME_OUT                   = 3,
    ACE_SAY_OUT_OF_HERE                 = 4,

    // Faceless of the Deep 38448 creature_text groups
    FACELESS_YELL_WHO_DARES             = 0,
    FACELESS_YELL_REMEMBER              = 1,
    FACELESS_YELL_CARE_NOTHING          = 2,
    FACELESS_YELL_YOU_WILL_DIE          = 3,

    // 24671 Cluster Cluck
    QUEST_CLUSTER_CLUCK                 = 24671,
    SPELL_REMOTE_CONTROL_FIREWORKS      = 71170,
    SPELL_FIREWORKS_VISUAL              = 74177,
    NPC_WILD_CLUCKER_CREDIT             = 38117,

    // 24741 Trading Up
    NPC_SPINY_RAPTOR                    = 38187,
    SPELL_WILD_CLUCKER_EGG_VISUAL       = 71355,
    SPELL_SUMMON_SPINY_RAPTOR_EGG       = 66726,    // condition 13 -> the nearest Raptor Trap 201972

    // 24817 A Goblin in Shark's Clothing
    AREA_DIRE_STRAIT                    = 4816,
    SPELL_LEAVING_DIRE_STRAIT_WARNING   = 71749,    // 15 s, on the shark and its master
    SPELL_INVOLUNTARY_EXIT_EFFECT       = 71685,    // jump to spell_target_position (the middle controller, TDB spot)
    SHARK_WHISPER_RETURN                = 0,        // creature_text 38318 (boss whispers to the driver)
    SHARK_WHISPER_REPAIR                = 1,

    // 25110 / 25122 / 25184 mine followers
    QUEST_MORALE_BOOST                  = 25122,
    NPC_ASSISTANT_GREELY_FOLLOWER       = 39199,
    NPC_ASSISTANT_GREELY_MINE           = 38124,
    SPELL_ON_FIRST_SUMMONS_OF_GREELY    = 73607,    // 1 s, one tick of 73631 "Dummy To Assistant Greely" (her yell, LI-Q2 SAI)
};

// The route Ace leads from Megs's hill to the south island (ours: naga spawn spots of the ruins, which stand on walkable
// ground, then the quest POI 24868 beside the Faceless of the Deep Void Zone). Driven point by point (archetypes: a long
// road is not one spline).
Position const AceRoute[] =
{
    { 582.95f, 2000.87f, 11.61f },  // 232824
    { 513.74f, 2017.16f,  3.74f },  // 233254
    { 458.05f, 1950.28f, -0.49f },  // 233228
    { 407.69f, 1944.69f,  0.84f },  // 233192
    { 335.87f, 1920.97f, -0.27f },  // 233194
    { 273.98f, 1950.98f,  1.02f },  // 233125
    { 228.59f, 1956.79f, -0.47f },  // 233084
    { 192.12f, 1956.87f,  2.64f },  // 233255
    { 138.85f, 1938.41f,  8.50f },  // quest POI 24868, 7 yd east of the void zone
};
uint32 const AceRouteSize = sizeof(AceRoute) / sizeof(AceRoute[0]);

Position const FacelessVoidZone     = { 131.564f, 1938.32f, 8.62286f };    // 38450 spawn 233497
float const FacelessRiseStartZ      = -2.43f;   // TDB 12.1.0: the retail Faceless sniffed below the void zone
float const FacelessHoverZ          = 10.6f;    // the hover height the old script summoned him at
float const FacelessGroundZ         = 8.44f;    // the old static 233496

// 24868: "the naga are merely unfriendly instead of actively hostile" while the quest is in the log (wiki); hostile
// again after a death, a logout or leaving (comments 2010-12-22 / 2011-01-03). 72002 (retail spell_area aura) is not
// in the 5.4.8 Spell.dbc, so the reaction is forced here (ours: the mechanism).
static void SetVashjelanNagaCalm(Player* player, bool apply)
{
    FactionTemplateEntry const* naga = sFactionTemplateStore.LookupEntry(FACTION_TEMPLATE_VASHJELAN_NAGA);
    if (!naga)
        return;

    bool const has = player->GetReputationMgr().GetForcedRankIfAny(naga) != nullptr;
    if (has == apply)
        return;

    player->GetReputationMgr().ApplyForceReaction(FACTION_VASHJELAN_NAGA, REP_UNFRIENDLY, apply);
    player->GetReputationMgr().SendForceReactions();
}

static Creature* FindLivingSummonOf(Unit* owner, uint32 entry, float range)
{
    for (Creature* creature : FindSummonsOf(owner, entry, range))
        if (creature->IsAlive() && !creature->IsDestroyedObject())
            return creature;
    return nullptr;
}

// Ace and his hatchlings for this player (Megs on accept, Megs's gossip, login). Any older Ace of his goes first.
static void SummonSurrenderEscort(Player* player)
{
    for (Creature* old : FindSummonsOf(player, NPC_ACE_ESCORT, 200.0f))
        if (old->IsAIEnabled)
            old->AI()->DoAction(0);     // dismiss: Ace takes his hatchlings with him

    player->SummonCreature(NPC_ACE_ESCORT, player->GetPosition(), TEMPSUMMON_TIMED_DESPAWN, Milliseconds(900000), 0,
        player->GetGUID());
}

// ---------------------------------------------------------------------------------------------------------------
// 24864 Irresistible Pool Pony   (hatchlings 38412 / 44578 / 44579 / 44580 = npc_young_naga_gob)
// A player carrying the Pool Pony aura 71914 within 10 yd makes the hatchling follow him as the summoned companion
// 44589 and credits 38413 (spellclick 71916 is not in the DBC set, so the LoA SAI could never fire).
// The hatchlings live on the lake floor (spawn z -30 to -56, the same in the reference 5.4.8 world DB), and 71914 is
// dropped on leaving the water (aura interrupt flag 0x100), so the player has to dive to them with the pony up; the
// 10 yd check is 3D. The retail right-click on a hatchling ("talk" icon, npc_spellclick_spells 71916 with the quest
// condition) lures it too: Unit::HandleSpellClick still calls OnSpellClick when the click spell is missing.
// Megs 38432 (npc_megs_isle_gob) dismisses the companions on turn-in; loi_npc_pool_pony_hatchling (44589) dismisses
// itself when its player is gone or no longer on the quest (L3 F11).
// ---------------------------------------------------------------------------------------------------------------
struct loi_npc_young_naga : public ScriptedAI
{
    explicit loi_npc_young_naga(Creature* creature) : ScriptedAI(creature), _timer(1000) { }

    void Reset() override
    {
        _timer = 1000;
        me->GetMotionMaster()->MoveRandom(5.0f);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }

        _timer = 1000;

        std::list<Player*> players;
        me->GetPlayerListInGrid(players, 10.0f);
        for (Player* player : players)
        {
            if (!player->HasAura(SPELL_POOL_PONY_AURA) || player->GetQuestStatus(QUEST_IRRESISTIBLE_POOL_PONY) != QUEST_STATUS_INCOMPLETE)
                continue;

            Lure(player);
            break;
        }
    }

    // CMSG_SPELLCLICK has no range check (SpellHandler.cpp HandleSpellClick), so the click must come from within the
    // same 10 yd as the proximity lure; the quest condition is the one on the npc_spellclick_spells row.
    void OnSpellClick(Unit* clicker, bool& /*result*/) override
    {
        Player* player = clicker ? clicker->ToPlayer() : nullptr;
        if (!player || !me->IsAlive() || !player->IsAlive() || !me->IsWithinDistInMap(player, 10.0f) ||
            player->GetQuestStatus(QUEST_IRRESISTIBLE_POOL_PONY) != QUEST_STATUS_INCOMPLETE)
            return;

        Lure(player);
    }

private:
    void Lure(Player* player)
    {
        if (TempSummon* naga = player->SummonCreature(NPC_NAGA_HATCHLING_COMPANION, me->GetPositionX(), me->GetPositionY(),
            me->GetPositionZ(), me->GetOrientation(), TEMPSUMMON_CORPSE_TIMED_DESPAWN, Milliseconds(40000)))
        {
            naga->CastSpell(naga, SPELL_HATCHLING_PROXIMITY_MASTER, true);
            naga->GetMotionMaster()->MoveFollow(player, float(urand(1, 4)), float(urand(0, 6)));
            player->KilledMonsterCredit(NPC_NAGA_HATCHLING_CREDIT);
        }

        me->DespawnOrUnsummon();
    }

    uint32 _timer;
};

// 44589 Naga Hatchling (the lured companion of 24864). It was a TEMPSUMMON_CORPSE_TIMED_DESPAWN with no AI: alive it
// never went, so an abandon, a logout or a teleport left up to 12 of them standing for good (L3 F11). Now it goes when
// its player is gone, more than 150 yd away, or no longer has 24864 taken (abandoned) or has handed it in; Megs's
// turn-in dismissal stays the normal end. Ours: the 150 yd leash and the 2 s check.
struct loi_npc_pool_pony_hatchling : public ScriptedAI
{
    explicit loi_npc_pool_pony_hatchling(Creature* creature) : ScriptedAI(creature), _timer(2000) { }

    void Reset() override { me->SetReactState(REACT_PASSIVE); }
    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }
        _timer = 2000;

        TempSummon* summon = me->ToTempSummon();
        Player* player = summon ? ObjectAccessor::GetPlayer(*me, summon->GetSummonerGUID()) : nullptr;
        if (!player || !player->IsInWorld() || !me->IsWithinDistInMap(player, 150.0f))
        {
            me->DespawnOrUnsummon();
            return;
        }

        QuestStatus const status = player->GetQuestStatus(QUEST_IRRESISTIBLE_POOL_PONY);
        if (status == QUEST_STATUS_NONE || status == QUEST_STATUS_REWARDED)
            me->DespawnOrUnsummon();
    }

private:
    uint32 _timer;
};

// ---------------------------------------------------------------------------------------------------------------
// 24858 / 24864 / 24868 / 24897   (Megs 38432 = npc_megs_isle_gob)
// 24858 accept: "You hear that, naga? ..." (wiki Bilgewater Cartel Represent "On accept"; it was said on 24868, L3 F10).
// 24868 accept: Ace 38455 and his 12 hatchlings come for this player (retail 72001 -> 72058 / 72073). Talking to Megs
// while 24868 is not done and no Ace or Faceless of the player's is about brings Ace again (ours: after a death far
// away, or if Ace gave up waiting).
// 24864 turn-in dismisses the pool-pony hatchlings. 24897 accept: her line only - the phase aura 68481 it also cast was
// stripped by the next area-aura pass and QP06 already gives that phase (LP.md 2; L3 B5).
// ---------------------------------------------------------------------------------------------------------------
struct loi_npc_megs : public ScriptedAI
{
    explicit loi_npc_megs(Creature* creature) : ScriptedAI(creature) { }

    void OnQuestAccept(Player* player, Quest const* quest) override
    {
        switch (quest->GetQuestId())
        {
            case QUEST_BILGEWATER_CARTEL_REPRESENT:
                Talk(0, player);
                break;
            case QUEST_SURRENDER_OR_ELSE:
                SummonSurrenderEscort(player);
                break;
            case QUEST_IRRESISTIBLE_POOL_PONY:
                Talk(1, player);
                break;
            case QUEST_GET_BACK_TO_TOWN:
                Talk(2, player);
                break;
            default:
                break;
        }
    }

    bool OnGossipHello(Player* player) override
    {
        if (player->GetQuestStatus(QUEST_SURRENDER_OR_ELSE) == QUEST_STATUS_INCOMPLETE &&
            !FindLivingSummonOf(player, NPC_ACE_ESCORT, 200.0f) && !FindLivingSummonOf(player, NPC_FACELESS_OF_THE_DEEP, 200.0f))
            SummonSurrenderEscort(player);

        return false;
    }

    void OnQuestReward(Player* player, Quest const* quest, uint32 /*opt*/) override
    {
        if (quest->GetQuestId() != QUEST_IRRESISTIBLE_POOL_PONY)
            return;

        for (Creature* hatchling : FindSummonsOf(player, NPC_NAGA_HATCHLING_COMPANION, 900.0f))
            hatchling->DespawnOrUnsummon();
    }
};

// ---------------------------------------------------------------------------------------------------------------
// 24868 Surrender or Else!   Ace 38455 = npc_crack_isle_gob (L3 B1)
// What the player sees (wiki Surrender or Else!, comments): Ace, a goblin banner on his back (72077), with twelve naga
// hatchlings on a short leash says "I got these little hellions on a short leash..." and "You ready to make their leader
// surrender, buddy? Okay, here we go." and leads them through the ruins to the south island, yelling one of four lines
// on the way, waiting whenever the player falls behind. The naga are unfriendly, not hostile, while the player is with
// him. At the island he yells "Alright, naga leader, come on out...!"; a Faceless of the Deep rises from below the black
// void zone and hovers, yells "WHO DARES?!", "Little goblins? ...", "I care nothing for your threats..."; Ace says "Um,
// dude, this does not look good. I'm out of here!" and runs off with the hatchlings; the Faceless yells "Now, young <name>,
// you will die!", drops to the ground and attacks the player. Kill -> "Leader of the naga dealt with".
// Sourced: the sequence and every line (wiki; broadcast_text 38356-38381 / 38338-38359), the spells 72058 / 72073 (12) /
// 72077, the Faceless below the void zone (TDB 12.1.0 z -2.43). Ours: the route points, running speed, the 30 yd wait,
// the 10 yd trigger, the timings, the calm mechanism, the 150 yd / 90 s give-up and the re-summons (Megs, login).
// Actors: Ace and the hatchlings are personal summons (retail SummonProperties 492 / 2907 flag 0x10): this core shows
// them to the player and his group (CheckPrivateObjectOwnerVisibility), the lines go to him only; the Faceless is
// not (a group member can help, the kill credits by entry). The static Faceless 233496 is hidden (LI-P, option a).
// ---------------------------------------------------------------------------------------------------------------
struct loi_npc_crack : public ScriptedAI
{
    enum Stage
    {
        STAGE_INTRO,
        STAGE_LEAD,
        STAGE_AT_SPOT,
        STAGE_SCENE,
        STAGE_LEAVE
    };

    explicit loi_npc_crack(Creature* creature) : ScriptedAI(creature), _stage(STAGE_INTRO), _timer(5000), _tick(1000), _yellTimer(9000),
        _legTimer(0), _farTimer(0), _point(0), _step(0), _arrived(false) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner ? summoner->ToPlayer() : nullptr;
        if (!player)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _playerGuid = player->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetWalk(false);
        me->CastSpell(me, SPELL_GOBLIN_BANNER_AURA, true);

        // lead from the route point nearest to where he appears (Megs's hill on accept; anywhere on the way after a login)
        float best = 0.0f;
        for (uint32 i = 0; i < AceRouteSize; ++i)
        {
            float const dist = me->GetExactDist2d(AceRoute[i].GetPositionX(), AceRoute[i].GetPositionY());
            if (i == 0 || dist < best)
            {
                best = dist;
                _point = i;
            }
        }

        for (uint32 i = 0; i < SURRENDER_HATCHLINGS; ++i)
        {
            float const angle = float(M_PI) * 2.0f * float(i) / float(SURRENDER_HATCHLINGS);
            Position pos = me->GetNearPosition(2.0f, angle);
            if (TempSummon* hatchling = me->SummonCreature(NPC_NAGA_HATCHLING_ESCORT, pos, TEMPSUMMON_TIMED_DESPAWN, Milliseconds(900000), 0,
                player->GetGUID()))
            {
                hatchling->SetReactState(REACT_PASSIVE);
                hatchling->GetMotionMaster()->MoveFollow(me, 1.5f + float(i % 3), angle);
                _hatchlings.push_back(hatchling->GetGUID());
            }
        }

        SetVashjelanNagaCalm(player, true);
        Talk(ACE_SAY_LEASH, player);
        _stage = STAGE_INTRO;
        _timer = 5000;
    }

    // 0 = dismiss (an older Ace when a new one is summoned, or the quest is gone)
    void DoAction(int32 /*action*/) override
    {
        Dismiss();
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == POINT_MOTION_TYPE && id == _point)
            _arrived = true;
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        if (_playerGuid.IsEmpty())
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGuid);
        if (!player || !player->IsInWorld())
        {
            Dismiss();
            return;
        }

        if (_stage < STAGE_SCENE)
        {
            // abandoned, or the Faceless already dealt with (another copy, a group member's kill)
            if (player->GetQuestStatus(QUEST_SURRENDER_OR_ELSE) != QUEST_STATUS_INCOMPLETE)
            {
                Dismiss();
                return;
            }

            // gave up: the player went away (a death far off, a hearth); Megs brings him back
            if (!me->IsWithinDistInMap(player, 150.0f))
            {
                _farTimer += diff;
                if (_farTimer >= 90000)
                {
                    Dismiss();
                    return;
                }
            }
            else
                _farTimer = 0;

            // the naga stay calm while the player is with Ace (again after a death once he is back); any death (drowning,
            // a fall, not only a creature's kill) ends it
            if (!player->IsAlive())
                SetVashjelanNagaCalm(player, false);
            else if (me->IsWithinDistInMap(player, 40.0f))
                SetVashjelanNagaCalm(player, true);
        }
        else if (_stage == STAGE_SCENE && player->GetQuestStatus(QUEST_SURRENDER_OR_ELSE) == QUEST_STATUS_NONE)
        {
            Dismiss();      // abandoned during the scene: the Faceless he called goes with him (Dismiss)
            return;
        }

        if (_stage == STAGE_LEAD)
        {
            if (_yellTimer > diff)
                _yellTimer -= diff;
            else
            {
                Talk(ACE_YELL_MARCH, player);
                _yellTimer = urand(9000, 12000);
            }
        }

        if (_stage == STAGE_LEAD || _stage == STAGE_AT_SPOT)
        {
            if (_tick > diff)
            {
                _tick -= diff;
                return;
            }
            _tick = 1000;
            Lead(player);
            return;
        }

        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }

        switch (_stage)
        {
            case STAGE_INTRO:
                Talk(ACE_SAY_READY, player);
                _stage = STAGE_LEAD;
                MoveToPoint();
                break;
            case STAGE_SCENE:
                SceneStep(player);
                break;
            case STAGE_LEAVE:
                Dismiss();
                break;
            default:
                break;
        }
    }

    void Unsummoned() override
    {
        DespawnHatchlings();
    }

private:
    void MoveToPoint()
    {
        _arrived = false;
        _legTimer = 0;
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MovePoint(_point, AceRoute[_point]);
    }

    void Lead(Player* player)
    {
        if (_stage == STAGE_AT_SPOT)
        {
            // the player steps up to him: the leader is called out
            if (player->IsAlive() && (me->IsWithinDistInMap(player, 10.0f) || player->GetExactDist2d(FacelessVoidZone.GetPositionX(),
                FacelessVoidZone.GetPositionY()) < 15.0f))
            {
                _stage = STAGE_SCENE;
                _step = 0;
                _timer = 0;
            }
            return;
        }

        if (!_arrived)
        {
            _legTimer += 1000;
            if (_legTimer >= 60000)   // stuck on a leg (path finding): put him on the point
            {
                me->NearTeleportTo(AceRoute[_point].GetPositionX(), AceRoute[_point].GetPositionY(), AceRoute[_point].GetPositionZ(),
                    me->GetOrientation());
                _arrived = true;
            }
            return;
        }

        if (_point + 1 >= AceRouteSize)
        {
            me->SetFacingTo(me->GetAbsoluteAngle(FacelessVoidZone.GetPositionX(), FacelessVoidZone.GetPositionY()));
            _stage = STAGE_AT_SPOT;
            return;
        }

        // wait for the player (dead, or more than 30 yd behind; a player who ran ahead - nearer the island than Ace - is
        // not waited for)
        float const aceToGoal = me->GetExactDist2d(AceRoute[AceRouteSize - 1].GetPositionX(), AceRoute[AceRouteSize - 1].GetPositionY());
        float const playerToGoal = player->GetExactDist2d(AceRoute[AceRouteSize - 1].GetPositionX(), AceRoute[AceRouteSize - 1].GetPositionY());
        if (!player->IsAlive() || (!me->IsWithinDistInMap(player, 30.0f) && playerToGoal > aceToGoal))
        {
            me->SetFacingToObject(player);
            return;
        }

        ++_point;
        MoveToPoint();
    }

    void SceneStep(Player* player)
    {
        Creature* faceless = ObjectAccessor::GetCreature(*me, _facelessGuid);
        switch (_step++)
        {
            case 0:
            {
                Talk(ACE_YELL_COME_OUT, player);
                _driveFaceless = false;
                if (Creature* old = FindSceneFaceless(player))
                    _facelessGuid = old->GetGUID();     // his own already fighting, or a group member's: not driven here
                else if (TempSummon* naga = player->SummonCreature(NPC_FACELESS_OF_THE_DEEP, FacelessVoidZone.GetPositionX(),
                    FacelessVoidZone.GetPositionY(), FacelessRiseStartZ, me->GetAbsoluteAngle(player), TEMPSUMMON_TIMED_OR_CORPSE_DESPAWN,
                    Milliseconds(600000)))
                {
                    // rises from below the void zone and hovers (wiki: "appears from below", "stops hovering")
                    naga->SetFaction(FACTION_TEMPLATE_FRIENDLY);
                    naga->SetReactState(REACT_PASSIVE);
                    naga->SetUnitFlag(UNIT_FLAG_IMMUNE_TO_PC);
                    naga->SetCanFly(true);
                    naga->SetDisableGravity(true);
                    naga->GetMotionMaster()->MovePoint(1, FacelessVoidZone.GetPositionX(), FacelessVoidZone.GetPositionY(), FacelessHoverZ,
                        false);
                    _facelessGuid = naga->GetGUID();
                    _driveFaceless = true;
                }
                _timer = 4000;
                break;
            }
            case 1:
                if (faceless && _driveFaceless)
                {
                    faceless->SetFacingToObject(player);
                    faceless->AI()->Talk(FACELESS_YELL_WHO_DARES, player);
                }
                _timer = 4000;
                break;
            case 2:
                if (faceless && _driveFaceless)
                    faceless->AI()->Talk(FACELESS_YELL_REMEMBER, player);
                _timer = 5000;
                break;
            case 3:
                if (faceless && _driveFaceless)
                    faceless->AI()->Talk(FACELESS_YELL_CARE_NOTHING, player);
                _timer = 5000;
                break;
            case 4:
                Talk(ACE_SAY_OUT_OF_HERE, player);
                // runs off the way he came, the hatchlings with him
                me->GetMotionMaster()->Clear();
                me->GetMotionMaster()->MovePoint(100, AceRoute[AceRouteSize >= 3 ? AceRouteSize - 3 : 0]);
                _timer = 3000;
                break;
            case 5:
                if (faceless && _driveFaceless)
                    faceless->AI()->Talk(FACELESS_YELL_YOU_WILL_DIE, player);
                _timer = 2500;
                break;
            case 6:
            default:
                if (faceless && faceless->IsAlive() && !_driveFaceless)
                {
                    // a group member's (his Ace turns it) or his own from before: join in once it is hostile
                    if (faceless->GetFaction() != FACTION_TEMPLATE_FRIENDLY && !faceless->IsInCombat() && player->IsAlive() &&
                        faceless->IsWithinDistInMap(player, 60.0f))
                        faceless->AI()->AttackStart(player);
                }
                else if (faceless && faceless->IsAlive())
                {
                    faceless->GetMotionMaster()->Clear();
                    faceless->SetCanFly(false);
                    faceless->SetDisableGravity(false);
                    faceless->SetHomePosition(FacelessVoidZone.GetPositionX(), FacelessVoidZone.GetPositionY(), FacelessGroundZ,
                        faceless->GetOrientation());
                    faceless->SetFaction(FACTION_TEMPLATE_MONSTER);
                    faceless->RemoveUnitFlag(UNIT_FLAG_IMMUNE_TO_PC);
                    faceless->SetReactState(REACT_AGGRESSIVE);
                    if (player->IsAlive() && faceless->IsWithinDistInMap(player, 60.0f))
                        faceless->AI()->AttackStart(player);
                }
                _stage = STAGE_LEAVE;
                _timer = 8000;
                break;
        }
    }

    void DespawnHatchlings()
    {
        for (ObjectGuid const& guid : _hatchlings)
            if (Creature* hatchling = ObjectAccessor::GetCreature(*me, guid))
                hatchling->DespawnOrUnsummon();
        _hatchlings.clear();
    }

    void Dismiss()
    {
        // a Faceless this Ace called that has not yet turned on the player (logout, abandon during the scene) would hover
        // friendly and unattackable for 10 min and block the next Ace (LW4 W3)
        if (_driveFaceless && _stage == STAGE_SCENE)
            if (Creature* faceless = ObjectAccessor::GetCreature(*me, _facelessGuid))
                if (faceless->IsAlive() && faceless->GetFaction() == FACTION_TEMPLATE_FRIENDLY)
                    faceless->DespawnOrUnsummon();

        DespawnHatchlings();
        _playerGuid.Clear();
        me->DespawnOrUnsummon();
    }

    // A Faceless already up at the void zone for this player or a member of his group (one actor per group, LW4): a group
    // of two gets one Faceless, the second Ace only calls and runs.
    Creature* FindSceneFaceless(Player* player)
    {
        std::list<Creature*> found;
        me->GetCreatureListWithEntryInGrid(found, NPC_FACELESS_OF_THE_DEEP, 40.0f);
        for (Creature* faceless : found)
        {
            if (!faceless->IsAlive() || faceless->IsDestroyedObject() || !faceless->IsSummon())
                continue;
            Unit* summoner = faceless->ToTempSummon()->GetSummoner();
            Player* owner = summoner ? summoner->ToPlayer() : nullptr;
            if (owner && (owner == player || player->IsInSameGroupWith(owner)))
                return faceless;
        }
        return nullptr;
    }

    Stage _stage;
    uint32 _timer;
    uint32 _tick;
    uint32 _yellTimer;
    uint32 _legTimer;
    uint32 _farTimer;
    uint32 _point;
    uint32 _step;
    bool _arrived;
    bool _driveFaceless = false;
    ObjectGuid _playerGuid;
    ObjectGuid _facelessGuid;
    std::vector<ObjectGuid> _hatchlings;
};

// ---------------------------------------------------------------------------------------------------------------
// Quest exits of the L1/L2 quests that no NPC sees: abandoning a quest whose state lives on the player or in his summons.
// Player::RemoveActiveQuest runs this hook on abandon AND on every hand-in (Player::RewardQuest removes the active quest
// before marking it rewarded), so each branch must be harmless after a normal turn-in.
// ---------------------------------------------------------------------------------------------------------------
class loi_player_lost_isles_quest_exits : public PlayerScript
{
public:
    loi_player_lost_isles_quest_exits() : PlayerScript("loi_player_lost_isles_quest_exits") { }

    void OnQuestAbandoned(Player* player, Quest const* quest) override
    {
        if (!quest)
            return;

        switch (quest->GetQuestId())
        {
            case QUEST_MINER_TROUBLES:
                // the miner would walk the cave for nobody (his credit goes nowhere) with his cart; at a hand-in he is gone
                loi_npc_foreman_dampwick::DismissMinerOf(player);
                break;
            case QUEST_WEED_WHACKER:
                // the whirling form 68212 cannot be cancelled (CANT_CANCEL) and its item went with the quest: it stayed until
                // the player left the Vicious Vale (dossier L2 F13). At the hand-in Kilag's SAI has removed it already.
                player->RemoveAurasDueToSpell(SPELL_WEED_WHACKER_AURA);
                break;
            case QUEST_INFRARED_INFRADEAD:
                // the scout (through 68338's AuraScript) and the goggles go with the quest (dossier L2 F13); the hand-in does
                // the same in Kilag's OnQuestReward
                player->RemoveAurasDueToSpell(SPELL_INFRARED_ORC_SCOUT);
                player->RemoveAurasDueToSpell(SPELL_INFRARED_HEAT_FOCALS);
                break;
            case QUEST_WARCHIEFS_REVENGE:
                LeaveCycloneOnAbandon(player);
                break;
            default:
                break;
        }
    }

    void OnLogin(Player* player) override
    {
        if (player->GetMapId() != 648)
            return;

        switch (player->GetQuestStatus(QUEST_WARCHIEFS_REVENGE))
        {
            case QUEST_STATUS_INCOMPLETE:
                // Logged out on the cyclone: the ride ended with the logout (EscortTick), the character comes back in the air
                // over the ships and would fall into the sea with the quest still open. Put him on a new cyclone where he
                // is (ours, dossier L2 F2; the retail controller spells 68438/68439 do not say how it was done). The delay
                // lets the client finish loading before the boarding.
                player->m_Events.AddLambdaEventAtOffset([player]()
                {
                    if (!player->IsInWorld() || !player->IsAlive() || player->IsBeingTeleported() || player->GetVehicle()
                        || player->GetMapId() != 648 || player->GetQuestStatus(QUEST_WARCHIEFS_REVENGE) != QUEST_STATUS_INCOMPLETE
                        || player->GetExactDist2d(CycloneAcceptPos.GetPositionX(), CycloneAcceptPos.GetPositionY()) > 300.0f)
                        return;

                    SummonCycloneFor(player, player->GetPosition());
                }, 1000);
                break;
            default:
                break;
        }
    }

    // Logged out during the flight to the Overlook (quest complete, up to 175 yd up): he loads at the Overlook landing, as
    // the ride would have left him. Done before the character enters the map (as player_badlands_uncrashable), so the client
    // never shows the fall (review round 1: the first version teleported him a second after login). Only between the ships
    // and the Overlook and only 30 yd or more above the ground or the sea; a player standing anywhere stays.
    //
    // Walk round (LW2-M1, LW3-M3/M4/M9): the same for the other rides of the first island whose logout leaves the character in
    // the air or in the sea, each put where its ride would have set him down, or back at its start:
    //  - 14242 Precious Cargo, gyrochoppa flight (over the sea, up to z 93): on the Vengeance Wake's deck where it lands.
    //  - 14243 complete, the first seconds of the finishing flight (still low over the sea by the ships): the Overlook.
    //  - 14244 Up, Up & Away!, sling-rocket flight (up to z 207 over the strait, credit only at the landing): back at the
    //    Rocket Sling, 3 yd from it, to ride again.
    //  - 14245 It's a Town-In-A-Box, the plunger launch (~180 yd up; the parachute 70988 is not saved): the town, beside
    //    Foreman Dampwick 36471 (spawn 232714). The launch itself is spells (68938 -> 68935 -> 71091 -> 70988), no script.
    // All ours.
    void OnLoadFromDB(Player* player) override
    {
        if (player->GetMapId() != 648)
            return;

        Map* map = sMapMgr->FindBaseNonInstanceMap(648);
        if (!map)
            return;

        float const below = map->GetWaterOrGroundLevel(PHASEMASK_NORMAL, player->GetPositionX(), player->GetPositionY(),
            player->GetPositionZ());
        float const height = below > INVALID_HEIGHT ? player->GetPositionZ() - below : 1000.0f;

        Position const* land = nullptr;
        if (player->GetQuestStatus(QUEST_PRECIOUS_CARGO) == QUEST_STATUS_INCOMPLETE
            && IsBetween(player, GyrochoppaDeckPos, 40.0f, 450.0f) && height > 8.0f)
            land = &GyrochoppaDeckPos;
        else if (player->GetQuestStatus(QUEST_WARCHIEFS_REVENGE) == QUEST_STATUS_COMPLETE
            && ((IsBetween(player, CycloneOverlookPos, 20.0f, 1200.0f) && height > 30.0f)
                || IsBetween(player, CycloneAcceptPos, 40.0f, 250.0f)))
            land = &CycloneOverlookPos;
        else if (player->GetQuestStatus(QUEST_UP_UP_AND_AWAY) == QUEST_STATUS_INCOMPLETE
            && IsBetween(player, RocketSlingPos, 15.0f, 420.0f) && height > 25.0f)
            land = &RocketSlingPos;
        else if (player->GetQuestStatus(QUEST_TOWN_IN_A_BOX) == QUEST_STATUS_COMPLETE
            && IsBetween(player, TownInABoxPlungerPos, 0.0f, 300.0f) && height > 30.0f)
            land = &TownInABoxLandingPos;

        if (!land)
            return;

        player->Relocate(*land);
        player->SetFallInformation(0, land->GetPositionZ());
    }

private:
    static bool IsBetween(Player* player, Position const& pos, float minDist, float maxDist)
    {
        float const dist = player->GetExactDist2d(pos.GetPositionX(), pos.GetPositionY());
        return dist >= minDist && dist <= maxDist;
    }

    // Abandoning 14243 in the air: the cyclone used to loop on until its timer ran out and drop the player into the sea.
    // Put him on deck beside Thrall instead, where he can take the quest again (ours, dossier L2 F2; the retail spell
    // 68438 "On Quest Abandon" names the case but not the place). Not during the finishing flight (quest complete; that
    // flight is never under a hand-in, and a complete quest abandoned on the way still lands at the Overlook).
    static void LeaveCycloneOnAbandon(Player* player)
    {
        Unit* base = player->GetVehicleBase();
        Creature* cyclone = base ? base->ToCreature() : nullptr;
        if (!cyclone || cyclone->GetEntry() != NPC_CYCLONE_OF_THE_ELEMENTS)
            return;

        if (loi_npc_cyclone* ai = dynamic_cast<loi_npc_cyclone*>(cyclone->AI()))
            if (ai->IsFinishing())
                return;

        player->ExitVehicle();
        cyclone->DespawnOrUnsummon(500);
        player->m_Events.AddLambdaEventAtOffset([player]()
        {
            if (!player->IsInWorld() || player->IsBeingTeleported() || player->GetVehicle() || player->GetMapId() != 648)
                return;

            player->NearTeleportTo(CycloneAbandonPos.GetPositionX(), CycloneAbandonPos.GetPositionY(),
                CycloneAbandonPos.GetPositionZ(), CycloneAbandonPos.GetOrientation());
        }, 200);
    }
};

// 24868: the naga turn hostile again on hand-in, abandon, death or leaving the zone (comments 2010-12-22 [-1] 48873,
// 2011-01-03 Sketchie); a logout drops the forced reaction by itself (not saved). A login while 24868 is not done brings
// Ace back near the ruins (ours; the pattern of loi_player_infrared_orc_scout_login) - farther away, Megs does.
class loi_player_surrender_or_else : public PlayerScript
{
public:
    loi_player_surrender_or_else() : PlayerScript("loi_player_surrender_or_else") { }

    void OnLogin(Player* player) override
    {
        if (player->GetQuestStatus(QUEST_SURRENDER_OR_ELSE) != QUEST_STATUS_INCOMPLETE || player->GetZoneId() != ZONE_LOST_ISLES)
            return;

        bool nearRoute = player->GetExactDist2d(679.0f, 2027.0f) < 120.0f;  // Megs's hill
        for (Position const& pos : AceRoute)
            if (player->GetExactDist2d(pos.GetPositionX(), pos.GetPositionY()) < 120.0f)
                nearRoute = true;

        if (nearRoute && !FindLivingSummonOf(player, NPC_ACE_ESCORT, 200.0f) && !FindLivingSummonOf(player, NPC_FACELESS_OF_THE_DEEP, 200.0f))
            SummonSurrenderEscort(player);
    }

    void OnQuestAbandoned(Player* player, Quest const* quest) override
    {
        if (quest && quest->GetQuestId() == QUEST_SURRENDER_OR_ELSE)
            SetVashjelanNagaCalm(player, false);    // Ace sees the quest gone and leaves by himself
    }

    void OnQuestRewarded(Player* player, Quest const* quest) override
    {
        if (quest && quest->GetQuestId() == QUEST_SURRENDER_OR_ELSE)
            SetVashjelanNagaCalm(player, false);
    }

    void OnUpdateZone(Player* player, uint32 newZone, uint32 /*newArea*/) override
    {
        if (newZone != ZONE_LOST_ISLES)
            SetVashjelanNagaCalm(player, false);
    }

    void OnPlayerKilledByCreature(Creature* /*killer*/, Player* killed) override
    {
        SetVashjelanNagaCalm(killed, false);
    }
};

// ---------------------------------------------------------------------------------------------------------------
// 24671 Cluster Cluck   Wild Clucker 38111 = npc_li_wild_clucker (L3 B2)
// What the player sees (wiki Notes "watch the journey it takes all over the town before landing by the poultryizer";
// Hobart's accept line "I'll use this controller to fly them into the cage"): the fireworks (71170, spellclick or the
// item) give the capture credit as before; the clucker lights up (74177 Remote Control Fireworks Visual), rockets up,
// loops over the Town-in-a-Box and comes down at the poultryizer beside Greely (the 202104 spot of Hobart's egg scene),
// where it vanishes; it respawns on its old spot as before (spawntimesecs). Ours: the flight points and speed.
// It replaces SAI 38111 ids 0-1 (credit 38117 to the invoker, despawn at once).
// ---------------------------------------------------------------------------------------------------------------
Position const CluckerFlight[] =
{
    { 930.0f, 2330.0f, 32.0f },     // over the middle of the town
    { 880.0f, 2350.0f, 28.0f },
    { 905.65f, 2340.8f, 18.0f },    // above the poultryizer
    { 905.65f, 2340.8f, 6.5f },     // lands at it (Hobart's 202104 spot 905.653 2340.8 5.86)
};
uint32 const CluckerFlightSize = sizeof(CluckerFlight) / sizeof(CluckerFlight[0]);

struct loi_npc_wild_clucker : public ScriptedAI
{
    explicit loi_npc_wild_clucker(Creature* creature) : ScriptedAI(creature), _flying(false), _point(0), _failsafe(0) { }

    void Reset() override
    {
        _flying = false;
        _point = 0;
        _failsafe = 0;
        me->SetCanFly(false);
        me->SetDisableGravity(false);
        me->RemoveUnitFlag(UNIT_FLAG_NOT_SELECTABLE);
    }

    void SpellHit(Unit* caster, SpellInfo const* spell) override
    {
        if (spell->Id != SPELL_REMOTE_CONTROL_FIREWORKS || _flying || !me->IsAlive())
            return;

        // only a capture flies it off (the item still works after the 10 captures: nothing happens then)
        Player* player = caster ? caster->ToPlayer() : nullptr;
        if (!player || player->GetQuestStatus(QUEST_CLUSTER_CLUCK) != QUEST_STATUS_INCOMPLETE)
            return;

        player->KilledMonsterCredit(NPC_WILD_CLUCKER_CREDIT);

        _flying = true;
        _failsafe = 60000;      // the longest flight from the 145 spots is ~30 s at run speed
        me->SetUnitFlag(UNIT_FLAG_NOT_SELECTABLE);
        me->SetReactState(REACT_PASSIVE);
        me->CombatStop(true);
        me->CastSpell(me, SPELL_FIREWORKS_VISUAL, true);
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        me->GetMotionMaster()->Clear();
        // straight up first
        _point = 0;
        me->GetMotionMaster()->MovePoint(100, me->GetPositionX(), me->GetPositionY(), me->GetPositionZ() + 12.0f, false);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (!_flying || type != POINT_MOTION_TYPE)
            return;

        if (id == 100)
            _point = 0;
        else if (id == _point + 1)
            ++_point;
        else
            return;

        if (_point >= CluckerFlightSize)
        {
            me->DespawnOrUnsummon(500);
            return;
        }

        me->GetMotionMaster()->MovePoint(_point + 1, CluckerFlight[_point], false);
    }

    void AttackStart(Unit* who) override
    {
        if (!_flying)
            ScriptedAI::AttackStart(who);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_flying)
        {
            if (_failsafe <= diff)
                me->DespawnOrUnsummon();
            else
                _failsafe -= diff;
            return;
        }

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    bool _flying;
    uint32 _point;
    uint32 _failsafe;
};

// ---------------------------------------------------------------------------------------------------------------
// 24741 Trading Up   Wild Clucker Egg 38195 = npc_li_wild_clucker_egg (L3 B3)
// What the player sees (comments 2010-12-07 [+22], 2010-10-01, 2011-12-26; wiki): the clucker egg sits in the trap
// (71355 egg visual); the nearest Spiny Raptor within 30 yd drops what it is doing - a raptor fighting the player
// breaks off (evades) first - runs to the egg, is caught by the trap and dies, and a Raptor Egg (66726 -> 201974, 60 s,
// at the trap) is left to loot. With no raptor near, nothing happens and the egg bunny goes after its 30 s.
// It replaces SAI 38195 id 0 (66726 at once, without any raptor). Ours: the 30 yd reach, the 3 yd catch, the 20 s give-up
// (the raptor goes back to what it did).
// ---------------------------------------------------------------------------------------------------------------
struct loi_npc_wild_clucker_egg : public ScriptedAI
{
    explicit loi_npc_wild_clucker_egg(Creature* creature) : ScriptedAI(creature), _timer(500), _luring(0), _state(EGG_SEARCH) { }

    enum EggState
    {
        EGG_SEARCH,
        EGG_WAIT_EVADE,
        EGG_LURE,
        EGG_DONE
    };

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->CastSpell(me, SPELL_WILD_CLUCKER_EGG_VISUAL, true);
        _state = EGG_SEARCH;
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        if (_state == EGG_DONE)
            return;

        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }
        _timer = 500;

        if (_state == EGG_SEARCH)
        {
            Search();
            return;
        }

        Creature* raptor = ObjectAccessor::GetCreature(*me, _raptorGuid);
        if (!raptor || !raptor->IsAlive())
        {
            _state = EGG_DONE;
            return;
        }

        if (_state == EGG_WAIT_EVADE)
        {
            _luring += 500;
            if (!raptor->IsInEvadeMode() && !raptor->IsInCombat())
                Lure(raptor);
            else if (_luring >= 8000)   // still fighting / evading after 8 s: no egg this time
                _state = EGG_DONE;
            return;
        }

        // EGG_LURE
        _luring += 500;
        if (raptor->IsWithinDist3d(me, 3.0f))
        {
            _state = EGG_DONE;
            // the lure flag off first: this core keeps a dead creature's unit_flags through its respawn (delta review W1)
            raptor->RemoveUnitFlag(UNIT_FLAG_IMMUNE_TO_PC);
            raptor->SetReactState(REACT_AGGRESSIVE);
            me->Kill(raptor, false);
            me->CastSpell(me, SPELL_SUMMON_SPINY_RAPTOR_EGG, true);
        }
        else if (_luring >= 20000)
            Release(raptor);
        else if (raptor->IsInCombat())
        {
            // a pet or the player hit it on its way: it ignores them and goes on to the trap ("the raptor will stop
            // attacking you and go to the trap")
            raptor->CombatStop(true);
            raptor->GetThreatManager().ClearAllThreat();
            raptor->GetMotionMaster()->Clear();
            raptor->GetMotionMaster()->MovePoint(0, me->GetPositionX(), me->GetPositionY(), me->GetPositionZ());
        }
    }

    // the bunny's 30 s ran out while a raptor was on its way: give it back its behaviour
    void Unsummoned() override
    {
        if (_state == EGG_LURE)
            if (Creature* raptor = ObjectAccessor::GetCreature(*me, _raptorGuid))
                if (raptor->IsAlive())
                    Release(raptor);
    }

private:
    void Search()
    {
        std::list<Creature*> raptors;
        me->GetCreatureListWithEntryInGrid(raptors, NPC_SPINY_RAPTOR, 40.0f);  // 40: every one of the 24 traps has a raptor in reach
        Creature* best = nullptr;
        for (Creature* raptor : raptors)
        {
            // a passive raptor is already on its way to another egg
            if (!raptor->IsAlive() || raptor->HasReactState(REACT_PASSIVE) || raptor->IsInEvadeMode())
                continue;
            if (!best || me->GetDistance(raptor) < me->GetDistance(best))
                best = raptor;
        }

        if (!best)
        {
            _state = EGG_DONE;
            return;
        }

        _raptorGuid = best->GetGUID();
        _luring = 0;
        if (best->IsInCombat())
        {
            // it stops attacking the player first ("the raptor will stop attacking you and go to the trap")
            best->AI()->EnterEvadeMode();
            _state = EGG_WAIT_EVADE;
        }
        else
            Lure(best);
    }

    void Release(Creature* raptor)
    {
        _state = EGG_DONE;
        raptor->RemoveUnitFlag(UNIT_FLAG_IMMUNE_TO_PC);
        raptor->SetReactState(REACT_AGGRESSIVE);
        if (!raptor->IsInCombat())
            raptor->GetMotionMaster()->Initialize();
    }

    void Lure(Creature* raptor)
    {
        _state = EGG_LURE;
        _luring = 0;
        raptor->SetReactState(REACT_PASSIVE);
        raptor->SetUnitFlag(UNIT_FLAG_IMMUNE_TO_PC);    // players and pets cannot pick it on its way (removed on release)
        raptor->SetWalk(false);
        raptor->GetMotionMaster()->Clear();
        raptor->GetMotionMaster()->MovePoint(0, me->GetPositionX(), me->GetPositionY(), me->GetPositionZ());
    }

    uint32 _timer;
    uint32 _luring;
    EggState _state;
    ObjectGuid _raptorGuid;
};

// ---------------------------------------------------------------------------------------------------------------
// 24817 A Goblin in Shark's Clothing   Mechashark X-Steam 38318 = npc_li_mechashark (L3 B4)
// What the player sees (comments 2012-11-15 "I started to leave the strait and it said I had to go back or my shark robot
// would fall apart", 2012-09-01 "If the Mechashark dies, you are ejected back to land"; DBC 71749 / 71690 / 71685): out
// of the Dire Strait (area 4816) the shark gets the 15 s "Leaving Dire Strait Warning"; back inside it is lifted; still
// outside when it runs out, the player is thrown out and lands on the beach by the controllers (71685, jump to
// spell_target_position) and the shark goes. When the shark is destroyed the player lands on the same beach.
// Ours: the beach point (the middle controller 168991, 915.6 2414.6), the 1 s check, the exit by script (71690 would
// force-cast the jump on a seated passenger) and the 0.5 s delay between the exit and the jump.
// The rest of the shark is VehicleAI as before (no script): dismissed 5 s after the player leaves it.
// ---------------------------------------------------------------------------------------------------------------
static void JumpToDireStraitBeach(Player* player)
{
    player->m_Events.AddLambdaEventAtOffset([player]()
    {
        if (player->IsInWorld() && player->IsAlive() && !player->GetVehicle())
            player->CastSpell(player, SPELL_INVOLUNTARY_EXIT_EFFECT, true);
    }, 500);
}

struct loi_npc_mechashark : public VehicleAI
{
    explicit loi_npc_mechashark(Creature* creature) : VehicleAI(creature), _checkTimer(1000), _outsideMs(0), _warned(false), _ejecting(false) { }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);

        if (_ejecting)
            return;

        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = 1000;

        Unit* charmer = me->GetCharmer();
        Player* driver = charmer ? charmer->ToPlayer() : nullptr;
        if (!driver)
        {
            _warned = false;
            _outsideMs = 0;
            return;
        }

        if (me->GetAreaId() == AREA_DIRE_STRAIT)
        {
            if (_warned)
            {
                me->RemoveAurasDueToSpell(SPELL_LEAVING_DIRE_STRAIT_WARNING);
                driver->RemoveAurasDueToSpell(SPELL_LEAVING_DIRE_STRAIT_WARNING);
                _warned = false;
            }
            _outsideMs = 0;
            return;
        }

        if (!_warned)
        {
            Talk(SHARK_WHISPER_RETURN, driver);     // "Return to the Dire Strait or the Mechashark X-Steam will mysteriously fall apart."
            me->CastSpell(me, SPELL_LEAVING_DIRE_STRAIT_WARNING, true);
            _warned = true;
            _outsideMs = 0;
            return;
        }

        _outsideMs += 1000;
        if (_outsideMs < 15000)
            return;

        // "falls apart": the player out, onto the beach, the shark gone
        _ejecting = true;
        driver->RemoveAurasDueToSpell(SPELL_LEAVING_DIRE_STRAIT_WARNING);
        driver->ExitVehicle();
        JumpToDireStraitBeach(driver);
        me->DespawnOrUnsummon(1000);
    }

    // 74899 "On 50 Pct Health Boss Emote to Controller" (script effect, broadcast 40146): once per time below half health
    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (damage >= me->GetHealth())
            return;
        bool const below = me->GetHealth() - damage < me->CountPctFromMaxHealth(50);
        if (below && !_repairHinted)
        {
            _repairHinted = true;
            if (Unit* charmer = me->GetCharmer())
                if (Player* driver = charmer->ToPlayer())
                    Talk(SHARK_WHISPER_REPAIR, driver);     // "Use the Mechashark's REPAIR!"
        }
        else if (!below && me->GetHealthPct() > 75.0f)
            _repairHinted = false;
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (!apply && passenger)
            passenger->RemoveAurasDueToSpell(SPELL_LEAVING_DIRE_STRAIT_WARNING);
    }

    void JustDied(Unit* /*killer*/) override
    {
        if (TempSummon* summon = me->ToTempSummon())
            if (Unit* summoner = summon->GetSummoner())
                if (Player* player = summoner->ToPlayer())
                    JumpToDireStraitBeach(player);
    }

private:
    uint32 _checkTimer;
    uint32 _outsideMs;
    bool _warned;
    bool _ejecting;
    bool _repairHinted = false;
};

// ---------------------------------------------------------------------------------------------------------------
// 25110 / 25122 / 25184 Gallywix Labor Mine followers (L5 B1 Assistant Greely, B2 Ace / Izzy / Gobber)
// DBC design ("Kaja'Cola Gives You IDEAS!", "Free Their Minds"): a "Summon <npc>" spell (summon + controller aura), a
// "<npc> Controller" aura on the player (73616 / 73633 / 73635 / 73637, AreaGroup 2533 = the mine, Sky Falls and the
// lumber yard), a "Resummon <npc>" spell (summon at the player + the controller), "See Quest Invisibility" auras that show
// the mine copies until they are freed, "<npc> Freed" spells (the mine copy makes the player drop the detection and cast
// the summon) and "Despawn <npc>".
// What the player sees: after 25110 Greely follows him (her "I'VE GOT AN IDEA!" is LI-Q2's SAI on 73631) and the mine
// Greely is no longer there for him; each of Ace, Izzy and Gobber, once his mind is freed with the cola, leaves the mine
// spot (for that player only) and follows him; all of them come back after a death (on resurrection), a relog or a
// return to the mine, and go when 25184 is done, when 25122 is abandoned (Ace / Izzy / Gobber), or outside the mine area.
// Built: the controllers are spell_area auras (zone row for Greely as before, area rows 4924 / 4923 / 4951 so they come
// back on entering the mine; Ace / Izzy / Gobber need 25122 taken AND their objective done, checked here), not saved
// (DONT_SAVE: spell_area puts them back in world), refused to a dead player; a 2 s check summons the missing follower
// with the Resummon spell (DEST_CASTER_RANDOM 5 yd); removing the controller unsummons it. Greely's first summon 73603
// (25110's reward 73604) has its summon effect dropped (TARGET_DEST_NEARBY_ENTRY with no condition picks the nearest
// visible object of any kind - the mine Greely is invisible to the player by then); the controller it applies summons
// instead. Ace / Izzy / Gobber: the mine copy's SAI (2026_12_12_91) makes the player cast the controller - the DBC "Freed"
// spells make the player cast the Summon spell untriggered AT the copy, which he no longer sees. So the followers are
// always the Resummon entries 39199 / 39203 / 39204 / 39205. Followers are passive and immune to NPCs (they walk among
// brutes and Greely is the quest ender of 25122 / 25123; the static Greely 570485 is deleted).
// Ours: the 2 s check, immune to NPCs, the objective check, the area rows, no follower while the player rides a vehicle
// (the mine cart seats them itself - LI-C3's zone_lost_isles_volcano.cpp).
// ---------------------------------------------------------------------------------------------------------------
struct MineFollowerInfo
{
    uint32 Controller;
    uint32 FirstSummon;
    uint32 Resummon;
    uint32 Entry;           // what the first Summon spell would bring
    uint32 ResummonEntry;
    uint32 Objective;       // 25122 objective of his freed mind (0: Greely)
};

MineFollowerInfo const MineFollowers[] =
{
    { 73616, 73603, 73648, 39199, 39199, 0      },  // Assistant Greely
    { 73633, 73601, 73608, 39198, 39203, 264649 },  // Ace
    { 73635, 73609, 73610, 39200, 39204, 264650 },  // Izzy
    { 73637, 73611, 73612, 39201, 39205, 264651 },  // Gobber
};

static MineFollowerInfo const* GetMineFollowerBySpell(uint32 spellId)
{
    for (MineFollowerInfo const& info : MineFollowers)
        if (info.Controller == spellId || info.FirstSummon == spellId)
            return &info;
    return nullptr;
}

static Creature* FindLivingMineFollower(Unit* owner, MineFollowerInfo const* info)
{
    for (uint32 entry : { info->Entry, info->ResummonEntry })
    {
        std::list<Creature*> minions;
        owner->GetAllMinionsByEntry(minions, entry);
        for (Creature* minion : minions)
            if (minion->IsAlive() && !minion->IsDestroyedObject())
                return minion;
    }
    return nullptr;
}

static void DismissMineFollower(Unit* owner, MineFollowerInfo const* info)
{
    owner->RemoveAllMinionsByEntry(info->Entry);
    if (info->ResummonEntry != info->Entry)
        owner->RemoveAllMinionsByEntry(info->ResummonEntry);
}

static void SummonMissingMineFollower(Player* player, MineFollowerInfo const* info)
{
    if (!player->IsInWorld() || !player->IsAlive() || player->IsInFlight() || player->GetVehicle() || !player->HasAura(info->Controller))
        return;

    if (FindLivingMineFollower(player, info))
        return;

    DismissMineFollower(player, info);  // dead ones
    player->CastSpell(player, info->Resummon, true);

    if (Creature* follower = FindLivingMineFollower(player, info))
    {
        follower->SetReactState(REACT_PASSIVE);
        follower->SetUnitFlag(UNIT_FLAG_IMMUNE_TO_NPC);
    }
}

// 73616 / 73633 / 73635 / 73637: refused to a dead player (spell_area would put it on a ghost, whose summon fails, and
// then never again after the resurrection) and, for Ace / Izzy / Gobber, until his mind is freed (25122 objective) or
// 25122 is handed in.
class loi_spell_mine_follower_controller : public SpellScript
{
    PrepareSpellScript(loi_spell_mine_follower_controller);

    SpellCastResult CheckCast()
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player || !player->IsAlive())
            return SPELL_FAILED_DONT_REPORT;

        MineFollowerInfo const* info = GetMineFollowerBySpell(GetSpellInfo()->Id);
        if (!info)
            return SPELL_FAILED_DONT_REPORT;

        if (info->Objective && player->GetQuestStatus(QUEST_MORALE_BOOST) != QUEST_STATUS_REWARDED &&
            !player->GetQuestObjectiveCounter(info->Objective))
            return SPELL_FAILED_DONT_REPORT;

        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(loi_spell_mine_follower_controller::CheckCast);
    }
};

class loi_aura_mine_follower_controller : public AuraScript
{
    PrepareAuraScript(loi_aura_mine_follower_controller);

    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 2000;
    }

    void AfterApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        MineFollowerInfo const* info = GetMineFollowerBySpell(GetId());
        if (!player || !info)
            return;

        // after the spell that applied it has finished (the reward / Freed chain)
        player->m_Events.AddLambdaEventAtOffset([player, info]()
        {
            SummonMissingMineFollower(player, info);
        }, 100);
    }

    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
            if (MineFollowerInfo const* info = GetMineFollowerBySpell(GetId()))
                SummonMissingMineFollower(player, info);
    }

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (MineFollowerInfo const* info = GetMineFollowerBySpell(GetId()))
            DismissMineFollower(GetTarget(), info);
    }

    void Register() override
    {
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(loi_aura_mine_follower_controller::CalcPeriodic, EFFECT_0, SPELL_AURA_ANY);
        AfterEffectApply += AuraEffectApplyFn(loi_aura_mine_follower_controller::AfterApply, EFFECT_0, SPELL_AURA_ANY, AURA_EFFECT_HANDLE_REAL);
        OnEffectPeriodic += AuraEffectPeriodicFn(loi_aura_mine_follower_controller::HandlePeriodic, EFFECT_0, SPELL_AURA_ANY);
        AfterEffectRemove += AuraEffectRemoveFn(loi_aura_mine_follower_controller::AfterRemove, EFFECT_0, SPELL_AURA_ANY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 73603 Summon Assistant Greely (first summon): effect 0 dropped, effect 1 (the controller) summons (see above)
class loi_spell_mine_follower_first_summon : public SpellScript
{
    PrepareSpellScript(loi_spell_mine_follower_first_summon);

    void HandleSummon(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);

        // after the controller's summon (0.1 s): the follower appears where the kneeling mine Greely was (she is hidden for
        // him from now on), so it reads as her getting up; and the "On First Summons" tick 73607 (-> 73631, her "I'VE GOT AN
        // IDEA!") is cast here if 73604's untriggered cast of it was refused
        Player* player = GetCaster()->ToPlayer();
        if (!player)
            return;
        player->m_Events.AddLambdaEventAtOffset([player]()
        {
            if (!player->IsInWorld() || !player->IsAlive())
                return;
            Unit* minion = player->GetFirstMinionByEntry(NPC_ASSISTANT_GREELY_FOLLOWER);
            if (Creature* follower = minion ? minion->ToCreature() : nullptr)
                if (Creature* mine = player->FindNearestCreature(NPC_ASSISTANT_GREELY_MINE, 40.0f, true))
                    follower->NearTeleportTo(mine->GetPositionX(), mine->GetPositionY(), mine->GetPositionZ(), mine->GetOrientation());
            if (!player->HasAura(SPELL_ON_FIRST_SUMMONS_OF_GREELY))
                player->CastSpell(player, SPELL_ON_FIRST_SUMMONS_OF_GREELY, true);
        }, 300);
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(loi_spell_mine_follower_first_summon::HandleSummon, EFFECT_0, SPELL_EFFECT_SUMMON);
    }
};

// 39198 / 39200 / 39201 / 39203 / 39204 / 39205: Ace, Izzy and Gobber following the player (guardians of SummonProperties
// 2989: CreatureAI::JustAppeared starts the follow). Passive and immune to NPCs (ours: no source says they fight).
struct loi_npc_mine_follower : public ScriptedAI
{
    explicit loi_npc_mine_follower(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetUnitFlag(UNIT_FLAG_IMMUNE_TO_NPC);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void UpdateAI(uint32 /*diff*/) override { }
};

// ---------------------------------------------------------------------------------------------------------------
// 25024 Repel the Paratroopers   the battle at the two ramps (L5 B4)
// What the player sees (quest text: "planes dropping ... Paratroopers onto the coast below ... the battlesworn and scouts
// hold the two ramps against their overwhelming numbers"; comment 2014 [+4] the fight is right beside the Lookout): Orc
// Battlesworn hold the foot of each ramp below the Warchief's Lookout with Orc Scouts above them (TDB 12.1.0 phase-183
// spawns, 2026_12_13_60); Alliance Paratroopers float down on parachutes (73429) onto the beach in front of each ramp and
// fight the orcs, who also take on the paratroopers already standing there. Neither side wins (creature_sparring_template:
// a paratrooper never below 55 % from NPCs, so a player who finishes it gets the credit; the orcs never below 85 %).
// This controller is the per-spawn ScriptName of one Orc Scout per ramp (an ordinary scout otherwise).
// Ours: the drop points (on the beach, 20-30 yd in front of each ramp, ground z from the 5.4.8 maps), drops every 30-40 s
// while a player is within 100 yd, at most 2 of this controller's paratroopers alive, 30 yd fall at 3 yd/s, 5 min lifetime
// that also runs in a fight (the sparring caps keep the fight going, so the beach cycles); the
// retail drop spell 73327 (SUMMON 39042 at the caster: the plane) has no caster here.
// ---------------------------------------------------------------------------------------------------------------
enum RampBattleIds
{
    NPC_ALLIANCE_PARATROOPER            = 39042,
    NPC_ORC_BATTLESWORN                 = 39044,
    SPELL_PARACHUTE                     = 73429,
    RAMP_DROPS_ALIVE_MAX                = 2,
};

Position const RampDropPoints[2][2] =
{
    { { 1705.0f, 2885.0f, 8.7f }, { 1725.0f, 2888.0f, 8.0f } },      // north ramp (Kilag's)
    { { 1862.0f, 2780.0f, 10.4f }, { 1850.0f, 2785.0f, 9.8f } },     // east ramp
};

struct loi_npc_ramp_drop_controller : public ScriptedAI
{
    explicit loi_npc_ramp_drop_controller(Creature* creature) : ScriptedAI(creature), _dropTimer(urand(5000, 15000)), _tick(500) { }

    struct Drop
    {
        ObjectGuid Guid;
        Position Ground;
        bool Landed;
    };

    void UpdateAI(uint32 diff) override
    {
        if (_tick <= diff)
        {
            _tick = 500;
            UpdateDrops();
        }
        else
            _tick -= diff;

        if (_dropTimer <= diff)
        {
            _dropTimer = urand(30000, 40000);
            TryDrop();
        }
        else
            _dropTimer -= diff;

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    void TryDrop()
    {
        if (_drops.size() >= RAMP_DROPS_ALIVE_MAX || !me->IsAlive())
            return;

        std::list<Player*> players;
        me->GetPlayerListInGrid(players, 100.0f);
        if (players.empty())
            return;

        Position const* points = RampDropPoints[me->GetPositionX() < 1800.0f ? 0 : 1];
        Position ground = points[urand(0, 1)];
        ground.m_positionX += frand(-4.0f, 4.0f);
        ground.m_positionY += frand(-4.0f, 4.0f);

        TempSummon* para = me->SummonCreature(NPC_ALLIANCE_PARATROOPER, ground.GetPositionX(), ground.GetPositionY(),
            ground.GetPositionZ() + 30.0f, frand(0.0f, float(M_PI) * 2.0f), TEMPSUMMON_TIMED_DESPAWN, Milliseconds(300000));
        if (!para)
            return;

        para->SetReactState(REACT_PASSIVE);
        para->CastSpell(para, SPELL_PARACHUTE, true);
        para->SetCanFly(true);
        para->SetDisableGravity(true);
        // a flying spline at an explicit 3 yd/s (SetSpeed(MOVE_FLIGHT) is not used without the flying movement flag): ~10 s
        para->GetMotionMaster()->MoveIdle();
        Movement::MoveSplineInit init(para);
        init.MoveTo(ground.GetPositionX(), ground.GetPositionY(), ground.GetPositionZ(), false);
        init.SetFly();
        init.SetVelocity(3.0f);
        init.Launch();
        _drops.push_back({ para->GetGUID(), ground, false });
    }

    void UpdateDrops()
    {
        for (auto itr = _drops.begin(); itr != _drops.end();)
        {
            Creature* para = ObjectAccessor::GetCreature(*me, itr->Guid);
            if (!para || !para->IsAlive())
            {
                itr = _drops.erase(itr);
                continue;
            }

            if (!itr->Landed && (para->GetExactDist(&itr->Ground) < 2.0f || para->IsInCombat()))
            {
                itr->Landed = true;
                para->RemoveAurasDueToSpell(SPELL_PARACHUTE);
                para->SetCanFly(false);
                para->SetDisableGravity(false);
                para->SetHomePosition(itr->Ground);
                para->SetReactState(REACT_AGGRESSIVE);
                if (!para->IsInCombat())
                    if (Creature* orc = para->FindNearestCreature(NPC_ORC_BATTLESWORN, 40.0f, true))
                        para->AI()->AttackStart(orc);
            }
            ++itr;
        }
    }

    uint32 _dropTimer;
    uint32 _tick;
    std::vector<Drop> _drops;
};

} // namespace

void AddSC_lost_isles()
{
    new creature_script<loi_npc_zapnozzle>("npc_Zapnozzle");
    new aura_script<loi_aura_trade_prince_controller>("spell_loi_trade_prince_controller");
    new spell_script<loi_spell_nitro_potassium_bananas>("spell_loi_nitro_potassium_bananas");
    new creature_script<loi_npc_foreman_dampwick>("npc_Mechumide");
    new creature_script<loi_npc_frightened_miner>("npc_mineur_gob");
    new creature_script<loi_npc_miner_ore_cart>("npc_loi_miner_ore_cart");
    new spell_script<loi_spell_weed_whacker>("spell_weed_whacker");
    new creature_script<loi_npc_strangle_vine>("npc_loi_strangle_vine");
    new creature_script<loi_npc_kilag_overlook>("npc_killag_sangrecroc");
    new aura_script<loi_aura_infrared_orc_scout>("aura_infrared_orc_scout");
    new loi_player_infrared_orc_scout_login();
    new creature_script<loi_npc_bastia>("npc_pant_gob");
    new creature_script<loi_npc_gyrochoppa_giver>("npc_gyrocoptere_quest_giver");
    new creature_script<loi_npc_gyrochoppa>("npc_girocoptere");
    new creature_script<loi_npc_thrall_warchief>("npc_li_thrall_warchief");
    new creature_script<loi_npc_cyclone>("npc_tornade_gob");
    new spell_script<loi_spell_rope_ladder_cover>("spell_loi_rope_ladder_cover");
    new GenericGameObjectScript<loi_go_rocket_sling>("gob_fronde_gobelin");
    new creature_script<loi_npc_sling_rocket>("npc_li_sling_rocket");
    new creature_script<loi_npc_gallywix_rocket>("npc_fusee_gob");
    new creature_script<loi_npc_young_naga>("npc_young_naga_gob");
    new creature_script<loi_npc_megs>("npc_megs_isle_gob");
    new creature_script<loi_npc_crack>("npc_crack_isle_gob");
    new loi_player_lost_isles_quest_exits();

    // LI-C2 (goblin start pass 2026-12)
    new loi_player_surrender_or_else();
    new creature_script<loi_npc_pool_pony_hatchling>("npc_li_pool_pony_hatchling");
    new creature_script<loi_npc_wild_clucker>("npc_li_wild_clucker");
    new creature_script<loi_npc_wild_clucker_egg>("npc_li_wild_clucker_egg");
    new creature_script<loi_npc_mechashark>("npc_li_mechashark");
    new spell_script<loi_spell_mine_follower_controller>("spell_li_mine_follower_controller");
    new aura_script<loi_aura_mine_follower_controller>("aura_li_mine_follower_controller");
    new spell_script<loi_spell_mine_follower_first_summon>("spell_li_mine_follower_first_summon");
    new creature_script<loi_npc_mine_follower>("npc_li_mine_follower");
    new creature_script<loi_npc_ramp_drop_controller>("npc_li_ramp_drop_controller");
}

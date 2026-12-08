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

// Azshara, Bilgewater Harbor: the Twilight Highlands mobilization (Beating the Market, Smoot's Samophlange).
// Ready the Ground Troops (AWOL Grunt, Chewing Out) is in zone_azshara.cpp.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "Player.h"
#include "SpellInfo.h"
#include "ObjectAccessor.h"
#include "TaskScheduler.h"
#include "ThreatManager.h"
#include "MotionMaster.h"
#include "SmartAI.h"
#include "GameObject.h"
#include "Group.h"
#include <map>
#include <set>

enum BeatingTheMarket
{
    QUEST_BEATING_THE_MARKET        = 26337,
    NPC_FOREMAN_INTIMIDATED_CREDIT  = 42798,
    GOSSIP_MENU_FOREMAN             = 11659,    // option 0: "Nobody shorts Garrosh Hellscream. ..."

    SPELL_FOREMAN_STRIKE            = 11976,
    SPELL_FOREMAN_CLEAVE            = 15284,

    SAY_FOREMAN_REFUSE              = 0,        // "Nobody tells me how to run my business here."
    SAY_FOREMAN_EXCUSE_1            = 1,        // 1-4: excuses while he is losing
    SAY_FOREMAN_STOP                = 5,        // "Okay okay, stop! Stop! You make a compelling argument."
    SAY_FOREMAN_PROMISE             = 6,        // "I'll double the worker shifts ..."

    EVENT_FOREMAN_STRIKE            = 1,
    EVENT_FOREMAN_CLEAVE            = 2,

    FACTION_FOREMAN_FIGHT           = 14,
};

// health percentages of the four excuses and of the yield (ours: the sources say "once his HP is low enough")
static const int32 foremanExcusePct[4] = { 85, 65, 45, 30 };
static const int32 foremanYieldPct = 15;

// Bilgewater Foreman 42777 - Beating the Market (26337)
// Idle he is an ordinary Bilgewater Cartel NPC with a gossip. The threat (gossip option, shown with the quest in the
// log) makes him fight the player who made it; he makes excuses as he loses, gives in at 15 % instead of dying,
// promises to finish the ships, credits that player and his group, and is his old self again.
// Who is in the fight: he hits the challenger and nobody else (melee and Strike, both single target; no Cleave, which
// chains to players beside the victim). The challenger, his group and their pets can hurt him; anybody else's hit
// does nothing and never turns him (offline threat reference). A taunt turns him only when it comes from the
// challenger's side (a tank in his group, a pet's Growl), for as long as its aura lasts; an outsider's taunt does
// nothing (AttackStart).
struct npc_azshara_bilgewater_foreman : public ScriptedAI
{
    npc_azshara_bilgewater_foreman(Creature* creature) : ScriptedAI(creature), state(STATE_IDLE), excusesSaid(0) { }

    enum States
    {
        STATE_IDLE,     // gossip; fights like any NPC if somebody attacks him
        STATE_FIGHT,    // threatened: fights the challenger only
        STATE_YIELDED,  // gave in: friendly, passive, untouchable until the scene is over
    };

    void Reset() override
    {
        // spawn, respawn, evade (the challenger fled, died or logged out) and the end of the yield scene
        scheduler.CancelAll();
        events.Reset();
        challengerGUID = ObjectGuid::Empty;
        excusesSaid = 0;
        state = STATE_IDLE;
        me->SetFaction(me->GetCreatureTemplate()->faction);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetReactState(REACT_AGGRESSIVE);

        // No talking while he walks back: a creature that is attacked on its way home keeps UNIT_STATE_EVADE and
        // cannot be hurt. JustReachedHome (or the check in UpdateAI) opens the gossip again.
        if (!me->HasUnitState(UNIT_STATE_EVADE))
            me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
    }

    void JustReachedHome() override
    {
        if (state == STATE_IDLE)
        {
            me->SetFullHealth();
            me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        }
    }

    bool OnGossipSelect(Player* player, uint32 menuId, uint32 gossipListId) override
    {
        if (menuId != GOSSIP_MENU_FOREMAN || gossipListId != 0)
            return false;

        CloseGossipMenuFor(player);

        if (state != STATE_IDLE || me->IsInCombat() || me->HasUnitState(UNIT_STATE_EVADE))
            return true;

        if (player->GetQuestStatus(QUEST_BEATING_THE_MARKET) != QUEST_STATUS_INCOMPLETE)
            return true;

        state = STATE_FIGHT;
        challengerGUID = player->GetGUID();
        excusesSaid = 0;
        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        Talk(SAY_FOREMAN_REFUSE, player);
        me->SetFaction(FACTION_FOREMAN_FIGHT);
        // guards and other creatures stay out of it; he can still attack players (Unit::IsValidAttackTarget)
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
        // faction 14 is hostile to everybody: no pulling of passers-by (Bilgewater Harbor is a level 10-20 hub)
        me->SetReactState(REACT_DEFENSIVE);
        AttackStart(player);

        // refused (a game master, an unreachable player): no fight, back to idle
        if (me->GetVictim() != player || !me->IsInCombat())
            ScriptedAI::EnterEvadeMode(EVADE_REASON_NO_HOSTILES);

        return true;
    }

    void JustEngagedWith(Unit* /*who*/) override
    {
        events.Reset();
        events.ScheduleEvent(EVENT_FOREMAN_STRIKE, urand(5000, 7000));
        events.ScheduleEvent(EVENT_FOREMAN_CLEAVE, urand(8000, 12000));
    }

    // Spell::EffectTaunt and the threat list both come through here, and Unit::Attack asks nobody. An outsider's
    // taunt is refused and he keeps his victim (Creature::SelectVictim returns GetVictim() under a taunt aura).
    void AttackStart(Unit* who) override
    {
        if (state == STATE_YIELDED || !who)
            return;

        if (state == STATE_FIGHT && !IsOnChallengersSide(who))
            return;

        ScriptedAI::AttackStart(who);
    }

    bool CanAIAttack(Unit const* target) const override
    {
        if (state == STATE_IDLE)
            return true;

        return state == STATE_FIGHT && target->GetGUID() == challengerGUID;
    }

    void DamageTaken(Unit* attacker, uint32& damage) override
    {
        if (state == STATE_IDLE)
            return;

        // only the player who threatened him, that player's group and their pets can hurt him
        if (state == STATE_YIELDED || !attacker || !IsOnChallengersSide(attacker))
        {
            damage = 0;
            return;
        }

        if (damage < me->GetHealth() && !me->HealthBelowPctDamaged(foremanYieldPct, damage))
        {
            // one excuse per hit at most: a big hit skips to the latest one
            while (excusesSaid < 4 && me->HealthBelowPctDamaged(foremanExcusePct[excusesSaid], damage))
            {
                if (excusesSaid == 3 || !me->HealthBelowPctDamaged(foremanExcusePct[excusesSaid + 1], damage))
                    Talk(SAY_FOREMAN_EXCUSE_1 + excusesSaid);
                ++excusesSaid;
            }

            return;
        }

        // gives in, never dies
        if (damage >= me->GetHealth())
            damage = me->GetHealth() - 1;

        state = STATE_YIELDED;
        events.Reset();
        scheduler.CancelAll();
        me->SetFaction(me->GetCreatureTemplate()->faction);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetReactState(REACT_PASSIVE);
        me->AttackStop();

        // Unit::DealDamage goes on after this hook and would put him straight back into combat: end it on the next update
        scheduler.Schedule(Milliseconds(1), [this](TaskContext /*context*/)
        {
            Unit::AuraApplicationMap& auras = me->GetAppliedAuras();
            for (Unit::AuraApplicationMap::iterator itr = auras.begin(); itr != auras.end();)
            {
                if (itr->second->GetBase()->GetCasterGUID() != me->GetGUID())
                    me->RemoveAura(itr);    // the player's bleeds and curses would restart the fight
                else
                    ++itr;
            }

            me->GetThreatManager().ClearAllThreat();
            me->CombatStop(true);
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
            // drops the chase; a patrol that restarts is parked by StopMoving (WaypointMovementGenerator)
            me->GetMotionMaster()->Clear();
            me->StopMoving();

            Player* challenger = ObjectAccessor::GetPlayer(*me, challengerGUID);
            if (challenger)
                me->SetFacingToObject(challenger);

            Talk(SAY_FOREMAN_STOP, challenger);
        });

        scheduler.Schedule(Seconds(3), [this](TaskContext /*context*/)
        {
            Player* challenger = ObjectAccessor::GetPlayer(*me, challengerGUID);
            Talk(SAY_FOREMAN_PROMISE, challenger);
            if (challenger)
                challenger->RewardPlayerAndGroupAtEvent(NPC_FOREMAN_INTIMIDATED_CREDIT, me, true);
        });

        scheduler.Schedule(Seconds(7), [this](TaskContext /*context*/)
        {
            // back to his post and to STATE_IDLE: an evade clears combat and auras, walks him home and calls Reset()
            state = STATE_IDLE;
            ScriptedAI::EnterEvadeMode(EVADE_REASON_OTHER);
        });
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        // the yield scene ends by itself
        if (state == STATE_YIELDED)
            return;

        ScriptedAI::EnterEvadeMode(why);
    }

    void UpdateAI(uint32 diff) override
    {
        scheduler.Update(diff);

        if (state == STATE_YIELDED)
            return;

        if (state == STATE_FIGHT && !me->IsInCombat())
        {
            // a fight without combat would never end (UpdateVictim does nothing out of combat)
            ScriptedAI::EnterEvadeMode(EVADE_REASON_NO_HOSTILES);
            return;
        }

        if (state == STATE_IDLE && !me->IsInCombat() && !me->HasUnitState(UNIT_STATE_EVADE) && !me->HasFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP))
            me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);

        if (!UpdateVictim())
            return;

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_FOREMAN_STRIKE:
                    DoCastVictim(SPELL_FOREMAN_STRIKE);
                    events.ScheduleEvent(EVENT_FOREMAN_STRIKE, urand(17000, 22000));
                    break;
                case EVENT_FOREMAN_CLEAVE:
                    // 15284 chains to two more enemies within 5 yd of the victim, and faction 14 makes every player
                    // an enemy: only in an ordinary fight (somebody attacked him), never in the quest's
                    if (state == STATE_IDLE)
                        DoCastVictim(SPELL_FOREMAN_CLEAVE);
                    events.ScheduleEvent(EVENT_FOREMAN_CLEAVE, urand(15000, 19000));
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

    private:
        TaskScheduler scheduler;
        EventMap events;
        ObjectGuid challengerGUID;
        States state;
        uint8 excusesSaid;

        // the player who threatened him, that player's group, and their pets
        bool IsOnChallengersSide(Unit const* unit) const
        {
            Player const* player = unit->GetCharmerOrOwnerPlayerOrPlayerItself();
            if (!player)
                return false;

            if (player->GetGUID() == challengerGUID)
                return true;

            Player const* challenger = ObjectAccessor::GetPlayer(*me, challengerGUID);
            return challenger && player->IsInSameRaidWith(challenger);
        }
};

enum SmootsSamophlange
{
    QUEST_SMOOTS_SAMOPHLANGE        = 26361,
    ITEM_INDUCTION_SAMOPHLANGE      = 58224,
    GO_INDUCTION_SAMOPHLANGE        = 204091,

    SPELL_SLAM_SMOOT                = 79936,    // spellclick, cast by the player: stun 10 s
    SPELL_SUMMON_SAMOPHLANGE        = 79948,    // gameobject 204091 2 yd behind the caster for 20 s
    SPELL_CARRYING_A_SAMOPHLANGE    = 79919,

    SAY_SMOOT_SAMOPHLANGE           = 0,        // "All hail Samophlange!" and six more
    EMOTE_SMOOT_TACKLED             = 1,        // "$n stiff-arms Smoot and throws him to the ground."
    SAY_SMOOT_FAILED                = 2,        // "Oh samophlange... I have failed you!"

    GROUP_SMOOT_CARRY               = 1,
    GROUP_SMOOT_CHEST               = 2,
};

// Smoot 42644 - Smoot's Samophlange (26361)
// He runs his route carrying the samophlange. Slam Smoot (the click of a player on foot) stuns him; five seconds
// later the Induction Samophlange lies by him for 20 s, to be looted.
// The dropped object is a chest summoned by a spell: the core deletes it as soon as one player has closed its loot
// window, with or without the part. So every player who tackled Smoot for this samophlange is remembered, and when
// it is gone (looted or expired) those who still lack the part, and their group members nearby, are handed it. One
// samophlange lies at a time; a tackle while one is pending or lying joins it. A player whose bags were full reads
// the bag error once and stays owed: he is tried again every 3 s for 5 minutes and gets it once he has room.
struct npc_azshara_smoot : public ScriptedAI
{
    npc_azshara_smoot(Creature* creature) : ScriptedAI(creature), dropPending(false), chestChecks(0), owedTimer(0) { }

    void Reset() override
    {
        scheduler.CancelAll();
        dropPending = false;
        SettleTacklers();

        scheduler.Schedule(Seconds(15), Seconds(30), [this](TaskContext context)
        {
            if (!me->IsInCombat() && !me->HasUnitState(UNIT_STATE_STUNNED) && me->HasAura(SPELL_CARRYING_A_SAMOPHLANGE))
                Talk(SAY_SMOOT_SAMOPHLANGE);

            context.Repeat(Seconds(30), Seconds(60));
        });
    }

    void SpellHit(Unit* caster, SpellInfo const* spell) override
    {
        Player* player = caster->ToPlayer();
        if (spell->Id != SPELL_SLAM_SMOOT || !player)
            return;

        Talk(EMOTE_SMOOT_TACKLED, player);
        tacklers.insert(player->GetGUID());

        if (dropPending || !chestGUID.IsEmpty())
            return;

        dropPending = true;
        scheduler.Schedule(Seconds(5), [this](TaskContext /*context*/)
        {
            dropPending = false;
            Talk(SAY_SMOOT_FAILED);
            dropPos = me->GetPosition();
            // triggered: he is still stunned
            me->CastSpell(me, SPELL_SUMMON_SAMOPHLANGE, true);
            if (GameObject* chest = me->FindNearestGameObject(GO_INDUCTION_SAMOPHLANGE, 10.0f))
                chestGUID = chest->GetGUID();

            me->RemoveAurasDueToSpell(SPELL_CARRYING_A_SAMOPHLANGE);

            // he carries one again when the dropped one is gone
            scheduler.CancelGroup(GROUP_SMOOT_CARRY);
            scheduler.Schedule(Seconds(20), GROUP_SMOOT_CARRY, [this](TaskContext /*context*/)
            {
                me->CastSpell(me, SPELL_CARRYING_A_SAMOPHLANGE, true);
            });

            // watch the samophlange: looted (deleted) or expired after its 20 s
            chestChecks = 0;
            scheduler.CancelGroup(GROUP_SMOOT_CHEST);
            scheduler.Schedule(Seconds(1), GROUP_SMOOT_CHEST, [this](TaskContext context)
            {
                GameObject* chest = chestGUID.IsEmpty() ? nullptr : ObjectAccessor::GetGameObject(*me, chestGUID);
                if (chest && chest->isSpawned() && ++chestChecks <= 21)
                {
                    context.Repeat(Seconds(1));
                    return;
                }

                SettleTacklers();
            });
        });
    }

    void UpdateAI(uint32 diff) override
    {
        scheduler.Update(diff);

        // not a scheduler task: Reset() (evade, respawn) must not drop what is owed
        if (!owed.empty())
        {
            owedTimer += diff;
            if (owedTimer >= 3000)
            {
                owedTimer = 0;
                PayOwed();
            }
        }

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

    private:
        TaskScheduler scheduler;
        std::set<ObjectGuid> tacklers;
        std::map<ObjectGuid, uint32> owed;      // player -> tries left
        uint32 owedTimer;
        ObjectGuid chestGUID;
        Position dropPos;
        bool dropPending;
        uint32 chestChecks;

        void GiveSamophlange(Player* player)
        {
            if (!player || !player->IsInWorld() || !player->IsAlive() || player->GetMap() != me->GetMap())
                return;

            if (player->GetExactDist(&dropPos) > 40.0f)
                return;

            if (player->GetQuestStatus(QUEST_SMOOTS_SAMOPHLANGE) != QUEST_STATUS_INCOMPLETE || player->HasItemCount(ITEM_INDUCTION_SAMOPHLANGE, 1, true))
                return;

            // no room: AddItem tells him "You don't have any space in your bags."; he stays owed
            if (!player->AddItem(ITEM_INDUCTION_SAMOPHLANGE, 1))
                owed[player->GetGUID()] = 100;
        }

        void PayOwed()
        {
            for (auto itr = owed.begin(); itr != owed.end();)
            {
                Player* player = ObjectAccessor::GetPlayer(*me, itr->first);
                if (!player || !itr->second || player->GetQuestStatus(QUEST_SMOOTS_SAMOPHLANGE) != QUEST_STATUS_INCOMPLETE
                    || player->HasItemCount(ITEM_INDUCTION_SAMOPHLANGE, 1, true))
                {
                    itr = owed.erase(itr);
                    continue;
                }

                --itr->second;

                // asked first, so that the bag error is not repeated every 3 s
                ItemPosCountVec dest;
                if (player->IsAlive() && player->CanStoreNewItem(NULL_BAG, NULL_SLOT, dest, ITEM_INDUCTION_SAMOPHLANGE, 1) == EQUIP_ERR_OK
                    && player->AddItem(ITEM_INDUCTION_SAMOPHLANGE, 1))
                {
                    itr = owed.erase(itr);
                    continue;
                }

                ++itr;
            }
        }

        // the samophlange is gone: nobody who threw Smoot down for it leaves without the part
        void SettleTacklers()
        {
            chestGUID = ObjectGuid::Empty;

            for (ObjectGuid const& guid : tacklers)
            {
                Player* player = ObjectAccessor::GetPlayer(*me, guid);
                if (!player)
                    continue;

                if (Group* group = player->GetGroup())
                {
                    for (GroupReference* itr = group->GetFirstMember(); itr != nullptr; itr = itr->next())
                        GiveSamophlange(itr->GetSource());
                }
                else
                    GiveSamophlange(player);
            }

            tacklers.clear();
        }
};

enum WarlordKrogg
{
    POINT_KROGG_WARRIORS    = 1,    // smart_scripts 4264100: the front of the Axebite Warriors
    POINT_KROGG_POST        = 2,    // and back (3 and 4 repeat it)
};

static Position const kroggWarriorsPos = { 3527.5f, -6675.5f, 96.5f, 0.0f };
static Position const kroggPostPos     = { 3528.68f, -6686.35f, 96.36f, 0.0f };

// Warlord Krogg 42641 - his speech to the Axebite Warriors is SmartAI (timed list 4264100)
// Opening a quest giver's gossip stops his movement (WorldSession::HandleGossipHelloOpcode) and a stopped point move
// reports itself as arrived. This only takes up such a walk again on the next update, so that a player talking to
// him does not leave him speaking from the wrong spot or standing off his post.
struct npc_azshara_warlord_krogg : public SmartAI
{
    npc_azshara_warlord_krogg(Creature* creature) : SmartAI(creature), resumePoint(0) { }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == POINT_MOTION_TYPE && id >= POINT_KROGG_WARRIORS && id <= 4 && !me->IsInCombat()
            && me->GetExactDist2d(&Destination(id)) > 1.0f)
        {
            resumePoint = id;
            return;
        }

        SmartAI::MovementInform(type, id);
    }

    void UpdateAI(uint32 diff) override
    {
        if (resumePoint)
        {
            uint32 id = resumePoint;
            resumePoint = 0;
            if (!me->IsInCombat() && !me->IsInEvadeMode())
                me->GetMotionMaster()->MovePoint(id, Destination(id));
        }

        SmartAI::UpdateAI(diff);
    }

    private:
        uint32 resumePoint;

        static Position const& Destination(uint32 id)
        {
            return id == POINT_KROGG_WARRIORS ? kroggWarriorsPos : kroggPostPos;
        }
};

void AddSC_azshara_d1()
{
    new creature_script<npc_azshara_bilgewater_foreman>("npc_azshara_bilgewater_foreman");
    new creature_script<npc_azshara_smoot>("npc_azshara_smoot");
    new creature_script<npc_azshara_warlord_krogg>("npc_azshara_warlord_krogg");
}

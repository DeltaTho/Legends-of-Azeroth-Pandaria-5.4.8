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

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedEscortAI.h"
#include "SpellScript.h"
#include "Spell.h"
#include "Player.h"
#include "ObjectAccessor.h"
#include "TaskScheduler.h"
#pragma execution_character_set("UTF-8")

enum groundTroopsTypes
{
    NPC_AWOL_GRUNT_DESCIPLINED    = 42893,
    NPC_AWOL_GRUNT                = 42646,

    QUEST_READY_THE_GROUND_TROOPS = 26374,
    SPELL_CHEWING_OUT             = 80017,
    BROADCAST_CHEWS_OUT           = 42814, // "%s chews out an AWOL grunt." (the base points of both effects of 80017)

    TALK_CHALLENGE = 0,                    // turns on the player
    TALK_YIELD,                            // beaten
    TALK_APOLOGY,

    POINT_GRUNT_LEAVE             = 1,
    FACTION_GRUNT_BRAWL           = 16,
    GRUNT_CLAIM_TIME              = 4000,  // ms a click stays valid: the 2.5 s cast of 80017 and some slack
};

// AWOL Grunt 42646 - Ready the Ground Troops (26374)
// A click starts the player's 2.5 s Chewing Out cast (80017) and is remembered here; when the cast lands, its script
// hands the one grunt that was clicked to ChewedOutBy(). He then belongs to that player until he has left or reset:
// he apologizes or brawls with that player alone (the player's group and pets may hit him, he hits only the player),
// yields instead of dying, reports for duty and despawns. The credit goes to the player and to the group members
// near him.
struct npc_azshara_awol_grunt : public ScriptedAI
{
    npc_azshara_awol_grunt(Creature* creature) : ScriptedAI(creature), state(STATE_IDLE) { }

    enum States
    {
        STATE_IDLE,     // clickable
        STATE_BRAWL,    // fighting his player
        STATE_LEAVING,  // answered: credited, walking off, never clickable again in this life
    };

    void Reset() override
    {
        // spawn, respawn and evade (the player fled, died or logged out): a fresh grunt again
        scheduler.CancelAll();
        claims.clear();
        ownerGUID = ObjectGuid::Empty;
        state = STATE_IDLE;
        me->SetFaction(me->GetCreatureTemplate()->faction);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetReactState(REACT_AGGRESSIVE);

        // No yelling at him while he runs home: a creature in evade mode cannot attack or be hurt (Unit::Attack), so
        // a brawl could not start. JustReachedHome (or the check in UpdateAI) makes him clickable again.
        if (me->IsInEvadeMode())
            me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        else
            me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
    }

    void JustReachedHome() override
    {
        if (state == STATE_IDLE)
            me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
    }

    void OnSpellClick(Unit* clicker, bool& result) override
    {
        if (!result || state != STATE_IDLE || me->IsInCombat() || me->IsInEvadeMode())
            return;

        Player* player = clicker->ToPlayer();
        if (!player)
            return;

        // The hook also runs when the cast was refused (mounted, moving, already casting). Only a cast that this very
        // click started counts: it is the current spell and its timer has not run yet.
        Spell* spell = player->GetCurrentSpell(CURRENT_GENERIC_SPELL);
        if (!spell || spell->GetSpellInfo()->Id != SPELL_CHEWING_OUT || spell->GetCurrentCastTimer() != spell->GetCastTime())
            return;

        claims[player->GetGUID()] = getMSTime();
    }

    // Age in ms of the player's click on this grunt, or -1 if he has none that is still valid. The claim is used up.
    int32 TakeClaim(ObjectGuid playerGUID)
    {
        auto itr = claims.find(playerGUID);
        if (itr == claims.end())
            return -1;

        uint32 age = getMSTimeDiff(itr->second, getMSTime());
        claims.erase(itr);
        return age <= GRUNT_CLAIM_TIME ? int32(age) : -1;
    }

    // true if he answered the yell
    bool ChewedOutBy(Player* player)
    {
        if (state != STATE_IDLE || !me->IsAlive() || me->IsInCombat() || me->IsInEvadeMode())
            return false;

        if (player->GetQuestStatus(QUEST_READY_THE_GROUND_TROOPS) != QUEST_STATUS_INCOMPLETE)
            return false;

        claims.clear();
        ownerGUID = player->GetGUID();
        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        me->StopMoving();
        me->SetStandState(UNIT_STAND_STATE_STAND);
        me->SetFacingToObject(player);

        if (roll_chance_i(50))
        {
            state = STATE_LEAVING;
            Talk(TALK_APOLOGY, player);
            player->RewardPlayerAndGroupAtEvent(NPC_AWOL_GRUNT_DESCIPLINED, me, true);
            ScheduleLeave();
        }
        else
        {
            state = STATE_BRAWL;
            Talk(TALK_CHALLENGE, player);
            me->SetFaction(FACTION_GRUNT_BRAWL);
            // guards and other creatures stay out of it; he can still attack players (Unit::IsValidAttackTarget)
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
            // faction 16 is hostile to everybody: no pulling of passers-by (Bilgewater Harbor is a level 10-20 hub)
            me->SetReactState(REACT_DEFENSIVE);
            AttackStart(player);

            // refused (a game master, an unreachable player): no brawl, back to a fresh grunt
            if (me->GetVictim() != player || !me->IsInCombat())
                ScriptedAI::EnterEvadeMode(EVADE_REASON_NO_HOSTILES);
        }

        return true;
    }

    // true while nobody has him: idle, at his place, not fighting
    bool IsFree() const
    {
        return state == STATE_IDLE && me->IsAlive() && !me->IsInCombat() && !me->IsInEvadeMode();
    }

    // Spell::EffectTaunt and the threat list both come through here, and Unit::Attack asks nobody. In the brawl only
    // his player's side may turn him: a taunt from the player's group (a tank, a pet's Growl) holds him while its
    // aura lasts, anybody else's taunt does nothing (he keeps his victim: Creature::SelectVictim returns GetVictim()
    // under a taunt aura).
    void AttackStart(Unit* who) override
    {
        if (state == STATE_LEAVING || !who)
            return;

        if (state == STATE_BRAWL && !IsOnOwnersSide(who))
            return;

        ScriptedAI::AttackStart(who);
    }

    // In the brawl he goes for nobody but the player who chewed him out: not that player's pets, not his group, not a
    // passer-by who hits him (their threat references stay offline, ThreatReference::ShouldBeOffline). Taunts: see
    // AttackStart.
    bool CanAIAttack(Unit const* target) const override
    {
        if (state == STATE_IDLE)
            return true;

        return state == STATE_BRAWL && target->GetGUID() == ownerGUID;
    }

    void DamageTaken(Unit* attacker, uint32& damage) override
    {
        if (state == STATE_IDLE)
            return;

        // only the player who chewed him out, that player's group and their pets can hurt him; anybody else's hit
        // does nothing, and nobody can kill him
        if (state == STATE_LEAVING || !attacker || !IsOnOwnersSide(attacker))
        {
            damage = 0;
            return;
        }

        if (damage < me->GetHealth())
            return;

        // beaten, not killed
        damage = 0;
        state = STATE_LEAVING;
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

            if (Player* owner = ObjectAccessor::GetPlayer(*me, ownerGUID))
            {
                me->SetFacingToObject(owner);
                Talk(TALK_YIELD, owner);
                owner->RewardPlayerAndGroupAtEvent(NPC_AWOL_GRUNT_DESCIPLINED, me, true);
            }

            ScheduleLeave();
        });
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_GRUNT_LEAVE && state == STATE_LEAVING)
            me->DespawnOrUnsummon(100);
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        // a grunt that has answered stays locked until he is gone; Reset() would make him clickable again
        if (state == STATE_LEAVING)
            return;

        ScriptedAI::EnterEvadeMode(why);
    }

    void UpdateAI(uint32 diff) override
    {
        scheduler.Update(diff);

        if (state == STATE_LEAVING)
            return;

        if (state == STATE_BRAWL && !me->IsInCombat())
        {
            // a brawl without combat would never end (UpdateVictim does nothing out of combat)
            ScriptedAI::EnterEvadeMode(EVADE_REASON_NO_HOSTILES);
            return;
        }

        if (state == STATE_IDLE && !me->IsInCombat() && !me->IsInEvadeMode() && !me->HasFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK))
            me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

    private:
        TaskScheduler scheduler;
        std::map<ObjectGuid, uint32> claims;    // player -> getMSTime() of his click
        ObjectGuid ownerGUID;
        States state;

        // the player who chewed him out, that player's group, and their pets
        bool IsOnOwnersSide(Unit const* unit) const
        {
            Player const* player = unit->GetCharmerOrOwnerPlayerOrPlayerItself();
            if (!player)
                return false;

            if (player->GetGUID() == ownerGUID)
                return true;

            Player const* owner = ObjectAccessor::GetPlayer(*me, ownerGUID);
            return owner && player->IsInSameRaidWith(owner);
        }

        void ScheduleLeave()
        {
            scheduler.Schedule(Seconds(2), [this](TaskContext /*context*/)
            {
                Position pos = me->GetNearPosition(15.0f, frand(0.0f, 2 * M_PI));
                me->GetMotionMaster()->MovePoint(POINT_GRUNT_LEAVE, pos);
            });

            // whether or not he reaches the point
            scheduler.Schedule(Seconds(10), [this](TaskContext /*context*/)
            {
                me->DespawnOrUnsummon(100);
            });
        }
};

// Chewing Out 80017 (spellclick of the AWOL Grunt, cast by the player, 2.5 s)
// Effect 0 is a dummy on every unit within 10 yd of the caster, effect 1 a script effect on the caster; both carry
// broadcast text 42814 as base points.
class spell_azshara_chewing_out : public SpellScript
{
    PrepareSpellScript(spell_azshara_chewing_out);

    // One yell disciplines one grunt: the one the caster clicked (his latest click, if he changed his mind), also when
    // that grunt has walked on during the cast (four of them patrol; 20 yd covers 2.5 s of walking from click range).
    // If another player's yell took that grunt first, the nearest free grunt within the spell's own 10 yd hears it
    // instead; if there is none the caster reads "Invalid target".
    void SelectClickedGrunt(std::list<WorldObject*>& targets)
    {
        targets.clear();

        Player* caster = GetCaster()->ToPlayer();
        if (!caster)
            return;

        std::list<Creature*> grunts;
        caster->GetCreatureListWithEntryInGrid(grunts, NPC_AWOL_GRUNT, 20.0f);

        Creature* clicked = nullptr;
        int32 clickedAge = 0;
        Creature* nearestFree = nullptr;
        for (Creature* grunt : grunts)
        {
            if (!grunt->IsAIEnabled)
                continue;

            npc_azshara_awol_grunt* ai = dynamic_cast<npc_azshara_awol_grunt*>(grunt->AI());
            if (!ai)
                continue;

            int32 age = ai->TakeClaim(caster->GetGUID());
            if (!ai->IsFree())
                continue;

            if (age >= 0 && (!clicked || age < clickedAge))
            {
                clicked = grunt;
                clickedAge = age;
            }

            if (caster->GetExactDist(grunt) <= 10.0f && (!nearestFree || caster->GetExactDist(grunt) < caster->GetExactDist(nearestFree)))
                nearestFree = grunt;
        }

        if (!clicked)
            clicked = nearestFree;

        if (clicked)
            targets.push_back(clicked);
        else
            Spell::SendCastResult(caster, GetSpellInfo(), 0, SPELL_FAILED_BAD_TARGETS);
    }

    void HandleGrunt(SpellEffIndex /*effIndex*/)
    {
        Player* caster = GetCaster()->ToPlayer();
        Creature* grunt = GetHitCreature();
        if (!caster || !grunt || !grunt->IsAIEnabled)
            return;

        if (npc_azshara_awol_grunt* ai = dynamic_cast<npc_azshara_awol_grunt*>(grunt->AI()))
            answered = ai->ChewedOutBy(caster);
    }

    // effect 1 follows effect 0: no emote for a yell that no grunt answered
    void HandleEmote(SpellEffIndex /*effIndex*/)
    {
        if (!answered)
            return;

        if (Player* caster = GetCaster()->ToPlayer())
            caster->TextEmote(BROADCAST_CHEWS_OUT);
    }

    bool answered = false;

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_chewing_out::SelectClickedGrunt, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        OnEffectHitTarget += SpellEffectFn(spell_azshara_chewing_out::HandleGrunt, EFFECT_0, SPELL_EFFECT_DUMMY);
        OnEffectHitTarget += SpellEffectFn(spell_azshara_chewing_out::HandleEmote, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

/*
Quest: An Ancient Enemy -- needs some corrections
*/

static const Position ancientEnemyPos[3] =
{
    {-716.50f, -5597.82f, 25.56f, 1.23f}, // Vanira
    {-730.68f, -5592.52f, 25.5f, 0.52f}, // Zuni
    {-722.39f, -5597.65f, 25.5f, 0.89f}, // Vol'jin
};

enum ancientEnemy
{
        NPC_ZUNI                    = 38423,
        NPC_ZARJIRA                 = 38306,
        NPC_VANIRA                  = 38437,
        NPC_VOLJIN                  = 38225,
        EVENT_INTRO                 = 1,
        SPELL_FIRES                 = 72250,
        SPELL_FIRES_BEAM            = 73294,
};

static const uint32 GOSSIP_MENU_VOLJIN_READY = 11020;   // gossip_menu_option: "I am ready, Vol'jin."
static const uint32 npcId[3] = { NPC_ZUNI, NPC_VANIRA, NPC_VOLJIN };

class npc_voljin_ancient_enemy : public CreatureScript
{
    enum
    {
        QUEST_ANCIENT_ENEMY         = 24814,
        GOSSIP_VOLJIN               = 15318,

        SPELL_VOLJIN_CREDIT         = 73589,
        SPELL_SHADOW_SHOCK          = 73087,
        SPELL_SHOOT                 = 20463,

        EVENT_SHOOT                 = 2,
        EVENT_SHADOW_SHOCK          = 3,

        SAY_INTRO1                   = 0,
        SAY_INTRO2                   = 1,
        SAY_BRAZIERS                = 2,
        SAY_OUTRO_1                 = 3,
        SAY_OUTRO_2                 = 4,
        SAY_OUTRO_3                 = 5,
    };

    struct npc_voljin_ancient_enemyAI : public ScriptedAI
    {
        npc_voljin_ancient_enemyAI(Creature* c) : ScriptedAI(c) {}

        void Reset() override
        {
            EventInProgress = false;
            events.Reset();
            me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        }

        void AttackStart(Unit * who) override
        {
            ScriptedAI::AttackStartNoMove(who);
        }

        void DoAction(int32 /*action*/) override
        {
            if(EventInProgress)
                return;
            EventInProgress = true;

            for (int i=0; i<=2; ++i)
            {
                if(Creature * creature = i == 2 ? me : me->FindNearestCreature(i ? NPC_ZUNI : NPC_VANIRA, 20.0f))
                {
                    creature->AddUnitMovementFlag(MOVEMENTFLAG_WALKING);
                    creature->SetReactState(REACT_PASSIVE);
                    creature->GetMotionMaster()->MovePoint(0, ancientEnemyPos[i]);
                }
            }

            events.ScheduleEvent(EVENT_INTRO, 10000);
        }

        void JustEngagedWith(Unit * /*who*/) override
        {
            events.ScheduleEvent(EVENT_SHOOT, 2000);
            events.ScheduleEvent(EVENT_SHADOW_SHOCK, 5000);
        }

        void UpdateAI(uint32 diff) override
        {
            if(!EventInProgress)
                return;

            events.Update(diff);
            {
                if(uint32 eventId = events.ExecuteEvent())
                {
                    switch(eventId)
                    {
                    case EVENT_INTRO:
                        Talk(SAY_INTRO1);
                        if (Creature * zarjira = me->FindNearestCreature(NPC_ZARJIRA, 30.0f))
                            zarjira->AI()->DoAction(1);
                        break;
                    case EVENT_SHOOT:
                        DoCastVictim(SPELL_SHOOT);
                        events.ScheduleEvent(EVENT_SHOOT, urand(2000, 2500));
                        break;
                    case EVENT_SHADOW_SHOCK:
                        DoCastVictim(SPELL_SHADOW_SHOCK);
                        events.ScheduleEvent(EVENT_SHADOW_SHOCK, urand(8000, 10000));
                        break;
                    default:
                        break;
                    }
                }
            }
        }
    private:
        bool EventInProgress;
        EventMap events;
    };

public:

    bool OnGossipHello(Player* player, Creature* creature) override
    {
        if(player->GetQuestStatus(QUEST_ANCIENT_ENEMY) == QUEST_STATUS_INCOMPLETE)
        {
            player->ADD_GOSSIP_ITEM_DB(GOSSIP_MENU_VOLJIN_READY, 0, GOSSIP_SENDER_MAIN, GOSSIP_ACTION_INFO_DEF+1);
            player->SEND_GOSSIP_MENU(GOSSIP_VOLJIN, creature->GetGUID());            
        }
        return true;
    }

    bool OnGossipSelect(Player* player, Creature* creature, uint32 /*sender*/, uint32 action) override
    {
        player->PlayerTalkClass->ClearMenus();
        player->CLOSE_GOSSIP_MENU();
        if (action == GOSSIP_ACTION_INFO_DEF+1)
            creature->AI()->DoAction(1);
        player->KilledMonsterCredit(NPC_VOLJIN);
        creature->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_GOSSIP);
        return true;
    }

    npc_voljin_ancient_enemy() : CreatureScript("npc_voljin_ancient_enemy") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_voljin_ancient_enemyAI (creature);
    }
};

class npc_zarjira : public CreatureScript
{
    enum
    {
        NPC_FIRE_OF_THE_SEAS        = 38542,
        SPELL_FROSTBOLT             = 46987,
        SPELL_SUMMON_MANIFESTATION  = 73295,
        SPELL_DELUGE_OF_SHADOW      = 72044,

        EVENT_COMBAT                = 2,
        EVENT_FROSTBOLT             = 3,
        EVENT_MANIFESTATION         = 4,
        EVENT_FIRES                 = 5,

        SAY_INTRO                   = 1,
        SAY_FIRES                   = 2,
    };

    struct npc_zarjiraAI : public ScriptedAI
    {
        npc_zarjiraAI(Creature* c) : ScriptedAI(c) {}

        void Reset() override
        {
            me->SetReactState(REACT_PASSIVE);
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
        }

        void AttackStart(Unit * who) override
        {
            ScriptedAI::AttackStartNoMove(who);
        }

        void DoAction(int32 action) override
        {
            if(action == 1)
                events.ScheduleEvent(EVENT_INTRO, 12000);
            if(action == 2)
            {
                Talk(SAY_FIRES);
                if(Creature * voljin = me->FindNearestCreature(NPC_VOLJIN, 30.0f))
                    voljin->RemoveAllAuras();
            }
        }

        void JustDied(Unit* killer) override
        {
            for(int i=0;i<=2;++i)
                if(Creature * creature = me->FindNearestCreature(npcId[i], 30.0f))
                    creature->AI()->EnterEvadeMode();

            std::list<Player*> playerList;
            GetPlayerListInGrid(playerList, me, 50.0f);
            for (auto&& player : playerList)
                player->KilledMonsterCredit(NPC_ZARJIRA, ObjectGuid::Empty);
        }

        void JustEngagedWith(Unit *) override
        {
            events.ScheduleEvent(EVENT_FROSTBOLT, 3000);
            events.ScheduleEvent(EVENT_MANIFESTATION, 10000);
            events.ScheduleEvent(EVENT_FIRES, 60000);
        }

        void UpdateAI(uint32 diff) override
        {
            events.Update(diff);
            if(uint32 eventId = events.ExecuteEvent())
            {
                switch(eventId)
                {
                case EVENT_INTRO:
                    Talk(1);
                    events.ScheduleEvent(EVENT_COMBAT, 10000);
                    break;
                case EVENT_COMBAT:
                    {
                        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE);
                        me->SetReactState(REACT_AGGRESSIVE);
                        if(Creature * creature = me->FindNearestCreature(NPC_VOLJIN, 30.0f))
                            creature->CastSpell(me, SPELL_DELUGE_OF_SHADOW, true);

                        for(int i=0;i<=2;++i)
                        {
                            if(Creature * creature = me->FindNearestCreature(npcId[i], 30.0f))
                            {
                                me->SetInCombatWith(creature);
                                if(i == 2)
                                {
                                    me->Attack(creature, false);
                                    creature->Attack(me, false);
                                }
                                else
                                {
                                    creature->Attack(me, true);
                                    creature->GetMotionMaster()->MoveChase(me);
                                }

                            }
                        }
                        me->SetReactState(REACT_PASSIVE);
                    }
                    break;
                case EVENT_FROSTBOLT:
                    if(me->GetPower(POWER_MANA) <= me->GetMaxPower(POWER_MANA) / 4)
                        me->SetPower(POWER_MANA, me->GetMaxPower(POWER_MANA));
                    DoCastVictim(SPELL_FROSTBOLT);
                    events.ScheduleEvent(EVENT_FROSTBOLT, urand(2500, 3000));
                    break;
                case EVENT_MANIFESTATION:
                    if(Unit * target = SelectTarget(SELECT_TARGET_RANDOM, 0, 0.0f, true))
                        target->CastSpell(target, SPELL_SUMMON_MANIFESTATION, true);
                    events.ScheduleEvent(EVENT_MANIFESTATION, urand(10000, 15000));
                    break;
                case EVENT_FIRES:
                    {
                        if (Creature* ancientenemy = me->FindNearestCreature(38225, 100.0f, true))
                            ancientenemy->AI()->Talk(SAY_INTRO, me);
                        std::list<Creature*> cList;
                        me->GetCreatureListWithEntryInGrid(cList, NPC_FIRE_OF_THE_SEAS, 30.0f);
                        for(std::list<Creature*>::const_iterator i = cList.begin(); i != cList.end(); ++i)
                        {
                            (*i)->CastSpell((*i), SPELL_FIRES, true);
                            (*i)->CastSpell(me, SPELL_FIRES_BEAM, true);
                            (*i)->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);                            
                        }
                        events.ScheduleEvent(EVENT_FIRES, urand(60000, 80000));
                    }
                    break;
                default:
                    break;
                }
            }
        }
    private:
        EventMap events;
    };

public:
    npc_zarjira() : CreatureScript("npc_zarjira") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_zarjiraAI (creature);
    }
};

class npc_fire_of_the_seas : public CreatureScript
{
    enum
    {
        SPELL_STAMP_OUT_FIRES       = 73296,
    };

    struct npc_fire_of_the_seasAI : public ScriptedAI
    {
        npc_fire_of_the_seasAI(Creature* c) : ScriptedAI(c) {}

        void Reset() override
        {
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        }

        void SpellHit(Unit * /*caster*/, const SpellInfo * spell) override
        {
            if(spell->Id == SPELL_STAMP_OUT_FIRES)
            {
                me->RemoveAllAuras();
                me->InterruptNonMeleeSpells(true);
                if(Creature * zarjira = me->FindNearestCreature(NPC_ZARJIRA, 30.0f))
                    if(!zarjira->HasAura(SPELL_FIRES_BEAM))
                        zarjira->AI()->DoAction(2);
                me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
            }
        }
    private:
    };

public:
    npc_fire_of_the_seas() : CreatureScript("npc_fire_of_the_seas") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_fire_of_the_seasAI (creature);
    }
};

void AddSC_azshara()
{
    new creature_script<npc_azshara_awol_grunt>("npc_azshara_awol_grunt");
    new spell_script<spell_azshara_chewing_out>("spell_azshara_chewing_out");
    new npc_voljin_ancient_enemy();
    new npc_zarjira();
    new npc_fire_of_the_seas();
}

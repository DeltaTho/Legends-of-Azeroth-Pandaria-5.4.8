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
SDName: Mulgore
SD%Complete: 100
SDComment: Support for quest: 11129, 14491, 861
SDCategory: Mulgore
EndScriptData */

/* ContentData
npc_kyle_frenzied
npc_agitated_earth_spirit
npc_krang_stonehoof
npc_krang_sparring_partner
EndContentData */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "Player.h"
#include "SpellInfo.h"
#include "DatabaseEnv.h"
#include "Map.h"
#include "GameObject.h"
#include "MovementGenerator.h"
#include <list>
#include <set>
#include "ObjectAccessor.h"
#include "TemporarySummon.h"
#include "ThreatManager.h"
#include "GridNotifiers.h"
#include "GridNotifiersImpl.h"
#include "CellImpl.h"

/*#####
# npc_kyle_frenzied
######*/

enum KyleFrenzied
{
    EMOTE_SEE_LUNCH             = 0,
    EMOTE_EAT_LUNCH             = 1,
    EMOTE_DANCE                 = 2,    // Kyle the Friendly's line

    SPELL_LUNCH                 = 42222,
    NPC_KYLE_FRENZIED           = 23616,
    NPC_KYLE_FRIENDLY           = 23622,
    GO_KYLES_LUNCH              = 186265,

    POINT_LUNCH                 = 1,

    EVENT_KYLE_GO_TO_LUNCH      = 1,
    EVENT_KYLE_LUNCH_TIMEOUT,
    EVENT_KYLE_EAT,
    EVENT_KYLE_FRIENDLY,
    EVENT_KYLE_DANCE,
    EVENT_KYLE_FRENZIED_AGAIN
};

// Holds a creature where it stands, above its default movement, for as long as it is the top generator. In this MotionMaster
// MoveIdle() replaces the default (waypoint) generator for good (MOTION_SLOT_IDLE is the default slot), which is how Kyle froze
// after his first lunch. This one sits in the active slot instead; the event's own moves go in the controlled slot, above it,
// and it is back on top when each of them ends. Expiring it (MovementExpired with reset) resets the untouched waypoint
// generator, which runs on to the node it was heading for
class KyleHoldMovementGenerator : public MovementGenerator
{
public:
    bool Initialize(Unit* owner) override { owner->StopMoving(); return true; }
    bool Reset(Unit* owner) override { owner->StopMoving(); return true; }
    bool Update(Unit* /*owner*/, uint32 /*diff*/) override { return true; }
    void Deactivate(Unit* /*owner*/) override { }
    void Finalize(Unit* /*owner*/, bool /*active*/, bool /*movementInform*/) override { }
    MovementGeneratorType GetMovementGeneratorType() const override { return IDLE_MOTION_TYPE; }
};

// Kyle's Gone Missing! (11129): Tender Strider Meat (42222) hits Kyle and drops a Kyle's Lunch (186265) at the feeder's feet
// for 60 s. Sourced sequence (TDB 4.4.2 = 12.1.0 smart_scripts 23616, actionlists 2361600 and 2362200; broadcast texts
// 22068-22070; Wowhead comments): he stops, howls (oneshot 393), after 5 s runs to the closest lunch within 50 yd, eats it
// (state 69), 4 s later is Kyle the Friendly, 5 s later thanks you with a special dance (state 400) and the quest credits; 30 s
// later the Frenzied runs his loop again. The TDB credits the players within 10 yd; here also everyone who fed him
// during the event (the spell has used up a second feeder's meat), within 40 yd. The lunch is a wild object without an owner,
// so the old Unit::GetGameObject(42222) lookup never found it and he ate where he had stopped. Ours: the howl text at the stop
// (the TDB never says it), stopping beside the meat rather than on it, and the way back: the TDB despawns the summoned Friendly
// and respawns the Frenzied at his spawn at once; here the same creature turns back into 23616 where he danced and runs on to
// the node of his path he was heading for (no despawn, so no respawn and corpse-decay wait)
class npc_kyle_frenzied : public CreatureScript
{
public:
    npc_kyle_frenzied() : CreatureScript("npc_kyle_frenzied") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_kyle_frenziedAI(creature);
    }

    struct npc_kyle_frenziedAI : public ScriptedAI
    {
        npc_kyle_frenziedAI(Creature* creature) : ScriptedAI(creature), _eventActive(false) { }

        void Reset() override
        {
            _events.Reset();
            _feeders.clear();
            _lunchGUID = ObjectGuid::Empty;
            _eventActive = false;

            me->SetEmoteState(EMOTE_ONESHOT_NONE);
            if (me->GetEntry() == NPC_KYLE_FRIENDLY)
                me->UpdateEntry(NPC_KYLE_FRENZIED);

            // Creature::Respawn reverts the entry (UpdateEntry -> InitEntry, which sets the default movement type to the
            // template's: 0 for both Kyles) and only then calls InitDefault and this Reset, so the respawned Kyle would stand
            // idle. Put back the spawn's movement type (2, his path) and its generator
            if (RestoreSpawnMovementType())
                me->GetMotionMaster()->InitDefault();
        }

        void SpellHit(Unit* caster, SpellInfo const* spell) override
        {
            if (spell->Id != SPELL_LUNCH || !caster || caster->GetTypeId() != TYPEID_PLAYER || me->GetEntry() != NPC_KYLE_FRENZIED)
                return;

            _feeders.insert(caster->GetGUID());

            if (_eventActive)
                return;

            _eventActive = true;
            me->GetMotionMaster()->Add(new KyleHoldMovementGenerator(), MOTION_SLOT_ACTIVE);
            me->SetFacingToObject(caster);
            Talk(EMOTE_SEE_LUNCH);
            me->HandleEmoteCommand(EMOTE_ONESHOT_CREATURE_SPECIAL);
            _events.ScheduleEvent(EVENT_KYLE_GO_TO_LUNCH, 5000);
        }

        void MovementInform(uint32 type, uint32 pointId) override
        {
            if (type != POINT_MOTION_TYPE || !_eventActive)
                return;

            // Acted on in UpdateAI: this is called from inside the MotionMaster's update
            if (pointId == POINT_LUNCH)
            {
                _events.CancelEvent(EVENT_KYLE_LUNCH_TIMEOUT);
                _events.ScheduleEvent(EVENT_KYLE_EAT, 1);
            }
        }

        void UpdateAI(uint32 diff) override
        {
            if (!_eventActive)
                return;

            _events.Update(diff);

            while (uint32 eventId = _events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_KYLE_GO_TO_LUNCH:
                    {
                        GameObject* lunch = FindLunch();
                        if (!lunch)
                        {
                            ResumePath();
                            return;
                        }

                        _lunchGUID = lunch->GetGUID();
                        float x, y, z;
                        lunch->GetNearPoint(me, x, y, z, 0.5f, lunch->GetAngle(me));
                        me->SetWalk(false);
                        me->GetMotionMaster()->MovePoint(POINT_LUNCH, x, y, z, true, MOTION_SLOT_CONTROLLED);
                        _events.ScheduleEvent(EVENT_KYLE_LUNCH_TIMEOUT, 15000);
                        break;
                    }
                    case EVENT_KYLE_LUNCH_TIMEOUT:
                        // Stuck on the way: eat where he is (the point move is dropped and the hold below it is back on top)
                        if (me->GetMotionMaster()->GetCurrentMovementGeneratorType() == POINT_MOTION_TYPE)
                            me->GetMotionMaster()->MovementExpired(false);
                        // A non-reset expire does not reset the hold, so the run's spline would carry on: stop it
                        me->StopMoving();
                        _events.ScheduleEvent(EVENT_KYLE_EAT, 1);
                        break;
                    case EVENT_KYLE_EAT:
                        if (GameObject* lunch = ObjectAccessor::GetGameObject(*me, _lunchGUID))
                            me->SetFacingToObject(lunch);
                        Talk(EMOTE_EAT_LUNCH);
                        me->SetEmoteState(EMOTE_STATE_USE_STANDING);
                        _events.ScheduleEvent(EVENT_KYLE_FRIENDLY, 4000);
                        break;
                    case EVENT_KYLE_FRIENDLY:
                        // The lunch is eaten: take it away, or a feeding in the next minute sends him back to it
                        if (GameObject* lunch = ObjectAccessor::GetGameObject(*me, _lunchGUID))
                            if (!lunch->GetDBTableGUIDLow())
                                lunch->Delete();
                        _lunchGUID = ObjectGuid::Empty;
                        me->SetEmoteState(EMOTE_ONESHOT_NONE);
                        me->UpdateEntry(NPC_KYLE_FRIENDLY);
                        RestoreSpawnMovementType();
                        _events.ScheduleEvent(EVENT_KYLE_DANCE, 5000);
                        break;
                    case EVENT_KYLE_DANCE:
                        Talk(EMOTE_DANCE);
                        me->SetEmoteState(EMOTE_STATE_DANCESPECIAL);
                        GiveCredit();
                        _events.ScheduleEvent(EVENT_KYLE_FRENZIED_AGAIN, 30000);
                        break;
                    case EVENT_KYLE_FRENZIED_AGAIN:
                        // Back to Kyle the Frenzied where he stands (InitEntry leaves the template's movement type: put the
                        // spawn's back), then on along his path
                        me->SetEmoteState(EMOTE_ONESHOT_NONE);
                        me->UpdateEntry(NPC_KYLE_FRENZIED);
                        RestoreSpawnMovementType();
                        ResumePath();
                        return;
                    default:
                        break;
                }
            }
        }

    private:
        // The closest summoned lunch within 50 yd (TDB); a 186265 spawned from the DB is a sniff leftover, nobody's meat
        GameObject* FindLunch() const
        {
            std::list<GameObject*> lunches;
            me->GetGameObjectListWithEntryInGrid(lunches, GO_KYLES_LUNCH, 50.0f);

            GameObject* closest = nullptr;
            for (GameObject* lunch : lunches)
                if (!lunch->GetDBTableGUIDLow() && lunch->isSpawned()
                    && (!closest || me->GetExactDist2dSq(lunch) < me->GetExactDist2dSq(closest)))
                    closest = lunch;

            return closest;
        }

        // KilledMonsterCredit counts only for a player whose log holds the objective
        void GiveCredit()
        {
            std::list<Player*> players;
            me->GetPlayerListInGrid(players, 40.0f);
            for (Player* player : players)
            {
                if (!player->IsAlive())
                    continue;

                if (_feeders.count(player->GetGUID()) || me->IsWithinDist(player, 10.0f))
                    player->KilledMonsterCredit(NPC_KYLE_FRENZIED);
            }
        }

        // True when it had to be put back (an UpdateEntry left the template's)
        bool RestoreSpawnMovementType()
        {
            CreatureData const* data = me->GetCreatureData();
            if (!data || me->GetDefaultMovementType() == MovementGeneratorType(data->movementType))
                return false;

            me->SetDefaultMovementType(MovementGeneratorType(data->movementType));
            return true;
        }

        // After the dance, or with nothing to eat: back to his run, on to the node he was heading for
        void ResumePath()
        {
            _events.Reset();
            _feeders.clear();
            _eventActive = false;
            me->SetEmoteState(EMOTE_ONESHOT_NONE);
            if (me->GetMotionMaster()->GetCurrentMovementGeneratorType() == IDLE_MOTION_TYPE && me->GetMotionMaster()->GetMotionSlot(MOTION_SLOT_ACTIVE))
                me->GetMotionMaster()->MovementExpired(true);
        }

        EventMap _events;
        std::set<ObjectGuid> _feeders;
        ObjectGuid _lunchGUID;
        bool _eventActive;
    };
};

// Lunch for Kyle (42222, the Tender Strider Meat): effect 0 finds Kyle the Frenzied by TARGET_UNIT_NEARBY_ENTRY within the spell's
// 30 yd, effect 1 drops the lunch at the caster. When no Kyle is found Spell::SelectImplicitNearbyTargets here only returns (TCPP
// and TrinityCore fail the cast with SPELL_FAILED_BAD_IMPLICIT_TARGETS), so the cast went on with effect 1 alone and the meat (one
// charge) was used up for nothing: Kyle too far, or Kyle the Friendly (condition 13 allows 23616 only). Refuse the cast instead:
// "Invalid target" while Kyle the Friendly is in range, "Out of range" otherwise. Ours: the reasons
class spell_mulgore_lunch_for_kyle : public SpellScript
{
    PrepareSpellScript(spell_mulgore_lunch_for_kyle);

    SpellCastResult CheckCast()
    {
        Unit* caster = GetCaster();
        float const range = GetSpellInfo()->GetMaxRange(GetSpellInfo()->IsPositive(), caster, GetSpell());
        if (caster->FindNearestCreature(NPC_KYLE_FRENZIED, range, true))
            return SPELL_CAST_OK;

        if (caster->FindNearestCreature(NPC_KYLE_FRIENDLY, range, true))
            return SPELL_FAILED_BAD_TARGETS;

        return SPELL_FAILED_OUT_OF_RANGE;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_mulgore_lunch_for_kyle::CheckCast);
    }
};

enum Events
{
    EVENT_CAST_WAR_STOMP = 1,
    EVENT_CAST_CLEAVE = 2
};

enum CampNaracheBattle
{
    SPELL_REND                  = 11977,
    SPELL_SHOOT_GUN             = 70092,
    SPELL_PERMANENT_FEIGN_DEATH = 29266,
    NPC_ROMOS_HALF_SIZE_BUNNY   = 37162
};

// Out of a fight (its invader dead) a brave shoots at the nearest Romo's Half-Size Bunny within 5 yd every 4-8 s (TDB 4.4.2 and
// 12.1.0 smart_scripts 36942 id 2); the braves posed as dead do not. Reset clears the fight's events, which used to pile up
// one more War Stomp and Cleave per evade
struct npc_fledgling_brave : public ScriptedAI
{
    npc_fledgling_brave(Creature* creature) : ScriptedAI(creature), shoot_gun_timer(urand(4 * IN_MILLISECONDS, 8 * IN_MILLISECONDS)) { }

    void Reset() override
    {
        events.Reset();
        events.ScheduleEvent(EVENT_CAST_WAR_STOMP, 10000);
        events.ScheduleEvent(EVENT_CAST_CLEAVE, 10000);
    }

    void DamageTaken(Unit* attacker, uint32& damage) override
    {
        if (attacker->GetTypeId() != TYPEID_PLAYER && !HealthAbovePct(85))
            damage = 0;
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
        {
            if (shoot_gun_timer <= diff)
            {
                shoot_gun_timer = urand(4 * IN_MILLISECONDS, 8 * IN_MILLISECONDS);
                if (!me->HasAura(SPELL_PERMANENT_FEIGN_DEATH) && !me->IsInEvadeMode())
                    if (Creature* bunny = me->FindNearestCreature(NPC_ROMOS_HALF_SIZE_BUNNY, 5.0f))
                        DoCast(bunny, SPELL_SHOOT_GUN);
            }
            else
                shoot_gun_timer -= diff;
            return;
        }

        events.Update(diff);

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_CAST_WAR_STOMP:
                    DoCastVictim(81500);
                    events.ScheduleEvent(EVENT_CAST_WAR_STOMP, urand(3.5 * IN_MILLISECONDS, 12 * IN_MILLISECONDS));
                    break;
                case EVENT_CAST_CLEAVE:
                    DoCastVictim(81502);
                    events.ScheduleEvent(EVENT_CAST_CLEAVE, urand(3.5 * IN_MILLISECONDS, 12 * IN_MILLISECONDS));
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    EventMap events;
    uint32 shoot_gun_timer;
};

// Rend on its victim, first after 2-4 s of a fight, then every 25-28 s (TDB 4.4.2 and 12.1.0 smart_scripts 36943 id 1). The
// timer was unsigned and tested for <= 0, so it wrapped past zero and Rend was practically never cast
struct npc_bristleback_invader : public ScriptedAI
{
    npc_bristleback_invader(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        cast_rend_timer = urand(2 * IN_MILLISECONDS, 4 * IN_MILLISECONDS);
    }

    void DamageTaken(Unit* attacker, uint32& damage) override
    {
        if (attacker->GetTypeId() != TYPEID_PLAYER && !HealthAbovePct(85))
            damage = 0;
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        if (cast_rend_timer <= diff)
        {
            DoCastVictim(SPELL_REND);
            cast_rend_timer = urand(25 * IN_MILLISECONDS, 28 * IN_MILLISECONDS);
        }
        else
            cast_rend_timer -= diff;

        DoMeleeAttackIfReady();
    }

private:
    uint32 cast_rend_timer;
};

enum LastRitesFirstRites
{
    QUEST_LAST_RITES_FIRST_RITES = 24861,
    NPC_OFFERING_CREDIT_BUNNY    = 38438
};

// Last Rites, First Rites: the Water Pitcher's Funeral Offering (71898) places the offering. Its cast already needs the grave's
// spell focus (1647, object 301041, 20 yd), so a cast that goes off is an offering at the grave: credit the caster, as the
// objective "Offering Placed" and the comments ("Simply use the pitcher near the funeral stand") say. The only credit before
// was the end of Chief Hawkwind's eulogy, 22 s after accepting, which a second player's accept restarts and takes over
// (SMART_ACTION_CALL_TIMED_ACTIONLIST -> SetScript9 with the new invoker). The spell's own dummy effect (nearby entry, 10 yd
// spell range) cannot do it: the focus allows 20 yd. Ours: the mechanism; the speech credit stays (both TDBs).
class spell_mulgore_funeral_offering : public SpellScript
{
    PrepareSpellScript(spell_mulgore_funeral_offering);

    void HandleAfterCast()
    {
        if (Player* player = GetCaster()->ToPlayer())
            if (player->GetQuestStatus(QUEST_LAST_RITES_FIRST_RITES) == QUEST_STATUS_INCOMPLETE)
                player->KilledMonsterCredit(NPC_OFFERING_CREDIT_BUNNY);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_mulgore_funeral_offering::HandleAfterCast);
    }
};

enum RiteOfTheWinds
{
    QUEST_RITE_OF_THE_WINDS = 24215,
    NPC_EAGLE_SPIRIT        = 36790
};

// The Eagle Spirit's last waypoint (waypoints 36790 point 8), 13 yd from Ahmo Thunderhorn in Bloodhoof; the ground there is at
// about z -8 (the neighbouring spawns)
Position const EagleSpiritLanding = { -2343.87f, -401.828f, -8.32087f, 0.7f };

// Rite of the Winds: a logout or a crash during the Eagle Spirit's flight from Fargaze Mesa to Bloodhoof. WorldSession::LogoutPlayer
// saves the player (SaveToDB) before CleanupsBeforeDelete/RemoveFromWorld empty the seat, with OnPlayerLogout in between, so the
// saved position is the passenger's spot in the air (up to z 242, some 230 yd over the plain); Player::LoadFromDB has a mid-air
// guard for taxi flights only, so the player logged in on foot up there and fell to his death. Ours, as Durotar's
// player_durotar_watershed: OnLogout, while seated on an Eagle Spirit, the saved position is moved to the landing point by an
// update queued after that save (ASSUMES the character database's async queue runs in order: one worker, the default and the live
// setting). Backstop at login, also for a crash after an autosave in the seat: a player on map 1 inside the flight's box, Rite of
// the Winds complete, not on a vehicle, mount or in flight, more than 4 yd over the ground or water, is put down at the landing.
class player_mulgore_rite_of_the_winds : public PlayerScript
{
public:
    player_mulgore_rite_of_the_winds() : PlayerScript("player_mulgore_rite_of_the_winds") { }

    void OnLogout(Player* player) override
    {
        Unit* vehicle = player->GetVehicleBase();
        if (!vehicle || vehicle->GetTypeId() != TYPEID_UNIT || vehicle->GetEntry() != NPC_EAGLE_SPIRIT)
            return;

        CharacterDatabase.PExecute("UPDATE characters SET map = 1, position_x = %f, position_y = %f, position_z = %f, orientation = %f, "
            "trans_x = 0, trans_y = 0, trans_z = 0, trans_o = 0, transguid = 0 WHERE guid = %u",
            EagleSpiritLanding.GetPositionX(), EagleSpiritLanding.GetPositionY(), EagleSpiritLanding.GetPositionZ(),
            EagleSpiritLanding.GetOrientation(), player->GetGUID().GetCounter());
    }

    void OnLogin(Player* player) override
    {
        if (player->GetQuestStatus(QUEST_RITE_OF_THE_WINDS) != QUEST_STATUS_COMPLETE || !MayBeEagleLeftover(player))
            return;

        PutDownAfterLogin(player, 10);
    }

private:
    // The flight runs from Dyami (-2933,-43) to Bloodhoof (-2344,-402) and swings out to x -2544 / y -525: that box with a
    // margin. It takes in the top of Fargaze Mesa and Bloodhoof itself, where the 4 yd ground test leaves a standing player be.
    // One on a flying mount, in flight form, levitating or hovering is up there on purpose and is left alone
    static bool MayBeEagleLeftover(Player* player)
    {
        return player->GetMapId() == 1 && player->GetPositionX() > -2960.0f && player->GetPositionX() < -2320.0f
            && player->GetPositionY() > -560.0f && player->GetPositionY() < -20.0f
            && !player->GetVehicle() && !player->IsInFlight() && !player->IsMounted() && !player->IsFlying()
            && !player->HasAuraType(SPELL_AURA_FLY) && !player->HasAuraType(SPELL_AURA_MOD_INCREASE_MOUNTED_FLIGHT_SPEED)
            && !player->HasAuraType(SPELL_AURA_HOVER);
    }

    // Checked a second after login, outside OnLogin (a teleport inside OnLogin would come in the middle of the login itself), and
    // again every second, at most `triesLeft` more times, while the player is not yet in the world, the session is still in
    // HandlePlayerLogin or another teleport is pending. This core does not track the client's loading screen (CMSG_LOAD_SCREEN is
    // read and dropped); none is needed: Player::TeleportTo relocates a near teleport on the server at once and the client acks
    // it (CMSG_MOVE_TELEPORT_ACK) when it gets there, loading screen or not. The landing point is 0.4 yd above the terrain there
    // (-8.70, extracted map 1; no vmap surface)
    static void PutDownAfterLogin(Player* player, uint8 triesLeft)
    {
        player->m_Events.AddLambdaEventAtOffset([player, triesLeft]()
        {
            if (!player->IsInWorld() || player->GetSession()->PlayerLoading() || player->IsBeingTeleported())
            {
                if (triesLeft)
                    PutDownAfterLogin(player, triesLeft - 1);
                return;
            }

            if (!MayBeEagleLeftover(player))
                return;

            float const level = player->GetMap()->GetWaterOrGroundLevel(player->GetPhaseMask(), player->GetPositionX(),
                player->GetPositionY(), player->GetPositionZ());
            if (player->GetPositionZ() - level <= 4.0f)
                return;

            player->NearTeleportTo(EagleSpiritLanding.GetPositionX(), EagleSpiritLanding.GetPositionY(),
                EagleSpiritLanding.GetPositionZ(), EagleSpiritLanding.GetOrientation());
        }, 1000);
    }
};

/*######
# npc_agitated_earth_spirit
######*/

enum TheRestlessEarth
{
    SPELL_SOOTHE_EARTH_SPIRIT           = 69453,
    SPELL_ROCK_BARRAGE                  = 81305,
    NPC_EARTH_SPIRIT_CREDIT             = 36872,
    FACTION_EARTH_SPIRIT_CALMED         = 35,
    FACTION_EARTH_SPIRIT_DISPLEASED     = 14,
    SAY_EARTH_SPIRIT_DISPLEASED         = 0,
    POINT_EARTH_SPIRIT_DRUMMER          = 1,

    EVENT_EARTH_SPIRIT_ARRIVED          = 1,
    EVENT_EARTH_SPIRIT_APPROACH_TIMEOUT,
    EVENT_EARTH_SPIRIT_REACT,
    EVENT_EARTH_SPIRIT_ROCK_BARRAGE
};

enum EarthSpiritState
{
    EARTH_SPIRIT_IDLE,          // wandering, faction 190
    EARTH_SPIRIT_APPROACHING,   // drummed: walking up to the drummer; further drums do nothing
    EARTH_SPIRIT_LISTENING,     // standing in front of the drummer for 3 s
    EARTH_SPIRIT_DISPLEASED,    // faction 14, fighting
    EARTH_SPIRIT_LEAVING        // faction 35, despawning
};

// The Restless Earth (14491): the Drum of the Soothed Earth (69453, a dummy that only hits 36845) played to an Agitated Earth
// Spirit. What the player should see (Wowhead comments 2011-11-17 jtbalogh, 2013-08-20 Veradas, 2011-10-13 Darnag; boss emote
// 36715): the spirit comes to you and stops in front of you; then it either calms down, turns green and disappears (+1 Spirits
// Calmed, credit 36872 by entry), or "The spirit is displeased and attacks!", turns red and attacks; run, and once it gives up
// the chase it stops, turns green and disappears, without credit. A spirit you attacked turns red and gives no credit. Neither
// TDB scripts the drum (36845 has only Rock Barrage there). Ours: the 50/50 roll (kept from LoA's SmartAI; no source gives a
// rate), the walk (it gives up, no credit, after 15 s without reaching a drummer who keeps moving), the 3 s in front of you (comments: a 2-3 s head start after it stops), the despawn delays, and the end of
// the chase at the leash (the threat radius round its spawn). Rock Barrage as the SmartAI it replaces (4.5-5.5 s, then every
// 18.5-21.5 s). Every way out of a drummed state is a despawn or a death (the respawn restores faction 190 in Reset and the
// random walk through InitDefault), or, if the drummer is gone, InitDefault at once
struct npc_agitated_earth_spirit : public ScriptedAI
{
    npc_agitated_earth_spirit(Creature* creature) : ScriptedAI(creature), _state(EARTH_SPIRIT_IDLE), _savedCorpseDelay(0),
        _corpseDelaySaved(false) { }

    void Reset() override
    {
        _events.Reset();
        _state = EARTH_SPIRIT_IDLE;
        _drummerGUID = ObjectGuid::Empty;
        me->RestoreFaction();
        if (_corpseDelaySaved)
        {
            me->SetCorpseDelay(_savedCorpseDelay);
            _corpseDelaySaved = false;
        }
    }

    void SpellHit(Unit* caster, SpellInfo const* spell) override
    {
        if (spell->Id != SPELL_SOOTHE_EARTH_SPIRIT || _state != EARTH_SPIRIT_IDLE || me->IsInCombat() || me->IsInEvadeMode())
            return;

        Player* player = caster ? caster->ToPlayer() : nullptr;
        if (!player)
            return;

        _drummerGUID = player->GetGUID();
        _state = EARTH_SPIRIT_APPROACHING;
        // No more wandering: the idle default stays until the despawn, the death or ResumeWandering
        me->GetMotionMaster()->MoveIdle();
        me->StopMoving();
        WalkTo(player);
        _events.ScheduleEvent(EVENT_EARTH_SPIRIT_APPROACH_TIMEOUT, 15000);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        // Acted on in UpdateAI: this is called from inside the MotionMaster's update
        if (type == POINT_MOTION_TYPE && pointId == POINT_EARTH_SPIRIT_DRUMMER && _state == EARTH_SPIRIT_APPROACHING)
            _events.ScheduleEvent(EVENT_EARTH_SPIRIT_ARRIVED, 1);
    }

    void EnterCombat(Unit* /*victim*/) override
    {
        // Attacked while it was coming or listening: it turns red, no credit
        if (_state == EARTH_SPIRIT_APPROACHING || _state == EARTH_SPIRIT_LISTENING)
        {
            _events.Reset();
            _state = EARTH_SPIRIT_DISPLEASED;
            me->SetFaction(FACTION_EARTH_SPIRIT_DISPLEASED);
            me->SetWalk(false);
        }

        _events.ScheduleEvent(EVENT_EARTH_SPIRIT_ROCK_BARRAGE, urand(4500, 5500));
    }

    void EnterEvadeMode(EvadeReason why) override
    {
        if (_state == EARTH_SPIRIT_IDLE)
        {
            ScriptedAI::EnterEvadeMode(why);
            return;
        }

        if (_state == EARTH_SPIRIT_LEAVING || !_EnterEvadeMode(why))
            return;

        // A drummed spirit that gives up the chase (leash, drummer dead or gone) never walks home hostile: it turns green and
        // disappears, no credit
        _events.Reset();
        _state = EARTH_SPIRIT_LEAVING;
        me->GetMotionMaster()->Clear();
        me->StopMoving();
        me->SetFaction(FACTION_EARTH_SPIRIT_CALMED);
        Vanish();
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_EARTH_SPIRIT_ARRIVED:
                {
                    if (_state != EARTH_SPIRIT_APPROACHING)
                        break;

                    Player* player = GetDrummer();
                    if (!player)
                    {
                        ResumeWandering();
                        return;
                    }

                    // The drummer moved off while it walked: follow up (after 15 s without reaching him it gives up)
                    if (!me->IsWithinDist(player, 6.0f))
                        WalkTo(player);
                    else
                        Listen(player);
                    break;
                }
                case EVENT_EARTH_SPIRIT_APPROACH_TIMEOUT:
                    if (_state != EARTH_SPIRIT_APPROACHING)
                        break;

                    // It never reached the drummer (he kept moving): credit comes only when it gets to you (2011-11-17
                    // jtbalogh), so it goes back to wandering, neither calmed nor displeased
                    ResumeWandering();
                    return;
                case EVENT_EARTH_SPIRIT_REACT:
                {
                    if (_state != EARTH_SPIRIT_LISTENING)
                        break;

                    Player* player = GetDrummer();
                    if (!player)
                    {
                        ResumeWandering();
                        return;
                    }

                    if (urand(0, 1))
                    {
                        _state = EARTH_SPIRIT_LEAVING;
                        me->SetFaction(FACTION_EARTH_SPIRIT_CALMED);
                        player->KilledMonsterCredit(NPC_EARTH_SPIRIT_CREDIT);
                        Vanish();
                        return;
                    }

                    _state = EARTH_SPIRIT_DISPLEASED;
                    me->SetFaction(FACTION_EARTH_SPIRIT_DISPLEASED);
                    Talk(SAY_EARTH_SPIRIT_DISPLEASED, player);
                    me->SetWalk(false);
                    AttackStart(player);
                    break;
                }
                case EVENT_EARTH_SPIRIT_ROCK_BARRAGE:
                    if (me->GetVictim())
                        DoCastVictim(SPELL_ROCK_BARRAGE);
                    _events.ScheduleEvent(EVENT_EARTH_SPIRIT_ROCK_BARRAGE, urand(18500, 21500));
                    break;
                default:
                    break;
            }
        }

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    // The drummer, if he can still be met: in the world, alive, within 60 yd
    Player* GetDrummer() const
    {
        Player* player = ObjectAccessor::GetPlayer(*me, _drummerGUID);
        if (!player || !player->IsInWorld() || !player->IsAlive() || !me->IsWithinDist(player, 60.0f))
            return nullptr;
        return player;
    }

    // Walk up and stop in front of him
    void WalkTo(Player* player)
    {
        float x, y, z;
        player->GetContactPoint(me, x, y, z, 0.5f);
        me->SetWalk(true);
        me->GetMotionMaster()->MovePoint(POINT_EARTH_SPIRIT_DRUMMER, x, y, z);
    }

    void Listen(Player* player)
    {
        _events.CancelEvent(EVENT_EARTH_SPIRIT_APPROACH_TIMEOUT);
        _state = EARTH_SPIRIT_LISTENING;
        if (player)
            me->SetFacingToObject(player);
        _events.ScheduleEvent(EVENT_EARTH_SPIRIT_REACT, 3000);
    }

    // Gone in 1.5 s and back after the spawn's own respawn time (120 s): Creature::setDeathState adds the corpse delay to the
    // respawn time even of a despawn (Corpse.Decay, 60 s more), so it is 0 for this despawn and put back in Reset (a killed
    // spirit keeps its corpse for looting)
    void Vanish()
    {
        if (!_corpseDelaySaved)
        {
            _savedCorpseDelay = me->GetCorpseDelay();
            _corpseDelaySaved = true;
        }
        me->SetCorpseDelay(0);
        me->DespawnOrUnsummon(1500);
    }

    // The drummer left, died or logged out before it reacted, or it never reached him: back to its wandering, nothing happened
    void ResumeWandering()
    {
        _events.Reset();
        _state = EARTH_SPIRIT_IDLE;
        _drummerGUID = ObjectGuid::Empty;
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->InitDefault();
    }

    EventMap _events;
    EarthSpiritState _state;
    ObjectGuid _drummerGUID;
    uint32 _savedCorpseDelay;
    bool _corpseDelaySaved;
};

/*######
# War Dance (24540): Orno Grimtotem 36931, Baine Bloodhoof 37058, Grimtotem Ambusher 37062
######*/

// What the player sees (comment 2010-11-24 [+40] with the full script, wiki "War Dance", Orno comments 2010-11-26 and 2011-02-11):
// Orno, a level 10 elite, is fought down to below 800 of his 990 health; he says "I've had enough of this!", stops fighting and
// stands red but unattackable; Baine runs in and answers "So have I, Grimtotem."; Orno shouts "GET HIM!" and two Grimtotem
// Ambushers spring up behind Baine and swing at him (players may kill them, but need not); Orno laughs ("You will die in
// shame..."), Baine answers with his two voiced lines and war-stomps - the ambushers still standing are knocked back and die -
// then charges Orno, knocking him back to 1 health; "This isn't over, Baine..." / "It is for you." and one swing kills Orno;
// Baine's two closing lines, then he walks off and is gone. Alliance players see the same scene; Baine is red to them but cannot
// be attacked (comment 2011-02-11). Credit (ours, not sourced; dossier A "[O choice, sourced intent]"): when Orno gives up, to
// every player who fought him (threat list, tapper) and their group members nearby, not at his death.
// Sourced: the threshold (below 800 of 990, about 80 %), the line order and speakers, who fights whom, War Stomp killing the
// ambushers, the charge to 1 hp, the final blow, Baine leaving, red but unattackable. Spells: War Stomp 69847 (knock back),
// "Grimtotem Ambush!" 69827 / 69834 (summon 37062 at the caster's back / back right; both on Baine's template, so Baine's back),
// War Harness 69756 [S names and DBC]. Ours: every timing, Baine's entry point (the repack's spot at the pass), where he stops
// (8 yd from Orno, wherever Orno gave up), the ambushers' swings being emotes (no real fight: an NPC that enters combat loses
// IMMUNE_TO_PC in Unit::SetInCombatState), the charge done as a charge move + knock back + 1 hp instead of the spell 69879 (it
// needs both units attackable by NPCs and puts Baine in combat), the 120 s failsafe, the credit (above), Orno's 60 s respawn.
// Why C++ and not SmartAI: SmartAI COMBAT_STOP left Orno engaged with his chase generator on top, so CreatureAI::UpdateVictim's
// #904 branch evaded him on the next tick (reset, attackable again, a second Baine); its 10 yd lookups left the scene stuck for
// good when Orno gave up away from his spot; it credited only the aggro invoker; Baine was attackable by the Alliance.
enum WarDance
{
    NPC_ORNO_GRIMTOTEM          = 36931,
    NPC_WAR_DANCE_BAINE         = 37058,
    NPC_GRIMTOTEM_AMBUSHER      = 37062,

    SPELL_BLOODY_STRIKE         = 77558,
    SPELL_WAR_HARNESS           = 69756,
    SPELL_BAINE_WAR_STOMP       = 69847,    // conditions: hits only 37062; spell_custom_attribute: sets nobody in combat

    // creature_text groups 10+ (broadcast_text ids)
    SAY_ORNO_ENOUGH             = 10,       // 36893
    SAY_ORNO_GET_HIM            = 11,       // 36896, shout
    SAY_ORNO_SHAME              = 12,       // 36899, laugh ("-laugh-" in the 2010 script)
    SAY_ORNO_NOT_OVER           = 13,       // 36917

    SAY_BAINE_SO_HAVE_I         = 10,       // 36894
    SAY_BAINE_COWARDS_POISON    = 11,       // 36900
    SAY_BAINE_WHAT_CHANCE       = 12,       // 36901
    SAY_BAINE_IT_IS_FOR_YOU     = 13,       // 36916
    SAY_BAINE_DONE_HERE         = 14,       // 42893
    SAY_BAINE_MEET_AGAIN        = 15,       // 42894

    POINT_BAINE_ARRIVE          = 1,
    POINT_BAINE_CHARGE          = 2,
    POINT_BAINE_STRIKE          = 3,
    POINT_BAINE_LEAVE           = 4,
    POINT_AMBUSHER_ENGAGE       = 1,

    // Orno
    EVENT_ORNO_BLOODY_STRIKE    = 1,
    EVENT_ORNO_SUMMON_BAINE,
    EVENT_ORNO_CHECK_BAINE,
    EVENT_ORNO_SCENE_TIMEOUT,

    // Baine
    EVENT_BAINE_ARRIVE_FALLBACK = 1,
    EVENT_BAINE_SO_HAVE_I,
    EVENT_BAINE_GET_HIM,
    EVENT_BAINE_SHAME,
    EVENT_BAINE_COWARDS_POISON,
    EVENT_BAINE_WHAT_CHANCE,
    EVENT_BAINE_KILL_AMBUSHERS,
    EVENT_BAINE_CHARGE,
    EVENT_BAINE_CHARGE_HIT,
    EVENT_BAINE_NOT_OVER,
    EVENT_BAINE_IT_IS_FOR_YOU,
    EVENT_BAINE_FINAL_BLOW,
    EVENT_BAINE_DONE_HERE,
    EVENT_BAINE_MEET_AGAIN,
    EVENT_BAINE_LEAVE
};

uint32 const WarDanceSceneFlags = UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC;

// The repack's arrival spot of Baine, on the path up from the pass 30 yd west of Orno's spawn (ours: no sniff of the scene)
Position const BaineEntryPoint = { -626.309f, 207.384f, 53.1094f, 5.6f };

// Orno: an ordinary elite (Bloody Strike, TDB 4.4.2 / 12.1.0 SAI 36931) until the threshold, then out of every fight, passive,
// IMMUNE_TO_PC | IMMUNE_TO_NPC and without regeneration until Baine kills him; one scene at a time (the state is his)
struct npc_orno_grimtotem : public ScriptedAI
{
    npc_orno_grimtotem(Creature* creature) : ScriptedAI(creature), summons(creature) { }

    void Reset() override
    {
        events.Reset();
        summons.DespawnAll();
        inScene = false;
        scenePending = false;
        baineGUID.Clear();
        me->RemoveFlag(UNIT_FIELD_FLAGS, WarDanceSceneFlags);
        me->SetReactState(REACT_AGGRESSIVE);
        me->setRegeneratingHealth(true);
        // Back 60 s after a death or the failsafe (ours): rank 1 would keep the corpse 300 s (Corpse.Decay.ELITE) on top of the
        // spawn's 60 s, i.e. 6 minutes per player. Corpse 30 s (Baine's closing lines take about 15 s) + 30 s
        me->SetCorpseDelay(30);
        me->SetRespawnDelay(30);
    }

    void EnterCombat(Unit* /*who*/) override
    {
        events.ScheduleEvent(EVENT_ORNO_BLOODY_STRIKE, urand(2000, 4500));
    }

    // Nothing but Baine's script ends him while he waits. A blow that kills him from above the threshold (a high-level player)
    // is an ordinary kill and credits the objective through the kill itself
    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        if (inScene || scenePending)
        {
            damage = 0;
            return;
        }

        if (damage < me->GetHealth() && me->HealthBelowPctDamaged(80, damage))
            scenePending = true;    // the fight is stopped in the next UpdateAI, not inside Unit::DealDamage
    }

    void AttackStart(Unit* who) override
    {
        if (!inScene && !scenePending)
            ScriptedAI::AttackStart(who);
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (!inScene && !scenePending)
            ScriptedAI::MoveInLineOfSight(who);
    }

    // During the scene Orno neither evades nor resets: he waits for Baine
    void EnterEvadeMode(EvadeReason why) override
    {
        if (inScene || scenePending)
            return;

        ScriptedAI::EnterEvadeMode(why);
    }

    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        summons.Despawn(summon);
    }

    void JustDied(Unit* /*killer*/) override
    {
        // Baine stays for his closing lines and leaves by himself
        events.Reset();
        inScene = false;
        scenePending = false;
    }

    void UpdateAI(uint32 diff) override
    {
        if (scenePending)
        {
            StartScene();
            return;
        }

        if (inScene)
        {
            UpdateScene(diff);
            return;
        }

        if (!UpdateVictim())
            return;

        events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = events.ExecuteEvent())
        {
            if (eventId == EVENT_ORNO_BLOODY_STRIKE)
            {
                DoCastVictim(SPELL_BLOODY_STRIKE);
                events.ScheduleEvent(EVENT_ORNO_BLOODY_STRIKE, urand(19000, 25000));
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    void StartScene()
    {
        scenePending = false;
        inScene = true;

        CreditAttackers();

        me->InterruptNonMeleeSpells(false);
        me->RemoveAllAuras();               // the players' dots and snares; Orno has no addon auras
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, WarDanceSceneFlags);
        me->setRegeneratingHealth(false);
        LeaveFight();

        Talk(SAY_ORNO_ENOUGH);

        events.Reset();
        events.ScheduleEvent(EVENT_ORNO_SUMMON_BAINE, 2500);
        events.ScheduleEvent(EVENT_ORNO_SCENE_TIMEOUT, 120000);
    }

    // Credit when Orno gives up (the 2010 script: Baine finishes him "for you"): every player on his threat list or tapping him,
    // and their group members at group reward distance (Player::RewardPlayerAndGroupAtEvent). A second call for a player already
    // credited does nothing (objective count 1)
    void CreditAttackers()
    {
        std::set<Player*> players;
        for (ThreatReference const* ref : me->GetThreatManager().GetUnsortedThreatList())
            if (Unit* victim = ref->GetVictim())
                if (Player* player = victim->GetCharmerOrOwnerPlayerOrPlayerItself())
                    players.insert(player);

        if (Player* tapper = me->GetLootRecipient())
            players.insert(tapper);

        for (Player* player : players)
            if (player->IsInMap(me))
                player->RewardPlayerAndGroupAtEvent(NPC_ORNO_GRIMTOTEM, me);
    }

    // Out of every fight with nothing that could pull him back: no threat, no combat, no engagement (UpdateVictim's #904 branch
    // needs an engaged creature with its chase generator on top) and no chase
    void LeaveFight()
    {
        me->GetThreatManager().ClearAllThreat();
        me->CombatStop(true);
        if (IsEngaged())
            EngagementOver();
        if (me->GetMotionMaster()->GetCurrentMovementGeneratorType() == CHASE_MOTION_TYPE)
        {
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MoveIdle();
            me->StopMoving();
        }
    }

    void UpdateScene(uint32 diff)
    {
        // A missile or a dot already on its way can still start a fight (Spell::DoAllEffectOnTarget -> CombatStart), and
        // entering combat drops IMMUNE_TO_PC (Unit::SetInCombatState): undo both at once
        if (me->IsInCombat() || me->GetVictim() || IsEngaged())
            LeaveFight();
        if ((me->GetUInt32Value(UNIT_FIELD_FLAGS) & WarDanceSceneFlags) != WarDanceSceneFlags)
            me->SetFlag(UNIT_FIELD_FLAGS, WarDanceSceneFlags);

        events.Update(diff);

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_ORNO_SUMMON_BAINE:
                {
                    // From the pass; if Orno gave up far from his spot, 20 yd from him on that side
                    Position pos = BaineEntryPoint;
                    if (me->GetExactDist2d(&BaineEntryPoint) > 50.0f)
                    {
                        float x, y, z;
                        me->GetNearPoint(me, x, y, z, 20.0f, me->GetAngle(&BaineEntryPoint));
                        pos.Relocate(x, y, z);
                    }
                    pos.SetOrientation(pos.GetAngle(me));
                    if (Creature* baine = me->SummonCreature(NPC_WAR_DANCE_BAINE, pos, TEMPSUMMON_TIMED_DESPAWN, 180s))
                        baineGUID = baine->GetGUID();
                    events.ScheduleEvent(EVENT_ORNO_CHECK_BAINE, 1000);
                    break;
                }
                case EVENT_ORNO_CHECK_BAINE:
                {
                    Creature* baine = ObjectAccessor::GetCreature(*me, baineGUID);
                    if (!baine || !baine->IsAlive())
                    {
                        Abort();
                        return;
                    }
                    events.ScheduleEvent(EVENT_ORNO_CHECK_BAINE, 1000);
                    break;
                }
                case EVENT_ORNO_SCENE_TIMEOUT:
                    Abort();
                    return;
                default:
                    break;
            }
        }
    }

    // Failsafe (ours): the scene could not finish. Orno goes away and comes back 60 s later at his spot, clean (Reset's delays)
    void Abort()
    {
        TC_LOG_DEBUG("scripts", "npc_orno_grimtotem: War Dance scene aborted (guid %u), despawning for a clean respawn", me->GetDBTableGUIDLow());
        events.Reset();
        summons.DespawnAll();
        inScene = false;
        me->DespawnOrUnsummon();
    }

    EventMap events;
    SummonList summons;
    ObjectGuid baineGUID;
    bool inScene = false;
    bool scenePending = false;
};

// The scene's Baine: summoned by Orno, never fights (the fights are emotes and scripted moves), red to the Alliance as his faction
// 1801 says but IMMUNE_TO_PC and IMMUNE_TO_NPC throughout (template unit_flags 768, which Unit::ClearInCombat restores, and
// re-applied every update), and he takes no damage. He runs the scene's timeline
struct npc_war_dance_baine : public ScriptedAI
{
    npc_war_dance_baine(Creature* creature) : ScriptedAI(creature), summons(creature) { }

    void Reset() override { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner->GetTypeId() != TYPEID_UNIT || summoner->GetEntry() != NPC_ORNO_GRIMTOTEM)
            return;

        ornoGUID = summoner->GetGUID();
        entryPoint = me->GetPosition();
        me->SetReactState(REACT_PASSIVE);
        KeepUntouchable();
        DoCastSelf(SPELL_WAR_HARNESS, true);

        float x, y, z;
        summoner->GetNearPoint(me, x, y, z, 8.0f, summoner->GetAngle(me));
        me->SetWalk(false);
        me->GetMotionMaster()->MovePoint(POINT_BAINE_ARRIVE, x, y, z);
        events.ScheduleEvent(EVENT_BAINE_ARRIVE_FALLBACK, 20000);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        damage = 0;
    }

    void JustSummoned(Creature* summon) override
    {
        summons.Summon(summon);
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        summons.Despawn(summon);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type != POINT_MOTION_TYPE)
            return;

        switch (pointId)
        {
            case POINT_BAINE_ARRIVE:
                if (!arrived)
                {
                    arrived = true;
                    events.CancelEvent(EVENT_BAINE_ARRIVE_FALLBACK);
                    events.ScheduleEvent(EVENT_BAINE_SO_HAVE_I, 0);
                }
                break;
            case POINT_BAINE_CHARGE:
                events.RescheduleEvent(EVENT_BAINE_CHARGE_HIT, 0);
                break;
            case POINT_BAINE_STRIKE:
                events.RescheduleEvent(EVENT_BAINE_FINAL_BLOW, 500);
                break;
            case POINT_BAINE_LEAVE:
                me->DespawnOrUnsummon();
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        KeepUntouchable();

        if (ornoGUID.IsEmpty())
            return;

        // Until the final blow every step needs a living Orno; after it, only Baine's own lines and his leaving are left
        Creature* orno = ObjectAccessor::GetCreature(*me, ornoGUID);
        if (!ornoKilled && (!orno || !orno->IsAlive()))
        {
            // Orno's failsafe despawned him (or he is gone some other way): the scene is over
            summons.DespawnAll();
            me->DespawnOrUnsummon();
            return;
        }

        events.Update(diff);

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_BAINE_ARRIVE_FALLBACK:
                {
                    // The run did not end (no path): put him in place
                    float x, y, z;
                    orno->GetNearPoint(me, x, y, z, 8.0f, orno->GetAngle(me));
                    me->GetMotionMaster()->Clear();
                    me->StopMoving();
                    me->NearTeleportTo(x, y, z, me->GetAngle(orno));
                    arrived = true;
                    events.ScheduleEvent(EVENT_BAINE_SO_HAVE_I, 500);
                    break;
                }
                case EVENT_BAINE_SO_HAVE_I:
                    me->SetFacingToObject(orno);
                    orno->SetFacingToObject(me);
                    Talk(SAY_BAINE_SO_HAVE_I);
                    events.ScheduleEvent(EVENT_BAINE_GET_HIM, 3000);
                    break;
                case EVENT_BAINE_GET_HIM:
                    orno->AI()->Talk(SAY_ORNO_GET_HIM);
                    SummonAmbusher(float(M_PI));                // 69827: the caster's back
                    SummonAmbusher(float(M_PI) * 1.25f);        // 69834: the caster's back right
                    events.ScheduleEvent(EVENT_BAINE_SHAME, 4000);
                    break;
                case EVENT_BAINE_SHAME:
                    orno->AI()->Talk(SAY_ORNO_SHAME);
                    events.ScheduleEvent(EVENT_BAINE_COWARDS_POISON, 4000);
                    break;
                case EVENT_BAINE_COWARDS_POISON:
                    Talk(SAY_BAINE_COWARDS_POISON);
                    events.ScheduleEvent(EVENT_BAINE_WHAT_CHANCE, 7000);
                    break;
                case EVENT_BAINE_WHAT_CHANCE:
                    Talk(SAY_BAINE_WHAT_CHANCE);
                    DoCastSelf(SPELL_BAINE_WAR_STOMP, true);
                    events.ScheduleEvent(EVENT_BAINE_KILL_AMBUSHERS, 1000);
                    break;
                case EVENT_BAINE_KILL_AMBUSHERS:
                {
                    // "Baine warstomps, killing any remaining Grimtotem Ambushers"
                    std::list<ObjectGuid> ambushers(summons.begin(), summons.end());
                    for (ObjectGuid const& guid : ambushers)
                        if (Creature* ambusher = ObjectAccessor::GetCreature(*me, guid))
                            if (ambusher->IsAlive())
                                me->Kill(ambusher);
                    events.ScheduleEvent(EVENT_BAINE_CHARGE, 1500);
                    break;
                }
                case EVENT_BAINE_CHARGE:
                {
                    float x, y, z;
                    orno->GetNearPoint(me, x, y, z, 0.5f, orno->GetAngle(me));
                    me->GetMotionMaster()->MoveCharge(x, y, z, SPEED_CHARGE, POINT_BAINE_CHARGE);
                    events.ScheduleEvent(EVENT_BAINE_CHARGE_HIT, 3000);     // if the charge never lands
                    break;
                }
                case EVENT_BAINE_CHARGE_HIT:
                    // "charges into Orno, knocking him back, depleting his health to 1"
                    if (chargeHit)
                        break;
                    chargeHit = true;
                    me->SetFacingToObject(orno);
                    me->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK1H);
                    orno->SetHealth(1);
                    orno->KnockbackFrom(me->GetPositionX(), me->GetPositionY(), 8.0f, 4.0f);
                    events.ScheduleEvent(EVENT_BAINE_NOT_OVER, 2500);
                    break;
                case EVENT_BAINE_NOT_OVER:
                    orno->AI()->Talk(SAY_ORNO_NOT_OVER);
                    events.ScheduleEvent(EVENT_BAINE_IT_IS_FOR_YOU, 3000);
                    break;
                case EVENT_BAINE_IT_IS_FOR_YOU:
                {
                    Talk(SAY_BAINE_IT_IS_FOR_YOU);
                    float x, y, z;
                    orno->GetNearPoint(me, x, y, z, 0.5f, orno->GetAngle(me));
                    me->SetWalk(true);
                    me->GetMotionMaster()->MovePoint(POINT_BAINE_STRIKE, x, y, z);
                    events.ScheduleEvent(EVENT_BAINE_FINAL_BLOW, 4000);     // if he never gets there
                    break;
                }
                case EVENT_BAINE_FINAL_BLOW:
                    if (ornoKilled)
                        break;
                    me->SetFacingToObject(orno);
                    me->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK1H);
                    ornoKilled = true;
                    me->Kill(orno);
                    events.ScheduleEvent(EVENT_BAINE_DONE_HERE, 4000);
                    break;
                case EVENT_BAINE_DONE_HERE:
                    Talk(SAY_BAINE_DONE_HERE);
                    events.ScheduleEvent(EVENT_BAINE_MEET_AGAIN, 6000);
                    break;
                case EVENT_BAINE_MEET_AGAIN:
                    Talk(SAY_BAINE_MEET_AGAIN);
                    events.ScheduleEvent(EVENT_BAINE_LEAVE, 5000);
                    break;
                case EVENT_BAINE_LEAVE:
                    me->SetWalk(true);
                    me->GetMotionMaster()->MovePoint(POINT_BAINE_LEAVE, entryPoint);
                    me->DespawnOrUnsummon(30000);   // gone on arrival (MovementInform); this only covers a walk that never ends
                    break;
                default:
                    break;
            }
        }
    }

private:
    void KeepUntouchable()
    {
        if ((me->GetUInt32Value(UNIT_FIELD_FLAGS) & WarDanceSceneFlags) != WarDanceSceneFlags)
            me->SetFlag(UNIT_FIELD_FLAGS, WarDanceSceneFlags);
        if (me->IsInCombat())
            me->CombatStop(true);
    }

    void SummonAmbusher(float relativeAngle)
    {
        Position pos = me->GetNearPosition(4.0f, relativeAngle);
        pos.SetOrientation(pos.GetAngle(me));
        me->SummonCreature(NPC_GRIMTOTEM_AMBUSHER, pos, TEMPSUMMON_TIMED_DESPAWN, 60s);
    }

    EventMap events;
    SummonList summons;
    ObjectGuid ornoGUID;
    Position entryPoint;
    bool arrived = false;
    bool chargeHit = false;
    bool ornoKilled = false;
};

// Grimtotem Ambusher: summoned behind Baine, it runs to him and swings at him (emotes; Baine is immune to NPCs and never in
// combat). Players may kill it for its loot (TCPP sniffed loot 37062); attacked, it fights back. It does not pull passers-by,
// leaves when Baine is gone and in any case despawns 60 s after the summon (corpse included), so none are left behind
struct npc_grimtotem_ambusher : public ScriptedAI
{
    npc_grimtotem_ambusher(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        swingTimer = urand(500, 1500);
        moving = false;
    }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner->GetTypeId() != TYPEID_UNIT || summoner->GetEntry() != NPC_WAR_DANCE_BAINE)
            return;

        baineGUID = summoner->GetGUID();
        me->SetReactState(REACT_DEFENSIVE);
        me->SetNoCallAssistance(true);
        MoveToBaine(summoner);
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (baineGUID.IsEmpty())
            ScriptedAI::MoveInLineOfSight(who);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_AMBUSHER_ENGAGE)
            moving = false;
    }

    void JustReachedHome() override
    {
        moving = false;
    }

    void UpdateAI(uint32 diff) override
    {
        if (UpdateVictim())
        {
            DoMeleeAttackIfReady();
            return;
        }

        if (baineGUID.IsEmpty() || me->IsInEvadeMode() || me->IsInCombat())
            return;

        Creature* baine = ObjectAccessor::GetCreature(*me, baineGUID);
        if (!baine || !baine->IsAlive())
        {
            me->DespawnOrUnsummon();
            return;
        }

        if (moving)
            return;

        if (!me->IsWithinDist(baine, 4.0f))
        {
            MoveToBaine(baine);
            return;
        }

        if (swingTimer <= diff)
        {
            me->SetFacingToObject(baine);
            me->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK1H);
            swingTimer = 2000;
        }
        else
            swingTimer -= diff;
    }

private:
    void MoveToBaine(Unit* baine)
    {
        float x, y, z;
        baine->GetNearPoint(me, x, y, z, 0.5f, baine->GetAngle(me));
        me->SetWalk(false);
        me->GetMotionMaster()->MovePoint(POINT_AMBUSHER_ENGAGE, x, y, z);
        moving = true;
    }

    ObjectGuid baineGUID;
    uint32 swingTimer = 1000;
    bool moving = false;
};

/*######
# Krang Stonehoof's sparring show (Bloodhoof Village)
######*/

// Krang Stonehoof calls Hulfnar Stonetotem and Thontek Rumblehoof out, they spar in front of the seated Novice Warriors until one
// is down to 15 % and surrenders, both bow, walk back to their spots and the novices sit down again. Sourced: TDB 4.4.2 and
// 12.1.0 smart_scripts 3063 / 10599 / 10600 / 10721 and their action lists 306300-306301, 1059900-1059904, 1060000-1060004 and
// 1072100-1072105 (texts, emotes, the sound, War Stomp every 8-20 s, Surrender / Accept Surrender, the walk-back points, every
// delay; the first show 5 s after Krang spawns or resets, then every 780-900 s). The TDB rows carry VerifiedBuild 0; the texts
// are 5.x broadcast texts (BroadcastText VerifiedBuild 18019).
// Ours (what the rows leave open, or what this core needs):
// - Faction 1606 (hostile to itself; to players it reacts as 104: Alliance-hostile, Horde-friendly) goes on both partners before
//   either attacks, and the template's IMMUNE_TO_NPC (as the TDB) is lifted for the fight only. Both come back the moment the
//   fight stops instead of after the walk back.
// - The partners never kill each other: the partner's damage stops at 15 % health, where the surrender starts.
// - War Stomp is skipped while an Alliance-hostile player stands within 10 yd, so the show never pulls a passer-by into a fight;
//   Krang praises only stomps that were cast.
// - Anything else joining in (a player hitting one of them, Krang pulled, a partner dying or evading, a fight still going 180 s
//   after it began) ends the show without its texts: the partners go home, or keep fighting whoever attacked them as any town
//   NPC would, and the novices sit down again.
namespace KrangSparring
{
    enum Npcs
    {
        NPC_KRANG_STONEHOOF     = 3063,
        NPC_HULFNAR_STONETOTEM  = 10599,
        NPC_THONTEK_RUMBLEHOOF  = 10600,
        NPC_NOVICE_WARRIOR      = 10721
    };

    enum Spells
    {
        SPELL_WAR_STOMP         = 16740,
        SPELL_SURRENDER         = 17648,    // dummy, no visual: the TDB's signal, cast for fidelity only
        SPELL_ACCEPT_SURRENDER  = 17649     // dummy, no visual
    };

    enum Texts
    {
        // Krang Stonehoof (TDB groups 0-8)
        SAY_KRANG_ADDRESS       = 10,
        SAY_KRANG_DEMONSTRATE   = 11,
        SAY_KRANG_COMMENCE      = 12,
        SAY_KRANG_STOMP         = 13,       // one of three War Stomp praises
        SAY_KRANG_ENOUGH        = 14,
        SAY_KRANG_WELL_DONE     = 15,
        SAY_KRANG_BOW_EACH      = 16,
        SAY_KRANG_BOW_ME        = 17,
        SAY_KRANG_SIT           = 18,
        // Hulfnar Stonetotem (TDB groups 0-1), Thontek Rumblehoof (TDB group 0)
        SAY_PARTNER_TAUNT_1     = 10,
        SAY_PARTNER_TAUNT_2     = 11
    };

    enum Misc
    {
        SOUND_THONTEK_ROAR      = 6278,

        ACTION_INTRO            = 1,        // TDB: Set Data 1 1 on the partners
        ACTION_TAUNT            = 2,        // TDB: Set Data 2 2 on the partners
        ACTION_START_FIGHT      = 3,
        ACTION_SURRENDERED_TO   = 4,        // the partner surrendered to me
        ACTION_SURRENDER_TAKEN  = 5,        // the partner accepted my surrender
        ACTION_ABORT            = 6,

        ACTION_KRANG_STOMPED    = 11,       // TDB: Set Data 1 1 on Krang
        ACTION_KRANG_FIGHT_OVER = 12,       // TDB: Set Data 2 2 on Krang
        ACTION_KRANG_ABORT      = 13,

        DATA_READY              = 1,
        DATA_IN_SHOW            = 2,

        POINT_STEP_OUT          = 1,
        POINT_WALK_BACK         = 2,

        FACTION_SPARRING        = 1606,

        GROUP_SHOW              = 1
    };

    enum KrangEvents
    {
        EVENT_SHOW_START        = 1,
        EVENT_CALL_PARTNERS,
        EVENT_SAY_DEMONSTRATE,
        EVENT_NOVICES_STAND,
        EVENT_PARTNERS_TAUNT,
        EVENT_SAY_COMMENCE,
        EVENT_NOVICES_CHEER,
        EVENT_CHEER_LOOP,
        EVENT_FIGHT_TIMEOUT,
        EVENT_SAY_WELL_DONE,
        EVENT_SAY_BOW_EACH,
        EVENT_SAY_BOW_ME,
        EVENT_KRANG_BOW,
        EVENT_SAY_SIT
    };

    enum PartnerEvents
    {
        EVENT_STEP_OUT          = 1,
        EVENT_FACE_KRANG,
        EVENT_BOW,
        EVENT_FACE_PARTNER,
        EVENT_TAUNT_1,
        EVENT_TAUNT_2,
        EVENT_POINT,
        EVENT_ROAR,
        EVENT_START_FIGHT,
        EVENT_WAR_STOMP,
        EVENT_PRAISE,
        EVENT_WALK_BACK,
        EVENT_FACE_HOME,
        EVENT_GO_HOME
    };

    enum PartnerState
    {
        STATE_IDLE,
        STATE_INTRO,
        STATE_FIGHT,
        STATE_OUTRO
    };

    // TDB 1059903 / 1060003 Move To Pos (point 1)
    Position const HulfnarWalkBack = { -2360.29f, -519.246f, -9.29993f, 0.0f };
    Position const ThontekWalkBack = { -2333.96f, -512.051f, -9.29993f, 0.0f };

    float const SEARCH_RANGE = 60.0f;

    void PrepareForFight(Creature* partner)
    {
        partner->SetFaction(FACTION_SPARRING);
        partner->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
    }

    // The template's faction and IMMUNE_TO_NPC (104 and set, as the TDB): an evade or a respawn keeps a changed faction here
    void RestoreTemplateState(Creature* partner)
    {
        CreatureTemplate const* cinfo = partner->GetCreatureTemplate();
        partner->SetFaction(cinfo->faction);
        if (cinfo->unit_flags & UNIT_FLAG_IMMUNE_TO_NPC)
            partner->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
        else
            partner->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
    }

    struct npc_krang_sparring_partner : public ScriptedAI
    {
        // Knockback immunity (the partner's War Stomp) comes from the template: flags_extra 0x00200000 NO_KNOCK_BACK, which this
        // core reads; the TDB's 0x40000000 IMMUNITY_KNOCKBACK is kept there but not read here
        npc_krang_sparring_partner(Creature* creature) : ScriptedAI(creature), state(STATE_IDLE), surrenderPending(false), intruded(false) { }

        void Reset() override
        {
            events.Reset();
            bool const wasInShow = state != STATE_IDLE;
            state = STATE_IDLE;
            surrenderPending = false;
            intruded = false;
            RestoreTemplateState(me);
            me->SetReactState(REACT_AGGRESSIVE);

            // An evade in the middle of the show (the partner out of reach, a leash): Krang ends it
            if (wasInShow)
                if (Creature* krang = GetKrang())
                    krang->AI()->DoAction(ACTION_KRANG_ABORT);
        }

        uint32 GetData(uint32 type) const override
        {
            if (type == DATA_READY)
                return state == STATE_IDLE && me->IsAlive() && !me->IsInCombat() && !me->IsInEvadeMode() ? 1 : 0;
            if (type == DATA_IN_SHOW)
                return state == STATE_INTRO || state == STATE_FIGHT ? 1 : 0;
            return 0;
        }

        void DoAction(int32 action) override
        {
            switch (action)
            {
                case ACTION_INTRO:
                    if (state != STATE_IDLE)
                        return;
                    state = STATE_INTRO;
                    partnerGUID.Clear();
                    if (Creature* partner = me->FindNearestCreature(IsHulfnar() ? NPC_THONTEK_RUMBLEHOOF : NPC_HULFNAR_STONETOTEM, SEARCH_RANGE))
                        partnerGUID = partner->GetGUID();
                    // TDB 1059900 / 1060000: (stand up,) +2 s walk 3 yd forward, +2 s face Krang, +2 s bow
                    events.ScheduleEvent(EVENT_STEP_OUT, 2000);
                    events.ScheduleEvent(EVENT_FACE_KRANG, 4000);
                    events.ScheduleEvent(EVENT_BOW, 6000);
                    break;
                case ACTION_TAUNT:
                    if (state != STATE_INTRO)
                        return;
                    // TDB 1059901 (Hulfnar): face Thontek, +1 s "Start running!", +7 s "Bring it on!", +5 s roar, +3 s fight.
                    // TDB 1060001 (Thontek): +1 s face Hulfnar, +2 s "Do not push me...", +2 s point, +8 s sound and roar,
                    // +3 s fight
                    if (IsHulfnar())
                    {
                        events.ScheduleEvent(EVENT_FACE_PARTNER, 0);
                        events.ScheduleEvent(EVENT_TAUNT_1, 1000);
                        events.ScheduleEvent(EVENT_TAUNT_2, 8000);
                    }
                    else
                    {
                        events.ScheduleEvent(EVENT_FACE_PARTNER, 1000);
                        events.ScheduleEvent(EVENT_TAUNT_1, 3000);
                        events.ScheduleEvent(EVENT_POINT, 5000);
                    }
                    events.ScheduleEvent(EVENT_ROAR, 13000);
                    events.ScheduleEvent(EVENT_START_FIGHT, 16000);
                    break;
                case ACTION_START_FIGHT:
                    if (state == STATE_INTRO)
                        StartFight();
                    break;
                case ACTION_SURRENDERED_TO:
                    // TDB 10599/10600 ids 4-7, on Surrender: passive, stop attacking, Accept Surrender on the loser, outro
                    if (state != STATE_FIGHT)
                        return;
                    if (Creature* partner = GetPartner())
                        DoCast(partner, SPELL_ACCEPT_SURRENDER, true);
                    StopFight();
                    if (Creature* partner = GetPartner())
                        partner->AI()->DoAction(ACTION_SURRENDER_TAKEN);
                    break;
                case ACTION_SURRENDER_TAKEN:
                    // TDB ids 8-11, on Accept Surrender: passive, stop attacking, Set Data 2 2 on Krang, outro
                    if (state != STATE_FIGHT)
                        return;
                    StopFight();
                    if (Creature* krang = GetKrang())
                        krang->AI()->DoAction(ACTION_KRANG_FIGHT_OVER);
                    break;
                case ACTION_ABORT:
                {
                    if (state == STATE_IDLE)
                        return;
                    state = STATE_IDLE;
                    events.Reset();
                    surrenderPending = false;
                    intruded = false;
                    RestoreTemplateState(me);
                    me->SetReactState(REACT_AGGRESSIVE);
                    if (Creature* partner = GetPartner())
                    {
                        me->GetThreatManager().ClearThreat(partner);
                        if (me->GetVictim() == partner)
                            me->AttackStop();
                    }
                    // In a fight with somebody else (a player who joined in): carry on as any town NPC (the next UpdateVictim
                    // picks him from the threat list); otherwise go home
                    if (!me->IsInCombat() || me->GetThreatManager().IsThreatListEmpty(true))
                        EnterEvadeMode();
                    break;
                }
                default:
                    break;
            }
        }

        void DamageTaken(Unit* attacker, uint32& damage) override
        {
            if (state == STATE_IDLE || !attacker || attacker == me)
                return;

            if (attacker->GetGUID() != partnerGUID)
            {
                intruded = true;
                return;
            }

            if (state != STATE_FIGHT)
            {
                damage = 0;
                return;
            }

            // TDB id 3 (phase 1, once): health below 15 % -> Surrender on the partner. Ours: the partner's damage stops at 15 %
            uint32 const floor = me->CountPctFromMaxHealth(15);
            if (me->GetHealth() <= floor + damage)
            {
                damage = me->GetHealth() > floor ? me->GetHealth() - floor : 0;
                surrenderPending = true;
            }
        }

        void MovementInform(uint32 type, uint32 id) override
        {
            if (type != POINT_MOTION_TYPE || id != POINT_WALK_BACK || state != STATE_OUTRO)
                return;

            // TDB 1059904 / 1060004: +1 s face the spawn's facing, +3 s run, faction 104, aggressive, evade (to the spawn point)
            events.ScheduleEvent(EVENT_FACE_HOME, 1000);
            events.ScheduleEvent(EVENT_GO_HOME, 4000);
        }

        void JustDied(Unit* /*killer*/) override
        {
            if (state == STATE_IDLE)
                return;
            state = STATE_IDLE;
            events.Reset();
            if (Creature* krang = GetKrang())
                krang->AI()->DoAction(ACTION_KRANG_ABORT);
        }

        void UpdateAI(uint32 diff) override
        {
            if (state == STATE_FIGHT)
            {
                if (!UpdateVictim())
                    return;     // an evade runs Reset, which has Krang end the show; a lost fight ends by Krang's timeout

                if (intruded || me->GetVictim()->GetGUID() != partnerGUID)
                {
                    AbortShow();
                    return;
                }

                if (surrenderPending)
                {
                    surrenderPending = false;
                    if (Creature* partner = GetPartner())
                    {
                        DoCast(partner, SPELL_SURRENDER, true);
                        partner->AI()->DoAction(ACTION_SURRENDERED_TO);
                    }
                    if (state == STATE_FIGHT)   // nobody took the surrender
                        AbortShow();
                    return;
                }
            }
            else if (UpdateVictim())
            {
                // A fight outside the sparring (an Alliance player): the show ends, the fight goes on as for any town NPC
                if (state != STATE_IDLE)
                {
                    AbortShow();
                    return;
                }
                DoMeleeAttackIfReady();
                return;
            }
            else if (state != STATE_IDLE && intruded)
            {
                AbortShow();
                return;
            }

            if (state == STATE_IDLE)
                return;

            events.Update(diff);

            while (uint32 eventId = events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_STEP_OUT:
                    {
                        float const o = me->GetOrientation();
                        me->SetWalk(true);
                        me->GetMotionMaster()->MovePoint(POINT_STEP_OUT, me->GetPositionX() + 3.0f * std::cos(o),
                            me->GetPositionY() + 3.0f * std::sin(o), me->GetPositionZ());
                        break;
                    }
                    case EVENT_FACE_KRANG:
                        if (Creature* krang = GetKrang())
                            me->SetFacingToObject(krang);
                        break;
                    case EVENT_BOW:
                        me->HandleEmoteCommand(EMOTE_ONESHOT_BOW);
                        break;
                    case EVENT_FACE_PARTNER:
                        if (Creature* partner = GetPartner())
                            me->SetFacingToObject(partner);
                        break;
                    case EVENT_TAUNT_1:
                        Talk(SAY_PARTNER_TAUNT_1);
                        break;
                    case EVENT_TAUNT_2:
                        Talk(SAY_PARTNER_TAUNT_2);
                        break;
                    case EVENT_POINT:
                        me->HandleEmoteCommand(EMOTE_ONESHOT_POINT);
                        break;
                    case EVENT_ROAR:
                        if (!IsHulfnar())
                            me->PlayDirectSound(SOUND_THONTEK_ROAR);
                        me->HandleEmoteCommand(EMOTE_ONESHOT_ROAR);
                        break;
                    case EVENT_START_FIGHT:
                        StartFight();
                        if (state != STATE_FIGHT)
                            return;
                        break;
                    case EVENT_WAR_STOMP:
                        if (!HostilePlayerNear())
                        {
                            DoCast(me, SPELL_WAR_STOMP);
                            events.ScheduleEvent(EVENT_PRAISE, 1000);
                        }
                        events.ScheduleEvent(EVENT_WAR_STOMP, urand(8000, 20000));
                        break;
                    case EVENT_PRAISE:
                        if (Creature* krang = GetKrang())
                            krang->AI()->DoAction(ACTION_KRANG_STOMPED);
                        break;
                    case EVENT_WALK_BACK:
                        me->SetWalk(true);
                        me->GetMotionMaster()->MovePoint(POINT_WALK_BACK, IsHulfnar() ? HulfnarWalkBack : ThontekWalkBack);
                        // Ours: should the walk never arrive, go home anyway (the evade's Reset drops this when it does)
                        events.ScheduleEvent(EVENT_GO_HOME, 30000);
                        break;
                    case EVENT_FACE_HOME:
                        me->SetFacingTo(me->GetHomePosition().GetOrientation());
                        break;
                    case EVENT_GO_HOME:
                        state = STATE_IDLE;
                        me->SetWalk(false);
                        EnterEvadeMode();
                        return;
                    default:
                        break;
                }
            }

            if (state == STATE_FIGHT)
                DoMeleeAttackIfReady();
        }

    private:
        bool IsHulfnar() const { return me->GetEntry() == NPC_HULFNAR_STONETOTEM; }

        Creature* GetPartner() const { return partnerGUID.IsEmpty() ? nullptr : ObjectAccessor::GetCreature(*me, partnerGUID); }

        Creature* GetKrang() const { return me->FindNearestCreature(NPC_KRANG_STONEHOOF, SEARCH_RANGE); }

        // A player, or a pet / guardian / totem / vehicle a player controls, hostile to me within 10 yd (War Stomp: 5 yd)
        bool HostilePlayerNear() const
        {
            std::list<Unit*> units;
            Trinity::AnyUnitInObjectRangeCheck check(me, 10.0f);
            Trinity::UnitListSearcher<Trinity::AnyUnitInObjectRangeCheck> searcher(me, units, check);
            me->VisitNearbyObject(10.0f, searcher);
            for (Unit* unit : units)
            {
                if (unit == me || !unit->IsControlledByPlayer() || !me->IsHostileTo(unit))
                    continue;
                if (Player* player = unit->ToPlayer())
                    if (player->IsGameMaster())
                        continue;
                return true;
            }
            return false;
        }

        // Both partners take faction 1606 before either attacks; the partner is started from here as well, so neither sees the
        // other's first swing while still in the intro
        void StartFight()
        {
            Creature* partner = GetPartner();
            // The partner must still be in the show (he takes 1606 here, and only the show's states cap his damage)
            if (!partner || !partner->IsAlive() || partner->IsInEvadeMode() || !partner->AI()->GetData(DATA_IN_SHOW))
            {
                AbortShow();
                return;
            }

            PrepareForFight(me);
            PrepareForFight(partner);
            state = STATE_FIGHT;
            events.Reset();
            events.ScheduleEvent(EVENT_WAR_STOMP, urand(8000, 20000));
            me->SetWalk(false);
            partner->AI()->DoAction(ACTION_START_FIGHT);
            AttackStart(partner);
        }

        void AbortShow()
        {
            if (Creature* krang = GetKrang())
                krang->AI()->DoAction(ACTION_KRANG_ABORT);
            if (state != STATE_IDLE)        // no Krang in range, or his show had ended already
                DoAction(ACTION_ABORT);
        }

        // The fight stops without an evade (that would run them home at once): out of combat, faction 104 and IMMUNE_TO_NPC back,
        // passive for the bows and the walk back (TDB: Set ReactState Passive, Stop Attack), then the outro
        void StopFight()
        {
            events.Reset();
            surrenderPending = false;
            me->AttackStop();
            me->CastStop();
            me->GetThreatManager().ClearAllThreat();
            me->GetThreatManager().RemoveMeFromThreatLists();
            me->CombatStop(true);
            EngagementOver();
            RestoreTemplateState(me);
            me->SetReactState(REACT_PASSIVE);
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MoveIdle();
            me->StopMoving();
            state = STATE_OUTRO;

            // TDB 1059903 (Hulfnar): +5 s bow, +3 s face Krang, +1 s bow, +4 s walk back.
            // TDB 1060003 (Thontek): +2 s bow, +3 s face Krang, +3 s bow, +3 s walk back
            if (IsHulfnar())
            {
                events.ScheduleEvent(EVENT_BOW, 5000);
                events.ScheduleEvent(EVENT_FACE_KRANG, 8000);
                events.ScheduleEvent(EVENT_BOW, 9000);
                events.ScheduleEvent(EVENT_WALK_BACK, 13000);
            }
            else
            {
                events.ScheduleEvent(EVENT_BOW, 2000);
                events.ScheduleEvent(EVENT_FACE_KRANG, 5000);
                events.ScheduleEvent(EVENT_BOW, 8000);
                events.ScheduleEvent(EVENT_WALK_BACK, 11000);
            }
        }

        EventMap events;
        ObjectGuid partnerGUID;
        PartnerState state;
        bool surrenderPending;
        bool intruded;
    };

    struct npc_krang_stonehoof : public ScriptedAI
    {
        npc_krang_stonehoof(Creature* creature) : ScriptedAI(creature), showRunning(false), outro(false) { }

        void Reset() override
        {
            if (showRunning)
                EndShow(true);
            events.Reset();
            // TDB 3063 id 0: out of combat, first after 5 s, then every 780-900 s
            events.ScheduleEvent(EVENT_SHOW_START, 5000);
        }

        void EnterCombat(Unit* /*who*/) override
        {
            if (showRunning)
                EndShow(true);
        }

        void JustDied(Unit* /*killer*/) override
        {
            if (showRunning)
                EndShow(true);
        }

        void DoAction(int32 action) override
        {
            switch (action)
            {
                case ACTION_KRANG_STOMPED:
                    // TDB 3063 id 2: Set Data 1 1 -> Say Line 3 (one of three praises)
                    if (showRunning && !outro)
                        Talk(SAY_KRANG_STOMP);
                    break;
                case ACTION_KRANG_FIGHT_OVER:
                    if (!showRunning || outro)
                        return;
                    // TDB 306301: phase 0, "Ish nu! That's enough!", +3 s "Well Done!", +2 s "Good, good. Now bow to each
                    // other." and the novices sit, +2 s "Now bow to me.", +2 s bow, +4 s "Good job you two. Now go have a seat."
                    outro = true;
                    pendingCheers.clear();
                    events.CancelEventGroup(GROUP_SHOW);
                    Talk(SAY_KRANG_ENOUGH);
                    events.ScheduleEvent(EVENT_SAY_WELL_DONE, 3000, GROUP_SHOW);
                    events.ScheduleEvent(EVENT_SAY_BOW_EACH, 5000, GROUP_SHOW);
                    events.ScheduleEvent(EVENT_SAY_BOW_ME, 7000, GROUP_SHOW);
                    events.ScheduleEvent(EVENT_KRANG_BOW, 9000, GROUP_SHOW);
                    events.ScheduleEvent(EVENT_SAY_SIT, 13000, GROUP_SHOW);
                    break;
                case ACTION_KRANG_ABORT:
                    if (showRunning)
                        EndShow(true);
                    break;
                default:
                    break;
            }
        }

        void UpdateAI(uint32 diff) override
        {
            if (UpdateVictim())
            {
                DoMeleeAttackIfReady();
                return;
            }

            UpdateCheers(diff);
            events.Update(diff);

            while (uint32 eventId = events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_SHOW_START:
                        // Ours: a partner dead, fighting, on his way home or not loaded yet -> try again in 30 s
                        events.ScheduleEvent(EVENT_SHOW_START, StartShow() ? urand(780000, 900000) : 30000);
                        break;
                    case EVENT_CALL_PARTNERS:
                        ForPartners(ACTION_INTRO);
                        break;
                    case EVENT_SAY_DEMONSTRATE:
                        Talk(SAY_KRANG_DEMONSTRATE);
                        break;
                    case EVENT_NOVICES_STAND:
                        ForNovices([](Creature* novice) { novice->SetStandState(UNIT_STAND_STATE_STAND); });
                        break;
                    case EVENT_PARTNERS_TAUNT:
                        ForPartners(ACTION_TAUNT);
                        break;
                    case EVENT_SAY_COMMENCE:
                        Talk(SAY_KRANG_COMMENCE);
                        break;
                    case EVENT_NOVICES_CHEER:
                        ForNovices([](Creature* novice) { novice->HandleEmoteCommand(EMOTE_ONESHOT_CHEER); });
                        break;
                    case EVENT_CHEER_LOOP:
                        // TDB 3063 id 1 (phase 1, every 8 s): Set Data 3 3 on the novices -> each cheers after 0, 1.5, 3, 4.5
                        // or 6 s (random action list 1072100-1072104)
                        ForNovices([this](Creature* novice) { pendingCheers.emplace_back(novice->GetGUID(), urand(0, 4) * 1500); });
                        events.ScheduleEvent(EVENT_CHEER_LOOP, 8000, GROUP_SHOW);
                        break;
                    case EVENT_FIGHT_TIMEOUT:
                        EndShow(true);
                        break;
                    case EVENT_SAY_WELL_DONE:
                        Talk(SAY_KRANG_WELL_DONE);
                        break;
                    case EVENT_SAY_BOW_EACH:
                        Talk(SAY_KRANG_BOW_EACH);
                        ForNovices([](Creature* novice) { novice->SetStandState(UNIT_STAND_STATE_SIT); });
                        break;
                    case EVENT_SAY_BOW_ME:
                        Talk(SAY_KRANG_BOW_ME);
                        break;
                    case EVENT_KRANG_BOW:
                        me->HandleEmoteCommand(EMOTE_ONESHOT_BOW);
                        break;
                    case EVENT_SAY_SIT:
                        Talk(SAY_KRANG_SIT);
                        EndShow(false);
                        break;
                    default:
                        break;
                }
            }
        }

    private:
        bool StartShow()
        {
            if (showRunning || me->IsInCombat())
                return false;

            Creature* hulfnar = me->FindNearestCreature(NPC_HULFNAR_STONETOTEM, SEARCH_RANGE);
            Creature* thontek = me->FindNearestCreature(NPC_THONTEK_RUMBLEHOOF, SEARCH_RANGE);
            if (!hulfnar || !thontek || !hulfnar->AI()->GetData(DATA_READY) || !thontek->AI()->GetData(DATA_READY))
                return false;

            showRunning = true;
            outro = false;
            hulfnarGUID = hulfnar->GetGUID();
            thontekGUID = thontek->GetGUID();

            // TDB 306300: "Hulfnar! Thontek! Stand and address me.", +3 s the partners step out, +7 s "I want you both to
            // demonstrate...", +2 s the novices stand, +4 s the partners taunt (and attack 16 s later), +10 s "Enough talk you
            // two! Commence fighting!", +10 s the novices cheer, +8 s phase 1 (cheering every 8 s)
            Talk(SAY_KRANG_ADDRESS);
            events.ScheduleEvent(EVENT_CALL_PARTNERS, 3000, GROUP_SHOW);
            events.ScheduleEvent(EVENT_SAY_DEMONSTRATE, 10000, GROUP_SHOW);
            events.ScheduleEvent(EVENT_NOVICES_STAND, 12000, GROUP_SHOW);
            events.ScheduleEvent(EVENT_PARTNERS_TAUNT, 16000, GROUP_SHOW);
            events.ScheduleEvent(EVENT_SAY_COMMENCE, 26000, GROUP_SHOW);
            events.ScheduleEvent(EVENT_NOVICES_CHEER, 36000, GROUP_SHOW);
            events.ScheduleEvent(EVENT_CHEER_LOOP, 44000, GROUP_SHOW);
            events.ScheduleEvent(EVENT_FIGHT_TIMEOUT, 32000 + 180000, GROUP_SHOW);
            return true;
        }

        // Aborted: no more texts, the partners go home (or keep fighting a player), the novices sit down
        void EndShow(bool aborted)
        {
            showRunning = false;
            outro = false;
            pendingCheers.clear();
            events.CancelEventGroup(GROUP_SHOW);
            if (!aborted)
                return;

            ForPartners(ACTION_ABORT);
            ForNovices([](Creature* novice) { novice->SetStandState(UNIT_STAND_STATE_SIT); });
        }

        void ForPartners(int32 action)
        {
            for (ObjectGuid const guid : { hulfnarGUID, thontekGUID })
                if (Creature* partner = guid.IsEmpty() ? nullptr : ObjectAccessor::GetCreature(*me, guid))
                    if (partner->IsAlive())
                        partner->AI()->DoAction(action);
        }

        template <typename F>
        void ForNovices(F f)
        {
            std::list<Creature*> novices;
            me->GetCreatureListWithEntryInGrid(novices, NPC_NOVICE_WARRIOR, 40.0f);
            for (Creature* novice : novices)
                if (novice->IsAlive() && !novice->IsInCombat() && !novice->IsInEvadeMode())
                    f(novice);
        }

        void UpdateCheers(uint32 diff)
        {
            for (auto itr = pendingCheers.begin(); itr != pendingCheers.end();)
            {
                if (itr->second > diff)
                {
                    itr->second -= diff;
                    ++itr;
                    continue;
                }
                if (Creature* novice = ObjectAccessor::GetCreature(*me, itr->first))
                    if (novice->IsAlive() && !novice->IsInCombat())
                        novice->HandleEmoteCommand(EMOTE_ONESHOT_CHEER);
                itr = pendingCheers.erase(itr);
            }
        }

        EventMap events;
        ObjectGuid hulfnarGUID;
        ObjectGuid thontekGUID;
        std::list<std::pair<ObjectGuid, uint32>> pendingCheers;
        bool showRunning;
        bool outro;
    };
}

void AddSC_mulgore()
{
    new npc_kyle_frenzied();
    new spell_script<spell_mulgore_lunch_for_kyle>("spell_mulgore_lunch_for_kyle");
    new creature_script<npc_fledgling_brave>("npc_fledgling_brave");
    new creature_script<npc_bristleback_invader>("npc_bristleback_invader");
    new spell_script<spell_mulgore_funeral_offering>("spell_mulgore_funeral_offering");
    new player_mulgore_rite_of_the_winds();
    new creature_script<npc_agitated_earth_spirit>("npc_agitated_earth_spirit");
    new creature_script<npc_orno_grimtotem>("npc_orno_grimtotem");
    new creature_script<npc_war_dance_baine>("npc_war_dance_baine");
    new creature_script<npc_grimtotem_ambusher>("npc_grimtotem_ambusher");
    new creature_script<KrangSparring::npc_krang_stonehoof>("npc_krang_stonehoof");
    new creature_script<KrangSparring::npc_krang_sparring_partner>("npc_krang_sparring_partner");
}

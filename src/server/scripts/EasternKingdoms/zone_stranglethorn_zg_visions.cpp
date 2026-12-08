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
SDName: Northern Stranglethorn, the Zul'Gurub visions
SDComment: Quest support: 26359 / 26773 See Raptor, 26362 / 26775 Be Raptor
SDCategory: Stranglethorn Vale
EndScriptData */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "CombatAI.h"
#include "ObjectAccessor.h"
#include "ObjectMgr.h"
#include "Player.h"
#include "SpellScript.h"
#include "SpellAuras.h"
#include "SpellInfo.h"
#include "SpellMgr.h"
#include "CreatureTextMgr.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "MotionMaster.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "WorldSession.h"
#include "DBCStores.h"
#include <functional>

/*######
## The two visions of old Zul'Gurub (internal notes A2.md, plan S5)
##
## Both take place in the walled "old Zul'Gurub" on map 0 (area 19) south of the level-85 dungeon portal. Their actors stand there
## in their own phases (Phase.dbc): 234 "Zul'Gurub Mind Vision" (granted by 79821) for See Raptor's scenery, 235 "Zul'Gurub Mind
## Control" (79975) for Be Raptor's trolls, raptors, objects and the Shade. Both auras are DONT_SAVE.
##
## Common rules (E-COMMON):
##  - the phase aura goes on the player FIRST, then the hatchling is summoned (a summon copies its summoner's phases; a phase aura
##    on a creature sets only a mask), and the hatchling is then set to the vision's phase only, so the open world neither sees it
##    nor fights it;
##  - every end goes through EndVision: the player is let off the vehicle (a vehicle minion despawns with that) and, 300 ms later
##    (a teleport in the same tick as the exit leaves the client in the vehicle view), Teleport Out (82404 -> 82401 Horde / 82399
##    Alliance: back to the priestess, both phase auras removed) - only for a living player still in Northern Stranglethorn and not
##    being teleported elsewhere; the auras go in every case;
##  - a player logging in inside the walls with one of the vision quests in the log is moved out (3 s after the login).
######*/

enum ZgVisions
{
    QUEST_SEE_RAPTOR_H                  = 26359,
    QUEST_SEE_RAPTOR_A                  = 26773,
    QUEST_BE_RAPTOR_H                   = 26362,
    QUEST_BE_RAPTOR_A                   = 26775,

    MAP_EASTERN_KINGDOMS                = 0,
    ZONE_NORTHERN_STRANGLETHORN         = 33,

    PHASE_ZG_MIND_VISION                = 234,
    PHASE_ZG_MIND_CONTROL               = 235,

    SPELL_ZG_MIND_VISION                = 79821,    // aura 261, phase 234
    SPELL_ZG_MIND_CONTROL               = 79975,    // aura 261, phase 235
    SPELL_SEE_RAPTOR_TELEPORT_IN        = 79845,    // only its spell_target_position is used
    SPELL_SEE_RAPTOR_SUMMON_RAPTOR      = 79834,    // SUMMON 42840, SummonProperties 161 (vehicle)
    SPELL_TELEPORT_OUT_MASTER           = 82404,    // dummy: eff0 bp 82401 (Horde), eff1 bp 82399 (Alliance)
    SPELL_TELEPORT_OUT_A                = 82399,
    SPELL_TELEPORT_OUT_H                = 82401,

    SUMMON_PROP_SEE_RAPTOR              = 161,

    NPC_SEE_RAPTOR_HATCHLING            = 42840,    // vehicle 926: one hidden seat, no control
    NPC_SEE_RAPTOR_MANDOKIR             = 42842,
    NPC_BE_RAPTOR_HATCHLING_1           = 42870,    // vehicle 928: seat 0 controls, seat 2 shows the rider
    NPC_BE_RAPTOR_HATCHLING_2           = 42930,
    NPC_BE_RAPTOR_HATCHLING_3           = 42931,
    NPC_BE_RAPTOR_HATCHLING_4           = 42932,

    // See Raptor: Mandokir's lines (creature_text 42842, personal)
    SAY_SR_WELCOME                      = 0,        // 42745
    SAY_SR_HOME                         = 1,        // 42746
    SAY_SR_PLENTY_OTHERS                = 2,        // 42747
    SAY_SR_HERE_WE_ARE                  = 3,        // 42748

    ACTION_SR_ROUTE_DONE                = 1,
    DATA_SR_PLAYER                      = 1,

    EVENT_SR_WAIT_FOR_RIDER             = 1,
    EVENT_SR_BEGIN                      = 2,
    EVENT_SR_FOLLOW                     = 3,
    EVENT_SR_CHECK                      = 4,

    EVENT_SRM_WELCOME                   = 1,
    EVENT_SRM_WALK                      = 2,
    EVENT_SRM_ROUTE_DONE                = 3,
};

// The walled old Zul'Gurub (dossier E-COMMON box)
static bool InVisionBox(WorldObject const* obj)
{
    return obj->GetMapId() == MAP_EASTERN_KINGDOMS
        && obj->GetPositionX() >= -12450.0f && obj->GetPositionX() <= -11650.0f
        && obj->GetPositionY() >= -2050.0f && obj->GetPositionY() <= -1150.0f;
}

// Where the visions run: the walls south of the Shade's landing (the gate and the dungeon portal, y > -1255, are left out: a
// level-85 parked at the portal with an unturned vision quest is not moved)
static bool InVisionArea(WorldObject const* obj)
{
    return InVisionBox(obj) && obj->GetPositionY() < -1255.0f;
}

static bool HoldsVisionQuest(Player* player)
{
    // Complete counts too: a crash between the credit and the teleport out leaves a complete quest inside the walls
    for (uint32 quest : { QUEST_SEE_RAPTOR_H, QUEST_SEE_RAPTOR_A, QUEST_BE_RAPTOR_H, QUEST_BE_RAPTOR_A })
        if (player->GetQuestStatus(quest) == QUEST_STATUS_INCOMPLETE || player->GetQuestStatus(quest) == QUEST_STATUS_COMPLETE)
            return true;
    return false;
}

static bool IsVisionVehicleEntry(uint32 entry)
{
    switch (entry)
    {
        case NPC_SEE_RAPTOR_HATCHLING:
        case NPC_BE_RAPTOR_HATCHLING_1:
        case NPC_BE_RAPTOR_HATCHLING_2:
        case NPC_BE_RAPTOR_HATCHLING_3:
        case NPC_BE_RAPTOR_HATCHLING_4:
            return true;
        default:
            return false;
    }
}

static Creature* GetVisionVehicle(Player* player)
{
    if (Creature* base = player->GetVehicleCreatureBase())
        if (IsVisionVehicleEntry(base->GetEntry()))
            return base;
    return nullptr;
}

static void StripVisionAuras(Player* player)
{
    player->RemoveAurasDueToSpell(SPELL_ZG_MIND_VISION);
    player->RemoveAurasDueToSpell(SPELL_ZG_MIND_CONTROL);
}

// A spell_target_position row (the DB is the one place the points live: the user can move them without a rebuild)
static bool SpellDest(uint32 spellId, Position& pos)
{
    SpellTargetPosition const* st = sSpellMgr->GetSpellTargetPosition(spellId, EFFECT_0);
    if (!st || st->target_mapId != MAP_EASTERN_KINGDOMS)
    {
        TC_LOG_ERROR("scripts", "zone_stranglethorn_zg_visions: spell_target_position %u is missing", spellId);
        return false;
    }
    pos.Relocate(st->target_X, st->target_Y, st->target_Z, st->target_Orientation);
    return true;
}

static void TeleportOutNow(Player* player)
{
    // Anywhere in Northern Stranglethorn (a hatchling run out of the walls ends there too); not a player teleported elsewhere
    if (player->IsAlive() && !player->GetVehicle() && !player->IsBeingTeleported() && player->GetMapId() == MAP_EASTERN_KINGDOMS
        && player->GetZoneId() == ZONE_NORTHERN_STRANGLETHORN)
        player->CastSpell(player, SPELL_TELEPORT_OUT_MASTER, true);
    StripVisionAuras(player);
}

// Every end of a vision: off the vehicle now, back to the priestess 300 ms later (see the header)
static void EndVision(Player* player)
{
    if (!player || !player->IsInWorld())
        return;

    if (GetVisionVehicle(player))
        player->ExitVehicle();

    if (player->GetSession()->PlayerLogout())
    {
        StripVisionAuras(player);
        return;
    }

    player->m_Events.AddLambdaEventAtOffset([player]()
    {
        if (!player->IsInWorld() || player->GetSession()->PlayerLogout())
            return;
        // A vehicle of ours again (a new hatchling after a capture): that run goes on
        if (GetVisionVehicle(player))
            return;
        TeleportOutNow(player);
    }, 300);
}

// Runs fn once the player has arrived at dest after a near teleport (polls every 250 ms, gives up after 5 s and ends the vision)
static void WhenArrived(Player* player, Position const& dest, std::function<void(Player*)> fn, uint8 tries = 0)
{
    player->m_Events.AddLambdaEventAtOffset([player, dest, fn, tries]()
    {
        if (!player->IsInWorld() || player->GetSession()->PlayerLogout())
            return;

        if (player->IsBeingTeleported() || player->GetExactDist(&dest) > 10.0f)
        {
            if (tries < 20)
                WhenArrived(player, dest, fn, tries + 1);
            else
                TeleportOutNow(player);
            return;
        }

        fn(player);
    }, 250);
}

// The summon effect of a vehicle summon spell, done here: Map::SummonCreature with the spell's SummonProperties (category vehicle:
// the hatchling is the player's minion, so getting off or logging out despawns it), the player's faction, and the hard-coded ride
static Creature* SummonVisionVehicle(Player* player, uint32 entry, Position const& pos, uint32 propertiesId, uint32 spellId, bool personal)
{
    SummonPropertiesEntry const* properties = sSummonPropertiesStore.LookupEntry(propertiesId);
    if (!properties)
        return nullptr;

    TempSummon* summon = player->GetMap()->SummonCreature(entry, pos, properties, Milliseconds(0), player, spellId, 0,
        personal ? player->GetGUID() : ObjectGuid::Empty);
    if (!summon || !summon->IsVehicle())
    {
        if (summon)
            summon->DespawnOrUnsummon();
        return nullptr;
    }

    summon->SetFaction(player->GetFaction());
    player->CastSpell(summon, VEHICLE_SPELL_RIDE_HARDCODED, true);
    if (player->GetVehicleBase() != summon)
    {
        summon->DespawnOrUnsummon();
        return nullptr;
    }
    return summon;
}

static bool IsInVision(Player* player)
{
    return player->GetVehicle() || player->HasAura(SPELL_ZG_MIND_VISION) || player->HasAura(SPELL_ZG_MIND_CONTROL);
}

/*######
## See Raptor 26359 (H) / 26773 (A)
## Sourced (wiki transcript, comments 2010-11-27 / 2010-12-06 / 2011-11-30): the ritual moves the player's view into Zul'Gurub as
## Ohgan'aka, low and first-person; Mandokir leads her up a ramp ("Welcome to Zul'Gurub, little one..."), pauses at the top and
## dances ("Ahh... it's good to be home."), "There's plenty others of your kind here...", into his room, where he turns to her and
## kneels ("Here we are... forget about that worthless <race> <class>..."); the hatchling follows him closely; about a minute;
## "Mind Vision complete" and back at the priestess. Phase 234 shows the level-81 workers, behemoths, bat riders and raptors.
## Ours (pending user question Q2: no sniff, video or waypoints exist): the route (the ramp along y -1819 from the Teleport In point,
## z 94 -> 130, measured on the map data; the pen at the top; his room south of it), the pauses, the credit at the last line, and
## that getting off early (the seat has CAN_ENTER_OR_EXIT) ends the vision without credit. The hatchling is summoned in C++ private
## to the player (79834's SummonProperties 161 are public: another player in phase 234 would see a hatchling following nothing).
######*/

static Position const SeeRaptorRoute[] =
{
    { -12200.0f, -1819.0f, 113.6f, 0.0f },     // 1 half way up the ramp
    { -12238.0f, -1819.5f, 129.7f, 0.0f },     // 2 the top: pause, dance, "it's good to be home"
    { -12265.0f, -1825.0f, 130.3f, 0.0f },     // 3
    { -12292.0f, -1830.0f, 130.6f, 0.0f },     // 4 by the raptor pen: "plenty others of your kind"
    { -12300.0f, -1868.0f, 130.5f, 0.0f },     // 5 his room: he kneels, "Here we are..."
};

static void BeginSeeRaptor(Player* player)
{
    Position in, spawn;
    if (!SpellDest(SPELL_SEE_RAPTOR_TELEPORT_IN, in) || !SpellDest(SPELL_SEE_RAPTOR_SUMMON_RAPTOR, spawn))
        return;

    player->RemoveAurasByType(SPELL_AURA_MOUNTED);
    player->AddAura(SPELL_ZG_MIND_VISION, player);  // phase first (the summon copies it); added directly: the cast is limited to zone 33
    player->NearTeleportTo(in.GetPositionX(), in.GetPositionY(), in.GetPositionZ(), in.GetOrientation());

    WhenArrived(player, in, [spawn](Player* p)
    {
        if (p->GetQuestStatus(QUEST_SEE_RAPTOR_H) != QUEST_STATUS_INCOMPLETE && p->GetQuestStatus(QUEST_SEE_RAPTOR_A) != QUEST_STATUS_INCOMPLETE)
        {
            TeleportOutNow(p);
            return;
        }
        if (!SummonVisionVehicle(p, NPC_SEE_RAPTOR_HATCHLING, spawn, SUMMON_PROP_SEE_RAPTOR, SPELL_SEE_RAPTOR_SUMMON_RAPTOR, true))
            TeleportOutNow(p);
    });
}

struct npc_stv_see_raptor_hatchling : public ScriptedAI
{
    npc_stv_see_raptor_hatchling(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        if (!player)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _playerGUID = player->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        // The vision's phase only (see the header); private to the player as well
        me->ClearPhases(false);
        me->SetPhased(PHASE_ZG_MIND_VISION, true, true);
        _events.ScheduleEvent(EVENT_SR_WAIT_FOR_RIDER, 2s);
    }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (passenger->GetGUID() != _playerGUID)
            return;

        if (apply)
        {
            if (!_started)
            {
                _started = true;
                _events.ScheduleEvent(EVENT_SR_BEGIN, 1500ms);
                _events.ScheduleEvent(EVENT_SR_CHECK, 1s);
            }
            return;
        }

        // Leave button, a teleport elsewhere: the vision ends without credit
        Abort();
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_SR_ROUTE_DONE || _done)
            return;

        _done = true;
        _events.Reset();
        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (player && (player->GetQuestStatus(QUEST_SEE_RAPTOR_H) == QUEST_STATUS_INCOMPLETE
            || player->GetQuestStatus(QUEST_SEE_RAPTOR_A) == QUEST_STATUS_INCOMPLETE))
            player->KilledMonsterCredit(NPC_SEE_RAPTOR_HATCHLING);
        DespawnMandokir();
        EndVision(player);
    }

    void Unsummoned() override
    {
        DespawnMandokir();
        if (_done)
            return;
        _done = true;
        if (Player* player = ObjectAccessor::FindPlayer(_playerGUID))
            if (player->IsInWorld() && !player->GetSession()->PlayerLogout())
                EndVision(player);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override { damage = 0; }
    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        if (_done)
            return;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SR_WAIT_FOR_RIDER:
                    if (!_started)
                    {
                        Abort();
                        me->DespawnOrUnsummon();
                        return;
                    }
                    break;
                case EVENT_SR_BEGIN:
                {
                    Position pos = me->GetPosition();
                    me->MovePosition(pos, 3.0f, 0.0f);
                    pos.SetOrientation(me->GetOrientation());
                    if (TempSummon* mandokir = me->SummonCreature(NPC_SEE_RAPTOR_MANDOKIR, pos, TEMPSUMMON_TIMED_DESPAWN, Milliseconds(180000), 0, _playerGUID))
                    {
                        _mandokirGUID = mandokir->GetGUID();
                        mandokir->ClearPhases(false);
                        mandokir->SetPhased(PHASE_ZG_MIND_VISION, true, true);
                        if (mandokir->IsAIEnabled)
                            mandokir->AI()->SetGUID(_playerGUID, DATA_SR_PLAYER);
                        _events.ScheduleEvent(EVENT_SR_FOLLOW, 500ms);
                    }
                    else
                    {
                        Abort();
                        return;
                    }
                    break;
                }
                case EVENT_SR_FOLLOW:
                    if (Creature* mandokir = ObjectAccessor::GetCreature(*me, _mandokirGUID))
                    {
                        me->SetWalk(true);
                        me->GetMotionMaster()->MoveFollow(mandokir, 1.5f, float(M_PI));
                    }
                    break;
                case EVENT_SR_CHECK:
                {
                    Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
                    bool onQuest = player && (player->GetQuestStatus(QUEST_SEE_RAPTOR_H) == QUEST_STATUS_INCOMPLETE
                        || player->GetQuestStatus(QUEST_SEE_RAPTOR_A) == QUEST_STATUS_INCOMPLETE);
                    bool mandokirGone = _mandokirGUID && !ObjectAccessor::GetCreature(*me, _mandokirGUID);
                    if (!player || player->GetVehicleBase() != me || !onQuest || mandokirGone)
                    {
                        Abort();
                        return;
                    }
                    _events.ScheduleEvent(EVENT_SR_CHECK, 1s);
                    break;
                }
                default:
                    break;
            }
            if (_done)
                return;
        }
    }

private:
    void Abort()
    {
        if (_done)
            return;
        _done = true;
        _events.Reset();
        DespawnMandokir();
        EndVision(ObjectAccessor::GetPlayer(*me, _playerGUID));
    }

    void DespawnMandokir()
    {
        if (Creature* mandokir = ObjectAccessor::GetCreature(*me, _mandokirGUID))
            mandokir->DespawnOrUnsummon();
        _mandokirGUID.Clear();
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    ObjectGuid _mandokirGUID;
    bool _started = false;
    bool _done = false;
};

struct npc_stv_see_raptor_mandokir : public ScriptedAI
{
    npc_stv_see_raptor_mandokir(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void SetGUID(ObjectGuid guid, int32 id) override
    {
        if (id != DATA_SR_PLAYER || _playerGUID)
            return;
        _playerGUID = guid;
        me->SetWalk(true);
        _events.ScheduleEvent(EVENT_SRM_WELCOME, 1s);
        _events.ScheduleEvent(EVENT_SRM_WALK, 6s);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE || id < 1 || id > 5)
            return;

        _node = id;
        switch (id)
        {
            case 2:
                FaceHatchling();
                me->HandleEmoteCommand(EMOTE_ONESHOT_DANCE);
                Say(SAY_SR_HOME);
                _events.ScheduleEvent(EVENT_SRM_WALK, 5s);
                break;
            case 4:
                Say(SAY_SR_PLENTY_OTHERS);
                _events.ScheduleEvent(EVENT_SRM_WALK, 8s);
                break;
            case 5:
                FaceHatchling();
                me->HandleEmoteCommand(EMOTE_ONESHOT_KNEEL);
                Say(SAY_SR_HERE_WE_ARE);
                _events.ScheduleEvent(EVENT_SRM_ROUTE_DONE, 9s);
                break;
            default:
                _events.ScheduleEvent(EVENT_SRM_WALK, 1ms);
                break;
        }
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SRM_WELCOME:
                    Say(SAY_SR_WELCOME);
                    break;
                case EVENT_SRM_WALK:
                    if (_node < 5)
                    {
                        Position const& next = SeeRaptorRoute[_node];
                        me->GetMotionMaster()->MovePoint(_node + 1, next.GetPositionX(), next.GetPositionY(), next.GetPositionZ());
                    }
                    break;
                case EVENT_SRM_ROUTE_DONE:
                    if (Unit* hatchling = Hatchling())
                        if (hatchling->IsAIEnabled)
                            hatchling->GetAI()->DoAction(ACTION_SR_ROUTE_DONE);
                    break;
                default:
                    break;
            }
        }
    }

private:
    Unit* Hatchling() const
    {
        TempSummon const* summon = me->ToTempSummon();
        return summon ? summon->GetSummoner() : nullptr;
    }

    void FaceHatchling()
    {
        if (Unit* hatchling = Hatchling())
            me->SetFacingToObject(hatchling);
    }

    void Say(uint8 group)
    {
        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
            sCreatureTextMgr->SendChat(me, group, player);
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    uint32 _node = 0;
};

/*######
## Be Raptor 26362 (H) / 26775 (A), the Mind Control (dossier A2 E-BR, plan S5; pending user question Q4 for the patrol layout)
##
## Sourced (wiki Be_Raptor, comments, DBC): the ritual makes the player Ohgan'aka atop the south-east tower next to Tian-kuyi, with
## Dash; trolls (Soldiers 42871, Crushers 42872) roam; a "!" shows when one notices her; close enough, he runs at her, throws a net
## ("Gotcha!") and a few seconds later she is back at the last raptor she spoke to; the raptors are the save points and each teaches
## one more ability - Tan'shang Eat Through Net, Tenjiyu (after food stolen from a sleeping soldier, 3 min) Light Tiki Fire, Chiyu
## Drop Skull; a burning tiki draws three guards, who ignore her and come back after a while; a skull on a bridge trips the bridge
## patrol into the water and he comes back a few seconds later (5-10 s, comment 2010-11-29; ~20 s in another); a raptor reached while trolls chase her teaches nothing until they give
## up, and next to a raptor they do give up; water ends the vision (back at the priestess; the next ritual starts at the last raptor);
## running past the Shade of the Hexxer means capture; at the landing below him she freezes, the Shade and Mandokir talk (Mandokir
## walks up from behind), her spirit shows above her, "Escape from Zul'Gurub", and the player is back at the priestess. Other players
## in the vision share the trolls (BR-15). The save point is the number of raptors done: it survives a relog and resets on abandon.
##
## In practice the trolls give up within 14 yd of a raptor (the scan's safe ring) before her rider can open its gossip, so the
## "teaches nothing while chased" check only bites when a raptor is reached during the half second before that scan.
## Ours: the radii (alert 20 yd in sight, aggro 12 yd Soldier / 15 yd Crusher, give-up 35 yd from the troll or 60 yd from his post,
## safe within 14 yd of a raptor), the net capture after 3 s netted (the Net's own 3 s tick), the tiki distraction (3 nearest
## Soldiers within 35 yd, 15 s), the trip radius (2.5 yd) and lines, the landing trigger box, the scene's timing, Mandokir's walk
## from the foot of the first flight, Leave Vehicle ending the vision with the save point kept.
######*/

enum BeRaptor
{
    SUMMON_PROP_BE_RAPTOR               = 1201,

    SPELL_THREAT_AURA                   = 80530,
    SPELL_ALERT_TROLL                   = 80528,    // the "!" (dummy)
    SPELL_AGGRO_TROLL                   = 80529,    // dummy, cast as the troll starts the chase
    SPELL_NET                           = 80021,    // Soldier: root 4 s, periodic dummy every 3 s
    SPELL_IRONWEAVE_NET                 = 80074,    // Crusher: Eat Through Net does not remove it
    SPELL_FREEZE_HATCHLING              = 82646,
    SPELL_LIGHT_TIKI_FIRE               = 80046,    // reagent 58250; its dummy aura (30 s) on the tiki bunny marks the fire
    SPELL_DROP_SKULL                    = 80049,    // reagent 58251; summons GO 204114 and the bunny 42927 (30 s)
    SPELL_COSMETIC_SLEEP                = 78677,
    SPELL_STEAL_RAPTOR_FOOD             = 80080,    // creates 58249 (3 min)
    SPELL_CREATE_BURNING_TWIG           = 80083,    // Gurubashi Brazier 204111: creates 58250 (6 s)
    SPELL_CREATE_GURUBASHI_SKULL        = 80111,    // Giant Skullpile 204113: creates 58251 (30 s)
    SPELL_JINDO_BLAST_2                 = 80191,
    GO_GURUBASHI_BRAZIER                = 204111,

    ITEM_RAPTOR_FOOD_POUCH              = 58249,
    ITEM_BURNING_TWIG                   = 58250,
    ITEM_GURUBASHI_SKULL                = 58251,

    NPC_GURUBASHI_SOLDIER               = 42871,
    NPC_GURUBASHI_CRUSHER               = 42872,
    NPC_ZG_TIKI                         = 42922,
    NPC_ZG_SKULL_BUNNY                  = 42927,
    NPC_TAN_SHANG                       = 42881,
    NPC_TENJIYU                         = 42882,
    NPC_CHIYU                           = 42883,
    NPC_SHADE_OF_THE_HEXXER             = 42884,
    NPC_MANDOKIR_FINALE                 = 42941,

    MENU_TAN_SHANG                      = 11664,
    MENU_TENJIYU                        = 11665,
    MENU_CHIYU                          = 11666,
    MENU_TENJIYU_THANKS                 = 11669,

    // creature_text groups
    SAY_TROLL_GOTCHA                    = 0,        // 42871 / 42872: 42796
    SAY_TROLL_TIKI                      = 1,        // 42871: 42859-42862
    SAY_TROLL_TRIP                      = 2,        // 42871: 42835 / 42838
    SAY_TROLL_BALANCE                   = 3,        // 42836
    SAY_TROLL_UH_OH                     = 4,        // 42837
    SAY_TROLL_FALL                      = 5,        // 42839
    SAY_RAPTOR_TUTORIAL                 = 0,        // 42881: 42853; 42882: 42854; 42883: 42856 (boss whisper)
    SAY_TENJIYU_FIRE_TUTORIAL           = 1,        // 42882: 42855
    SAY_SHADE_WHERE                     = 0,        // 42840
    SAY_SHADE_ESCAPE                    = 1,        // 42841
    SAY_SHADE_NO_ONE                    = 2,        // 42842 (yell)
    SAY_SHADE_LUCKY                     = 3,        // 42843
    SAY_SHADE_HAKKAR                    = 4,        // 42844
    SAY_SHADE_POSSESSIONS               = 5,        // 42846
    SAY_SHADE_MEDDLING_WORM             = 6,        // 42849
    SAY_SHADE_GUTS                      = 7,        // 42850 (yell)
    SAY_MANDOKIR_HELLO                  = 0,        // 42845
    SAY_MANDOKIR_CARE                   = 1,        // 42847
    SAY_MANDOKIR_CAGE                   = 2,        // 42848

    // AI data
    DATA_NOTICE_ALERT                   = 1,
    DATA_NOTICE_AGGRO                   = 2,
    DATA_TIKI_PLAYER                    = 3,
    DATA_TIKI                           = 4,
    DATA_CHASE_TARGET                   = 5,
    DATA_GIVE_UP_IF_TARGET              = 6,
    DATA_HATCHLING_SAFE                 = 1,

    POINT_TROLL_TIKI                    = 1,
    POINT_MANDOKIR_LANDING              = 1,

    EVENT_T_ALERT_END                   = 1,
    EVENT_T_NET                         = 2,
    EVENT_T_NET_CONFIRM                 = 3,
    EVENT_T_CHASE_CHECK                 = 4,
    EVENT_T_TIKI_END                    = 5,
    EVENT_T_TRIP_CHECK                  = 6,
    EVENT_T_TRIP_BALANCE                = 7,
    EVENT_T_TRIP_JUMP                   = 8,
    EVENT_T_TRIP_FALL                   = 9,
    EVENT_T_TRIP_DESPAWN                = 10,

    EVENT_H_WAIT_FOR_RIDER              = 1,
    EVENT_H_SCAN                        = 2,
    EVENT_H_RESTART                     = 3,
    EVENT_H_SCENE                       = 10,       // 10 .. 23: the scene's steps
};

static uint32 const BeRaptorHatchlings[4] = { NPC_BE_RAPTOR_HATCHLING_1, NPC_BE_RAPTOR_HATCHLING_2, NPC_BE_RAPTOR_HATCHLING_3, NPC_BE_RAPTOR_HATCHLING_4 };
static uint32 const BeRaptorTeleportIn[4] = { 80119, 80120, 80121, 80122 };      // the tower, Tan'shang, Tenjiyu, Chiyu
static uint32 const BeRaptorSummonRaptor[4] = { 79952, 80123, 80124, 80125 };
static uint32 const BeRaptorBar[4] = { 44531, 80022, SPELL_LIGHT_TIKI_FIRE, SPELL_DROP_SKULL }; // Dash, Eat Through Net, Light Tiki Fire, Drop Skull

// The four save raptors (static spawns in phase 235): next to one the trolls give up (comment 2010-11-26 Alanoor)
static Position const BeRaptorSaveRaptors[4] =
{
    { -12167.6f, -1924.1f, 153.7f, 0.0f },     // Tian-kuyi 316937
    { -12282.3f, -1909.0f, 130.4f, 0.0f },     // Tan'shang 316938
    { -12237.3f, -1820.1f, 129.5f, 0.0f },     // Tenjiyu 316939
    { -12042.6f, -1652.0f, 40.7f, 0.0f },      // Chiyu 316936
};

static Position const MandokirFinaleStart   = { -11918.0f, -1310.0f, 77.9f, 1.55f };   // the foot of the first flight, behind her
static Position const MandokirFinaleSpot    = { -11918.6f, -1293.0f, 85.2f, 1.55f };   // his sniffed spot (guid 317123), facing the Shade

static bool InFinaleTrigger(WorldObject const* obj)
{
    return obj->GetPositionX() >= -11940.0f && obj->GetPositionX() <= -11895.0f
        && obj->GetPositionY() >= -1290.0f && obj->GetPositionY() <= -1255.0f && obj->GetPositionZ() > 82.0f;
}

// The two bridges of the skull trick (map data: decks z 34-39 / 30-42) and the side a tripped patrol falls to: bridge 1 spans a
// ravine with a stream (liquid 23.9) on its west side, bridge 2 the lake (liquid 10.5) on both
static bool OnBridge(WorldObject const* obj, float& jumpX, float& jumpZ)
{
    float const x = obj->GetPositionX(), y = obj->GetPositionY();
    if (x >= -11952.0f && x <= -11939.0f && y >= -1612.0f && y <= -1573.0f)
    {
        jumpX = x - 11.0f;
        jumpZ = 24.5f;
        return true;
    }
    if (x >= -11937.0f && x <= -11916.0f && y >= -1508.0f && y <= -1450.0f)
    {
        jumpX = x + 12.0f;
        jumpZ = 10.5f;
        return true;
    }
    return false;
}

static uint32 BeRaptorQuest(Player* player)
{
    if (player->GetQuestStatus(QUEST_BE_RAPTOR_H) == QUEST_STATUS_INCOMPLETE)
        return QUEST_BE_RAPTOR_H;
    if (player->GetQuestStatus(QUEST_BE_RAPTOR_A) == QUEST_STATUS_INCOMPLETE)
        return QUEST_BE_RAPTOR_A;
    return 0;
}

// Objectives: 0 Speak with Tan'shang, 1 Help Tenjiyu, 2 Speak with Chiyu, 3 Escape from Zul'Gurub
static bool BeRaptorDone(Player* player, uint32 quest, uint8 index)
{
    uint32 const first = quest == QUEST_BE_RAPTOR_H ? 265182 : 266536;
    return player->GetQuestObjectiveCounter(first + index) >= 1;
}

// 1 = the tower ... 4 = Chiyu: the raptors done, in order (each raptor's lesson needs the one before it)
static uint8 BeRaptorSavePoint(Player* player, uint32 quest)
{
    uint8 n = 1;
    for (uint8 i = 0; i < 3 && BeRaptorDone(player, quest, i); ++i)
        ++n;
    return n;
}

static Creature* GetBeRaptorHatchling(Player* player)
{
    Creature* vehicle = GetVisionVehicle(player);
    return vehicle && vehicle->GetEntry() != NPC_SEE_RAPTOR_HATCHLING ? vehicle : nullptr;
}

// Troll and Shade lines: to every player of the vision within 60 yd (others near the ruins would hear an unseen troll otherwise)
static void TalkToVisionPlayers(Creature* source, uint8 group)
{
    std::list<Player*> players;
    source->GetPlayerListInGrid(players, 60.0f);
    for (Player* player : players)
        if (player->IsPhased(PHASE_ZG_MIND_CONTROL))
            sCreatureTextMgr->SendChat(source, group, player);
}

static void BeginBeRaptor(Player* player)
{
    uint32 const quest = BeRaptorQuest(player);
    if (!quest)
    {
        TeleportOutNow(player);
        return;
    }

    uint8 const n = BeRaptorSavePoint(player, quest);
    Position in, spawn;
    if (!SpellDest(BeRaptorTeleportIn[n - 1], in) || !SpellDest(BeRaptorSummonRaptor[n - 1], spawn))
    {
        TeleportOutNow(player);
        return;
    }

    player->RemoveAurasByType(SPELL_AURA_MOUNTED);
    if (!player->HasAura(SPELL_ZG_MIND_CONTROL))
        player->AddAura(SPELL_ZG_MIND_CONTROL, player);     // phase first: the hatchling copies it (A2's core trap)
    player->NearTeleportTo(in.GetPositionX(), in.GetPositionY(), in.GetPositionZ(), in.GetOrientation());

    WhenArrived(player, in, [n, spawn](Player* p)
    {
        if (!BeRaptorQuest(p) || !SummonVisionVehicle(p, BeRaptorHatchlings[n - 1], spawn, SUMMON_PROP_BE_RAPTOR, BeRaptorSummonRaptor[n - 1], false))
            TeleportOutNow(p);
    });
}

// A capture: off the hatchling (it despawns), and 300 ms later back at the save point with a fresh one; the phase stays
static void RestartAtSavePoint(Player* player)
{
    if (GetVisionVehicle(player))
        player->ExitVehicle();

    player->m_Events.AddLambdaEventAtOffset([player]()
    {
        if (!player->IsInWorld() || player->GetSession()->PlayerLogout() || player->GetVehicle())
            return;
        if (player->IsAlive() && InVisionBox(player) && BeRaptorQuest(player))
            BeginBeRaptor(player);
        else
            TeleportOutNow(player);
    }, 300);
}
/*######
## Gurubashi Soldier 42871 / Gurubashi Crusher 42872 (phase 235)
## Passive: they never melee and never enter combat (Net / Ironweave Net are DONT_SET_IN_COMBAT_STATE). The hatchling tells them when
## they see her (alert: the "!", a 3 s look her way; aggro: the chase). Chasing, a troll runs at her and nets her from 25 yd, again
## every 6 s; he gives up beyond 35 yd, 60 yd from his post, when she reaches a raptor, or at a capture, and walks back. A burning
## tiki draws him for 15 s (nothing else counts meanwhile). A patrol on a bridge that walks onto a skull trips, says his lines,
## falls into the water and despawns; his spawn time (5 s) brings him back. Sleeping soldiers (78677) notice nothing.
######*/

struct npc_stv_be_raptor_troll : public ScriptedAI
{
    npc_stv_be_raptor_troll(Creature* creature) : ScriptedAI(creature) { }

    enum TrollState
    {
        STATE_IDLE,
        STATE_ALERT,
        STATE_CHASE,
        STATE_DISTRACTED,
        STATE_RETURNING,
        STATE_TRIPPING
    };

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
        _state = STATE_IDLE;
        _target.Clear();
        _tiki.Clear();
        _events.Reset();
        _events.ScheduleEvent(EVENT_T_TRIP_CHECK, 1s);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    // Steal Raptor Food from a sleeping Soldier (the 8 spawns with the spellclick flag; npc_spellclick_spells has no row, so the core
    // casts nothing and this does): the rider of a Be Raptor hatchling casts it from the control seat, which has no CAN_ATTACK, so the
    // vehicle check is skipped for this one cast (SpellInfo::CheckVehicle would refuse it); every other check stands
    void OnSpellClick(Unit* clicker, bool& /*result*/) override
    {
        Player* player = clicker->ToPlayer();
        if (!player || !me->HasAura(SPELL_COSMETIC_SLEEP) || !GetBeRaptorHatchling(player) || !BeRaptorQuest(player)
            || !me->IsWithinDistInMap(player, 10.0f))
            return;
        player->CastSpell(player, SPELL_STEAL_RAPTOR_FOOD, TRIGGERED_IGNORE_CASTER_MOUNTED_OR_ON_VEHICLE);
    }

    void SetGUID(ObjectGuid guid, int32 id) override
    {
        bool const asleep = me->HasAura(SPELL_COSMETIC_SLEEP);
        switch (id)
        {
            case DATA_NOTICE_ALERT:
                if (!asleep && (_state == STATE_IDLE || _state == STATE_RETURNING) && _alertCooldown == 0)
                    Alert(guid);
                break;
            case DATA_NOTICE_AGGRO:
                if (!asleep && _state != STATE_CHASE && _state != STATE_DISTRACTED && _state != STATE_TRIPPING)
                    Chase(guid);
                break;
            case DATA_TIKI_PLAYER:
                _tikiPlayer = guid;
                break;
            case DATA_TIKI:
                if (!asleep && _state != STATE_TRIPPING)
                    Distract(guid);
                break;
            case DATA_GIVE_UP_IF_TARGET:
                if (_state == STATE_CHASE && _target == guid)
                    GoHome();
                break;
            default:
                break;
        }
    }

    ObjectGuid GetGUID(int32 id) const override
    {
        return id == DATA_CHASE_TARGET && _state == STATE_CHASE ? _target : ObjectGuid::Empty;
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == POINT_MOTION_TYPE && id == POINT_TROLL_TIKI && _state == STATE_DISTRACTED)
            if (Creature* tiki = ObjectAccessor::GetCreature(*me, _tiki))
                me->SetFacingToObject(tiki);
    }

    void JustReachedHome() override
    {
        if (_state == STATE_RETURNING)
            _state = STATE_IDLE;
    }

    void UpdateAI(uint32 diff) override
    {
        _alertCooldown = _alertCooldown > diff ? _alertCooldown - diff : 0;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_T_ALERT_END:
                    if (_state == STATE_ALERT)
                        _state = STATE_IDLE;
                    break;
                case EVENT_T_NET:
                {
                    Creature* hatchling = Target();
                    if (_state != STATE_CHASE || !hatchling)
                        break;
                    uint32 const net = NetSpell();
                    if (!hatchling->HasAura(SPELL_FREEZE_HATCHLING) && !hatchling->HasAura(SPELL_NET) && !hatchling->HasAura(SPELL_IRONWEAVE_NET)
                        && me->GetDistance(hatchling) <= 25.0f && me->IsWithinLOSInMap(hatchling))
                    {
                        me->CastSpell(hatchling, net, true);
                        if (Player* rider = Rider(hatchling))
                            sCreatureTextMgr->SendChat(me, SAY_TROLL_GOTCHA, rider);
                        _events.ScheduleEvent(EVENT_T_NET_CONFIRM, 700ms);
                        _events.ScheduleEvent(EVENT_T_NET, 6s);
                    }
                    else
                        _events.ScheduleEvent(EVENT_T_NET, 500ms);
                    break;
                }
                case EVENT_T_NET_CONFIRM:
                    // The Net's area effects need the target in their radius when the missile lands: make sure she holds it
                    if (Creature* hatchling = Target())
                        if (_state == STATE_CHASE && !hatchling->HasAura(SPELL_NET) && !hatchling->HasAura(SPELL_IRONWEAVE_NET))
                            me->AddAura(NetSpell(), hatchling);
                    break;
                case EVENT_T_CHASE_CHECK:
                {
                    if (_state != STATE_CHASE)
                        break;
                    Creature* hatchling = Target();
                    if (!hatchling || !hatchling->IsAlive() || !hatchling->IsAIEnabled || hatchling->AI()->GetData(DATA_HATCHLING_SAFE)
                        || me->GetDistance(hatchling) > 35.0f || me->GetDistance(me->GetHomePosition()) > 60.0f)
                    {
                        GoHome();
                        break;
                    }
                    _events.ScheduleEvent(EVENT_T_CHASE_CHECK, 500ms);
                    break;
                }
                case EVENT_T_TIKI_END:
                    if (_state == STATE_DISTRACTED)
                        GoHome();
                    break;
                case EVENT_T_TRIP_CHECK:
                    TripCheck();
                    if (_state != STATE_TRIPPING)
                        _events.ScheduleEvent(EVENT_T_TRIP_CHECK, 500ms);
                    break;
                case EVENT_T_TRIP_BALANCE:
                    TalkToVisionPlayers(me, SAY_TROLL_BALANCE);
                    break;
                case EVENT_T_TRIP_JUMP:
                {
                    TalkToVisionPlayers(me, SAY_TROLL_UH_OH);
                    float jumpX = me->GetPositionX(), jumpZ = me->GetPositionZ();
                    OnBridge(me, jumpX, jumpZ);
                    me->GetMotionMaster()->MoveJump(jumpX, me->GetPositionY(), jumpZ, 10.0f, 8.0f);
                    break;
                }
                case EVENT_T_TRIP_FALL:
                    TalkToVisionPlayers(me, SAY_TROLL_FALL);
                    break;
                case EVENT_T_TRIP_DESPAWN:
                    me->DespawnOrUnsummon();    // back after his spawn time
                    return;
                default:
                    break;
            }
        }
    }

private:
    uint32 NetSpell() const { return me->GetEntry() == NPC_GURUBASHI_CRUSHER ? SPELL_IRONWEAVE_NET : SPELL_NET; }

    Creature* Target() const { return _target ? ObjectAccessor::GetCreature(*me, _target) : nullptr; }

    static Player* Rider(Creature* hatchling)
    {
        if (Vehicle* kit = hatchling->GetVehicleKit())
            if (Unit* passenger = kit->GetPassenger(0))
                return passenger->ToPlayer();
        return nullptr;
    }

    void StopChaseEvents()
    {
        _events.CancelEvent(EVENT_T_NET);
        _events.CancelEvent(EVENT_T_NET_CONFIRM);
        _events.CancelEvent(EVENT_T_CHASE_CHECK);
        _events.CancelEvent(EVENT_T_ALERT_END);
        _events.CancelEvent(EVENT_T_TIKI_END);
    }

    void Alert(ObjectGuid guid)
    {
        Creature* hatchling = ObjectAccessor::GetCreature(*me, guid);
        if (!hatchling)
            return;
        _state = STATE_ALERT;
        _alertCooldown = 10000;
        me->CastSpell(me, SPELL_ALERT_TROLL, true);
        me->GetMotionMaster()->MoveDistract(3000, me->GetAngle(hatchling));
        _events.ScheduleEvent(EVENT_T_ALERT_END, 3s);
    }

    void Chase(ObjectGuid guid)
    {
        Creature* hatchling = ObjectAccessor::GetCreature(*me, guid);
        if (!hatchling)
            return;
        StopChaseEvents();
        _state = STATE_CHASE;
        _target = guid;
        me->GetMotionMaster()->Remove(DISTRACT_MOTION_TYPE, MOTION_SLOT_CONTROLLED);
        me->SetEmoteState(EMOTE_ONESHOT_NONE);
        me->SetWalk(false);
        me->CastSpell(me, SPELL_AGGRO_TROLL, true);
        me->GetMotionMaster()->MoveChase(hatchling, 1.0f);
        _events.ScheduleEvent(EVENT_T_NET, 200ms);
        _events.ScheduleEvent(EVENT_T_CHASE_CHECK, 500ms);
    }

    void Distract(ObjectGuid tikiGuid)
    {
        Creature* tiki = ObjectAccessor::GetCreature(*me, tikiGuid);
        if (!tiki)
            return;
        StopChaseEvents();
        _state = STATE_DISTRACTED;
        _target.Clear();
        _tiki = tikiGuid;
        me->GetMotionMaster()->Remove(DISTRACT_MOTION_TYPE, MOTION_SLOT_CONTROLLED);
        me->SetEmoteState(EMOTE_ONESHOT_NONE);
        me->SetWalk(false);
        float const angle = tiki->GetAngle(me);
        me->GetMotionMaster()->MovePoint(POINT_TROLL_TIKI, tiki->GetPositionX() + 3.0f * std::cos(angle),
            tiki->GetPositionY() + 3.0f * std::sin(angle), tiki->GetPositionZ());
        TalkToVisionPlayers(me, SAY_TROLL_TIKI);
        _events.ScheduleEvent(EVENT_T_TIKI_END, 15s);
    }

    void GoHome()
    {
        StopChaseEvents();
        _state = STATE_RETURNING;
        _target.Clear();
        _tiki.Clear();
        me->GetMotionMaster()->MoveTargetedHome();
    }

    void TripCheck()
    {
        if ((_state != STATE_IDLE && _state != STATE_ALERT && _state != STATE_RETURNING) || me->GetDefaultMovementType() != WAYPOINT_MOTION_TYPE)
            return;

        float jumpX, jumpZ;
        if (!OnBridge(me, jumpX, jumpZ))
            return;

        std::list<Creature*> skulls;
        me->GetCreatureListWithEntryInGrid(skulls, NPC_ZG_SKULL_BUNNY, 2.5f);
        for (Creature* skull : skulls)
        {
            if (!skull->IsAlive())
                continue;

            StopChaseEvents();
            _state = STATE_TRIPPING;
            me->GetMotionMaster()->Remove(DISTRACT_MOTION_TYPE, MOTION_SLOT_CONTROLLED);
            me->GetMotionMaster()->MoveIdle();
            me->StopMoving();
            skull->DespawnOrUnsummon(4000);
            TalkToVisionPlayers(me, SAY_TROLL_TRIP);
            _events.ScheduleEvent(EVENT_T_TRIP_BALANCE, 2s);
            _events.ScheduleEvent(EVENT_T_TRIP_JUMP, 3500ms);
            _events.ScheduleEvent(EVENT_T_TRIP_FALL, 4s);
            _events.ScheduleEvent(EVENT_T_TRIP_DESPAWN, 6500ms);
            return;
        }
    }

    EventMap _events;
    TrollState _state = STATE_IDLE;
    ObjectGuid _target;
    ObjectGuid _tiki;
    ObjectGuid _tikiPlayer;
    uint32 _alertCooldown = 0;
};

// Trolls of the vision near a point (both entries)
static std::list<Creature*> VisionTrollsNear(WorldObject const* center, float range)
{
    std::list<Creature*> trolls;
    center->GetCreatureListWithEntryInGrid(trolls, NPC_GURUBASHI_SOLDIER, range);
    center->GetCreatureListWithEntryInGridAppend(trolls, NPC_GURUBASHI_CRUSHER, range);
    trolls.remove_if([](Creature* troll) { return !troll->IsAlive() || !troll->IsAIEnabled; });
    return trolls;
}

static bool IsChased(Creature* hatchling)
{
    for (Creature* troll : VisionTrollsNear(hatchling, 80.0f))
        if (troll->AI()->GetGUID(DATA_CHASE_TARGET) == hatchling->GetGUID())
            return true;
    return false;
}

// A tiki set on fire: the three nearest awake Soldiers within 35 yd run to it
static void DistractGuards(Creature* tiki, Player* player)
{
    std::list<Creature*> soldiers;
    tiki->GetCreatureListWithEntryInGrid(soldiers, NPC_GURUBASHI_SOLDIER, 35.0f);
    soldiers.remove_if([](Creature* troll) { return !troll->IsAlive() || !troll->IsAIEnabled || troll->HasAura(SPELL_COSMETIC_SLEEP); });
    soldiers.sort([tiki](Creature* a, Creature* b) { return tiki->GetExactDist(a) < tiki->GetExactDist(b); });

    uint8 count = 0;
    for (Creature* soldier : soldiers)
    {
        if (++count > 3)
            break;
        soldier->AI()->SetGUID(player ? player->GetGUID() : ObjectGuid::Empty, DATA_TIKI_PLAYER);
        soldier->AI()->SetGUID(tiki->GetGUID(), DATA_TIKI);
    }
}
/*######
## Captured Lashtail Hatchling 42870 / 42930 / 42931 / 42932 (save points 1-4; vehicle 928, seat 0 CAN_CONTROL: a VehicleAI keeps
## running while the player steers). Public summons in phase 235 only, Threat Aura 80530 on her, no damage taken. Every 500 ms she
## looks for trolls, the net, water, the walls, the corridor past the Shade and the landing (the finale), and the raptors (safe).
######*/

struct npc_stv_be_raptor_hatchling : public VehicleAI
{
    npc_stv_be_raptor_hatchling(Creature* creature) : VehicleAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        if (!player)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _playerGUID = player->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->ClearPhases(false);
        me->SetPhased(PHASE_ZG_MIND_CONTROL, true, true);
        me->AddAura(SPELL_THREAT_AURA, me);
        _events.ScheduleEvent(EVENT_H_WAIT_FOR_RIDER, 2s);
        _events.ScheduleEvent(EVENT_H_SCAN, 500ms);
    }

    // No dismissal timer (VehicleAIBase): every end is ours, and the scene moves the rider off the control seat
    void OnCharmed(bool /*apply*/) override { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (_changingSeat || passenger->GetGUID() != _playerGUID)
            return;

        if (apply)
        {
            _seated = true;
            return;
        }

        // Leave Vehicle, a teleport elsewhere: the vision ends, the save point stays (objectives)
        if (_ending)
            return;
        if (_scene && _sceneStep >= 11)
            CreditEscape(passenger->ToPlayer());
        _ending = true;
        StopTrolls();
        DespawnMandokir();
        EndVision(passenger->ToPlayer());
    }

    uint32 GetData(uint32 id) const override
    {
        return id == DATA_HATCHLING_SAFE && (_safe || _ending || _scene) ? 1 : 0;
    }

    void Unsummoned() override
    {
        DespawnMandokir();
        StopTrolls();
        if (_ending)
            return;
        _ending = true;
        if (Player* player = ObjectAccessor::FindPlayer(_playerGUID))
            if (player->IsInWorld() && !player->GetSession()->PlayerLogout())
                EndVision(player);
    }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override { damage = 0; }
    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        VehicleAI::UpdateAI(diff);

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            if (eventId >= EVENT_H_SCENE)
            {
                SceneStep(eventId - EVENT_H_SCENE);
                continue;
            }

            switch (eventId)
            {
                case EVENT_H_WAIT_FOR_RIDER:
                    if (!_seated && !_ending)
                    {
                        _ending = true;
                        EndVision(ObjectAccessor::GetPlayer(*me, _playerGUID));
                        me->DespawnOrUnsummon();
                        return;
                    }
                    break;
                case EVENT_H_SCAN:
                    Scan();
                    if (!_ending)
                        _events.ScheduleEvent(EVENT_H_SCAN, 500ms);
                    break;
                case EVENT_H_RESTART:
                    if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                        RestartAtSavePoint(player);
                    else
                        me->DespawnOrUnsummon();
                    return;
                default:
                    break;
            }
        }
    }

private:
    void Scan()
    {
        if (_ending || !_seated)
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || player->GetVehicleBase() != me || !BeRaptorQuest(player))
        {
            _ending = true;
            StopTrolls();
            DespawnMandokir();
            EndVision(player);
            return;
        }

        if (_scene)
            return;

        // Netted for 3 s (the Net's own tick): captured
        if (me->HasAura(SPELL_NET) || me->HasAura(SPELL_IRONWEAVE_NET))
        {
            _netTime += 500;
            if (_netTime >= 3000)
            {
                Capture();
                return;
            }
        }
        else
            _netTime = 0;

        // Water ends the mind control (comments 2011-05-07); leaving the walls too
        if (me->IsInWater())
            _waterTime += 500;
        else
            _waterTime = 0;
        if (_waterTime >= 1000 || !InVisionBox(me))
        {
            _ending = true;
            StopTrolls();
            EndVision(player);
            return;
        }

        // Past the Shade into the portal corridor: netted back (wiki, comments 2011-05-25 / 2011-06-19)
        if (me->GetPositionY() > -1255.0f)
        {
            Capture();
            return;
        }

        // The stairs come last (wiki: raptors, tikis, then the stairs): without the three raptors the landing is a capture
        if (InFinaleTrigger(me))
        {
            uint32 const quest = BeRaptorQuest(player);
            if (BeRaptorDone(player, quest, 0) && BeRaptorDone(player, quest, 1) && BeRaptorDone(player, quest, 2))
                StartScene(player);
            else
                Capture();
            return;
        }

        _safe = false;
        for (Position const& raptor : BeRaptorSaveRaptors)
            if (me->GetExactDist(&raptor) <= 14.0f)    // save point 1 lies 12.3 yd from Tian-kuyi
                _safe = true;

        if (_safe)
        {
            StopTrolls();
            return;
        }

        for (Creature* troll : VisionTrollsNear(me, 21.0f))
        {
            float const dist = me->GetExactDist(troll);
            if (dist > 20.0f || !troll->IsWithinLOSInMap(me))
                continue;
            float const aggro = troll->GetEntry() == NPC_GURUBASHI_CRUSHER ? 15.0f : 12.0f;
            troll->AI()->SetGUID(me->GetGUID(), dist <= aggro ? DATA_NOTICE_AGGRO : DATA_NOTICE_ALERT);
        }
    }

    void Capture()
    {
        _ending = true;
        me->AddAura(SPELL_FREEZE_HATCHLING, me);
        StopTrolls();
        _events.ScheduleEvent(EVENT_H_RESTART, 1500ms);
    }

    void StopTrolls()
    {
        for (Creature* troll : VisionTrollsNear(me, 80.0f))
            troll->AI()->SetGUID(me->GetGUID(), DATA_GIVE_UP_IF_TARGET);
    }

    void DespawnMandokir()
    {
        if (Creature* mandokir = ObjectAccessor::GetCreature(*me, _mandokirGUID))
            mandokir->DespawnOrUnsummon();
        _mandokirGUID.Clear();
    }

    void CreditEscape(Player* player)
    {
        if (_credited || !player)
            return;
        _credited = true;
        if (BeRaptorQuest(player))
            player->KilledMonsterCredit(NPC_SHADE_OF_THE_HEXXER);
    }

    // The finale (BR-11, SP-1): she freezes below the Shade; he and Mandokir (summoned for this player at the foot of the first
    // flight, walking up behind her) talk; her rider shows above her (seat 3 of the DBC, index 2); "Escape from Zul'Gurub"; back to
    // the priestess. Lines personal to this player.
    void StartScene(Player* player)
    {
        _scene = true;
        _sceneStep = 0;
        me->AddAura(SPELL_FREEZE_HATCHLING, me);
        me->StopMoving();
        StopTrolls();

        std::list<Creature*> shades;
        me->GetCreatureListWithEntryInGrid(shades, NPC_SHADE_OF_THE_HEXXER, 50.0f);
        if (!shades.empty())
        {
            Creature* shade = shades.front();
            _shadeGUID = shade->GetGUID();
            me->SetFacingToObject(shade);
        }

        if (TempSummon* mandokir = me->SummonCreature(NPC_MANDOKIR_FINALE, MandokirFinaleStart, TEMPSUMMON_TIMED_DESPAWN, Milliseconds(150000), 0, player->GetGUID()))
        {
            _mandokirGUID = mandokir->GetGUID();
            mandokir->ClearPhases(false);
            mandokir->SetPhased(PHASE_ZG_MIND_CONTROL, true, true);
            mandokir->SetReactState(REACT_PASSIVE);
            mandokir->SetWalk(true);
        }

        uint32 const at[] = { 1000, 5000, 9000, 14000, 19000, 25000, 29000, 34000, 39000, 45000, 53000, 55000, 61000, 63000 };
        for (uint8 i = 0; i < 14; ++i)
            _events.ScheduleEvent(EVENT_H_SCENE + i, Milliseconds(at[i]));
    }

    void ShadeSay(uint8 group, Player* player)
    {
        if (Creature* shade = ObjectAccessor::GetCreature(*me, _shadeGUID))
            sCreatureTextMgr->SendChat(shade, group, player);
    }

    void MandokirSay(uint8 group, Player* player)
    {
        if (Creature* mandokir = ObjectAccessor::GetCreature(*me, _mandokirGUID))
            sCreatureTextMgr->SendChat(mandokir, group, player);
    }

    void SceneStep(uint32 step)
    {
        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || _ending)
            return;

        _sceneStep = step;
        switch (step)
        {
            case 0: ShadeSay(SAY_SHADE_WHERE, player); break;
            case 1: ShadeSay(SAY_SHADE_ESCAPE, player); break;
            case 2: ShadeSay(SAY_SHADE_NO_ONE, player); break;
            case 3: ShadeSay(SAY_SHADE_LUCKY, player); break;
            case 4:
                ShadeSay(SAY_SHADE_HAKKAR, player);
                if (Creature* mandokir = ObjectAccessor::GetCreature(*me, _mandokirGUID))
                    mandokir->GetMotionMaster()->MovePoint(POINT_MANDOKIR_LANDING, MandokirFinaleSpot.GetPositionX(),
                        MandokirFinaleSpot.GetPositionY(), MandokirFinaleSpot.GetPositionZ());
                break;
            case 5:
                if (Creature* mandokir = ObjectAccessor::GetCreature(*me, _mandokirGUID))
                    mandokir->SetFacingTo(MandokirFinaleSpot.GetOrientation());
                MandokirSay(SAY_MANDOKIR_HELLO, player);
                break;
            case 6: ShadeSay(SAY_SHADE_POSSESSIONS, player); break;
            case 7: MandokirSay(SAY_MANDOKIR_CARE, player); break;
            case 8: MandokirSay(SAY_MANDOKIR_CAGE, player); break;
            case 9: ShadeSay(SAY_SHADE_MEDDLING_WORM, player); break;
            case 10:
                // Jindo Blast 2 -> 80194 Ride Vehicle Seat 3 (bp 3: seat index 2, not hidden): her rider shows above her. The Shade casts
                // 80191 for its visual (its force-cast is prevented by spell_stv_be_raptor_jindo_blast); the seat change is done here
                if (Creature* shade = ObjectAccessor::GetCreature(*me, _shadeGUID))
                    shade->CastSpell(me, SPELL_JINDO_BLAST_2, true);
                if (player->GetVehicleBase() == me)
                {
                    _changingSeat = true;
                    player->ChangeSeat(2);
                    _changingSeat = false;
                }
                break;
            case 11: ShadeSay(SAY_SHADE_GUTS, player); break;
            case 12: CreditEscape(player); break;
            case 13:
                CreditEscape(player);
                _ending = true;
                DespawnMandokir();
                EndVision(player);
                break;
            default:
                break;
        }
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    ObjectGuid _shadeGUID;
    ObjectGuid _mandokirGUID;
    uint32 _netTime = 0;
    uint32 _waterTime = 0;
    uint32 _sceneStep = 0;
    bool _seated = false;
    bool _ending = false;
    bool _safe = false;
    bool _scene = false;
    bool _credited = false;
    bool _changingSeat = false;
};

// Shade of the Hexxer 42884: stands on his stairs in phase 235 for the scene; passive (IMMUNE_TO_PC | IMMUNE_TO_NPC in the template)
struct npc_stv_be_raptor_shade : public ScriptedAI
{
    npc_stv_be_raptor_shade(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override { me->SetReactState(REACT_PASSIVE); }
    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void UpdateAI(uint32 /*diff*/) override { }
};

/*######
## The elder raptors: Tan'shang 42881, Tenjiyu 42882, Chiyu 42883 (phase 235)
## Their lesson is offered only to a player riding a Be Raptor hatchling, in order, and not while a troll chases her (comment
## 2010-11-28 reply). Tan'shang: Eat Through Net; Tenjiyu: "I'll go get you some food" (tutorial), then with the Raptor Food Pouch
## "I've brought some food for you." -> menu 11669 -> Light Tiki Fire (the pouch goes); Chiyu: Drop Skull. Each credits its objective,
## whispers its tutorial (bt 42853-42856) and adds the ability to her bar at once.
######*/

enum ElderActions
{
    ACTION_TAN_SHANG_LEARN              = GOSSIP_ACTION_INFO_DEF + 10,
    ACTION_TENJIYU_ASK                  = GOSSIP_ACTION_INFO_DEF + 11,
    ACTION_TENJIYU_FOOD                 = GOSSIP_ACTION_INFO_DEF + 12,
    ACTION_TENJIYU_LEARN                = GOSSIP_ACTION_INFO_DEF + 13,
    ACTION_CHIYU_LEARN                  = GOSSIP_ACTION_INFO_DEF + 14,
};

class npc_stv_be_raptor_elder : public CreatureScript
{
public:
    npc_stv_be_raptor_elder() : CreatureScript("npc_stv_be_raptor_elder") { }

    bool OnGossipHello(Player* player, Creature* creature) override
    {
        Creature* hatchling = GetBeRaptorHatchling(player);
        uint32 const quest = BeRaptorQuest(player);
        if (hatchling && quest && !IsChased(hatchling))
        {
            switch (creature->GetEntry())
            {
                case NPC_TAN_SHANG:
                    if (!BeRaptorDone(player, quest, 0))
                        player->ADD_GOSSIP_ITEM_DB(MENU_TAN_SHANG, 0, GOSSIP_SENDER_MAIN, ACTION_TAN_SHANG_LEARN);
                    break;
                case NPC_TENJIYU:
                    if (BeRaptorDone(player, quest, 0) && !BeRaptorDone(player, quest, 1))
                    {
                        if (player->HasItemCount(ITEM_RAPTOR_FOOD_POUCH))
                            player->ADD_GOSSIP_ITEM_DB(MENU_TENJIYU, 1, GOSSIP_SENDER_MAIN, ACTION_TENJIYU_FOOD);
                        else
                            player->ADD_GOSSIP_ITEM_DB(MENU_TENJIYU, 0, GOSSIP_SENDER_MAIN, ACTION_TENJIYU_ASK);
                    }
                    break;
                case NPC_CHIYU:
                    if (BeRaptorDone(player, quest, 1) && !BeRaptorDone(player, quest, 2))
                        player->ADD_GOSSIP_ITEM_DB(MENU_CHIYU, 0, GOSSIP_SENDER_MAIN, ACTION_CHIYU_LEARN);
                    break;
                default:
                    break;
            }
        }

        player->SEND_GOSSIP_MENU(player->GetGossipTextId(creature), creature->GetGUID());
        return true;
    }

    bool OnGossipSelect(Player* player, Creature* creature, uint32 /*sender*/, uint32 action) override
    {
        player->PlayerTalkClass->ClearMenus();

        Creature* hatchling = GetBeRaptorHatchling(player);
        uint32 const quest = BeRaptorQuest(player);
        if (!hatchling || !quest || IsChased(hatchling))
        {
            player->CLOSE_GOSSIP_MENU();
            return true;
        }

        switch (action)
        {
            case ACTION_TAN_SHANG_LEARN:
                if (!BeRaptorDone(player, quest, 0))
                    Teach(player, creature, hatchling, NPC_TAN_SHANG, 1, SAY_RAPTOR_TUTORIAL);
                break;
            case ACTION_TENJIYU_ASK:
                sCreatureTextMgr->SendChat(creature, SAY_RAPTOR_TUTORIAL, player);
                break;
            case ACTION_TENJIYU_FOOD:
                if (player->HasItemCount(ITEM_RAPTOR_FOOD_POUCH))
                {
                    player->ADD_GOSSIP_ITEM_DB(MENU_TENJIYU_THANKS, 0, GOSSIP_SENDER_MAIN, ACTION_TENJIYU_LEARN);
                    player->SEND_GOSSIP_MENU(player->GetGossipTextId(MENU_TENJIYU_THANKS, creature), creature->GetGUID());
                    return true;
                }
                break;
            case ACTION_TENJIYU_LEARN:
                if (BeRaptorDone(player, quest, 0) && !BeRaptorDone(player, quest, 1) && player->HasItemCount(ITEM_RAPTOR_FOOD_POUCH))
                {
                    player->DestroyItemCount(ITEM_RAPTOR_FOOD_POUCH, 1, true);
                    Teach(player, creature, hatchling, NPC_TENJIYU, 2, SAY_TENJIYU_FIRE_TUTORIAL);
                }
                break;
            case ACTION_CHIYU_LEARN:
                if (BeRaptorDone(player, quest, 1) && !BeRaptorDone(player, quest, 2))
                    Teach(player, creature, hatchling, NPC_CHIYU, 3, SAY_RAPTOR_TUTORIAL);
                break;
            default:
                break;
        }

        player->CLOSE_GOSSIP_MENU();
        return true;
    }

private:
    static void Teach(Player* player, Creature* raptor, Creature* hatchling, uint32 credit, uint8 slot, uint8 tutorial)
    {
        player->KilledMonsterCredit(credit);
        sCreatureTextMgr->SendChat(raptor, tutorial, player);
        for (uint8 i = 0; i <= slot && i < 4; ++i)
            hatchling->m_spells[i] = BeRaptorBar[i];
        player->VehicleSpellInitialize();
    }
};

// Gurubashi Brazier 204111 / Giant Skullpile 204113 (type 22): used from the hatchling's control seat, whose flags lack CAN_ATTACK,
// GameObject::Use's untriggered cast would fail SpellInfo::CheckVehicle ("You can't do that right now"). For the rider of a Be Raptor
// hatchling the object's spell is cast here with only the vehicle check skipped (item room, maxcount 1 etc. still apply); anyone
// else (a GM: nobody else sees the phase-235 objects) gets the core's use.
struct go_stv_be_raptor_spellcaster : public GameObjectAI
{
    go_stv_be_raptor_spellcaster(GameObject* go) : GameObjectAI(go) { }

    bool OnGossipHello(Player* player, bool /*isUse*/) override
    {
        if (!GetBeRaptorHatchling(player) || !BeRaptorQuest(player))
            return false;
        if (me->IsAtInteractDistance(player))
            player->CastSpell(player, me->GetEntry() == GO_GURUBASHI_BRAZIER ? SPELL_CREATE_BURNING_TWIG : SPELL_CREATE_GURUBASHI_SKULL,
                TRIGGERED_IGNORE_CASTER_MOUNTED_OR_ON_VEHICLE);
        return true;
    }
};

// 80191 Be Raptor: Jindo Blast 2, cast by the Shade in the finale for its visual only: the force-cast of 80194 is prevented (the scene
// moves the rider to seat index 2 itself)
class spell_stv_be_raptor_jindo_blast : public SpellScript
{
    PrepareSpellScript(spell_stv_be_raptor_jindo_blast);

    void PreventForceCast(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_stv_be_raptor_jindo_blast::PreventForceCast, EFFECT_0, SPELL_EFFECT_FORCE_CAST);
    }
};

// The rider of a hatchling that casts from its bar
static Player* HatchlingRider(Unit* caster)
{
    if (Vehicle* kit = caster->GetVehicleKit())
        if (Unit* passenger = kit->GetPassenger(0))
            return passenger->ToPlayer();
    return nullptr;
}

// 80046 Light Tiki Fire, cast from the hatchling's bar: its reagent (the Burning Twig, 58250, which the player holds) is checked and
// taken here (a creature caster skips the core's reagent check); the dummy aura goes on the nearest tiki bunny within 11 yd that is
// not already burning, and its three guards come running
class spell_stv_be_raptor_light_tiki_fire : public SpellScript
{
    PrepareSpellScript(spell_stv_be_raptor_light_tiki_fire);

    // A tiki not burning, or whose guards have gone back (the 30 s fire outlasts their 15 s)
    Creature* FindTiki()
    {
        std::list<Creature*> tikis;
        GetCaster()->GetCreatureListWithEntryInGrid(tikis, NPC_ZG_TIKI, 11.0f);
        Creature* best = nullptr;
        for (Creature* tiki : tikis)
            if (tiki->IsAlive() && (!tiki->GetAura(SPELL_LIGHT_TIKI_FIRE) || tiki->GetAura(SPELL_LIGHT_TIKI_FIRE)->GetDuration() < 15000) && (!best || GetCaster()->GetExactDist(tiki) < GetCaster()->GetExactDist(best)))
                best = tiki;
        return best;
    }

    SpellCastResult CheckCast()
    {
        Player* rider = HatchlingRider(GetCaster());
        if (!rider || !rider->HasItemCount(ITEM_BURNING_TWIG))
            return SPELL_FAILED_REAGENTS;
        Creature* tiki = FindTiki();
        if (!tiki)
            return SPELL_FAILED_REQUIRES_SPELL_FOCUS;
        _tikiGUID = tiki->GetGUID();    // the same tiki is hit and distracted (no second search in the same tick)
        return SPELL_CAST_OK;
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.clear();
        if (Creature* tiki = ObjectAccessor::GetCreature(*GetCaster(), _tikiGUID))
            targets.push_back(tiki);
    }

    void HandleAfterCast()
    {
        Player* rider = HatchlingRider(GetCaster());
        if (rider)
            rider->DestroyItemCount(ITEM_BURNING_TWIG, 1, true);

        if (Creature* tiki = ObjectAccessor::GetCreature(*GetCaster(), _tikiGUID))
        {
            tiki->AddAura(SPELL_LIGHT_TIKI_FIRE, tiki);    // refresh: a relit fire burns its full time
            DistractGuards(tiki, rider);
        }
    }

    ObjectGuid _tikiGUID;

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_stv_be_raptor_light_tiki_fire::CheckCast);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_stv_be_raptor_light_tiki_fire::FilterTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENTRY);
        AfterCast += SpellCastFn(spell_stv_be_raptor_light_tiki_fire::HandleAfterCast);
    }
};

// 80049 Drop Skull, cast from the hatchling's bar: the Gurubashi Skull (58251, the player's) is checked and taken here
class spell_stv_be_raptor_drop_skull : public SpellScript
{
    PrepareSpellScript(spell_stv_be_raptor_drop_skull);

    SpellCastResult CheckCast()
    {
        Player* rider = HatchlingRider(GetCaster());
        return rider && rider->HasItemCount(ITEM_GURUBASHI_SKULL) ? SPELL_CAST_OK : SPELL_FAILED_REAGENTS;
    }

    void HandleAfterCast()
    {
        if (Player* rider = HatchlingRider(GetCaster()))
            rider->DestroyItemCount(ITEM_GURUBASHI_SKULL, 1, true);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_stv_be_raptor_drop_skull::CheckCast);
        AfterCast += SpellCastFn(spell_stv_be_raptor_drop_skull::HandleAfterCast);
    }
};
/*######
## Priestess Hu'rala 42812 (Bambala) and Priestess Thaalia 44017 (Fort Livingston)
## Menus 11661 / 11785: option 0 "I am ready for the Mind Vision ritual" while See Raptor is in progress, option 1 "I am ready for the
## Mind Control ritual" while Be Raptor is (wiki; TDB 11785 opt 1) - each starts its vision. Nothing starts for a player already in
## a vision, on a vehicle or in combat.
######*/

enum PriestessActions
{
    ACTION_RITUAL_MIND_VISION           = GOSSIP_ACTION_INFO_DEF + 1,
    ACTION_RITUAL_MIND_CONTROL          = GOSSIP_ACTION_INFO_DEF + 2,
};

class npc_stranglethorn_priestess_hurala : public CreatureScript
{
public:
    npc_stranglethorn_priestess_hurala() : CreatureScript("npc_stranglethorn_priestess_hurala") { }

    bool OnGossipHello(Player* player, Creature* creature) override
    {
        if (creature->IsQuestGiver())
            player->PrepareQuestMenu(creature->GetGUID());

        uint32 menu = player->GetDefaultGossipMenuForSource(creature);
        if (player->GetQuestStatus(QUEST_SEE_RAPTOR_H) == QUEST_STATUS_INCOMPLETE || player->GetQuestStatus(QUEST_SEE_RAPTOR_A) == QUEST_STATUS_INCOMPLETE)
            player->ADD_GOSSIP_ITEM_DB(menu, 0, GOSSIP_SENDER_MAIN, ACTION_RITUAL_MIND_VISION);
        if (BeRaptorQuest(player))
            player->ADD_GOSSIP_ITEM_DB(menu, 1, GOSSIP_SENDER_MAIN, ACTION_RITUAL_MIND_CONTROL);

        player->SEND_GOSSIP_MENU(player->GetGossipTextId(creature), creature->GetGUID());
        return true;
    }

    bool OnGossipSelect(Player* player, Creature* /*creature*/, uint32 /*sender*/, uint32 action) override
    {
        player->PlayerTalkClass->ClearMenus();
        player->CLOSE_GOSSIP_MENU();

        if (IsInVision(player) || player->IsInCombat() || !player->IsAlive())
            return true;

        switch (action)
        {
            case ACTION_RITUAL_MIND_VISION:
                if (player->GetQuestStatus(QUEST_SEE_RAPTOR_H) == QUEST_STATUS_INCOMPLETE || player->GetQuestStatus(QUEST_SEE_RAPTOR_A) == QUEST_STATUS_INCOMPLETE)
                    BeginSeeRaptor(player);
                break;
            case ACTION_RITUAL_MIND_CONTROL:
                if (BeRaptorQuest(player))
                    BeginBeRaptor(player);
                break;
            default:
                break;
        }
        return true;
    }
};

// 82404 See Raptor: Teleport Out Master - effect 0 (bp 82401) is the Horde's, effect 1 (bp 82399) the Alliance's; effect 2 triggers
// 84089, which is not in the 5.4.8 DBC (server-side): prevented
class spell_stv_see_raptor_teleport_out_master : public SpellScript
{
    PrepareSpellScript(spell_stv_see_raptor_teleport_out_master);

    void HandleDummy(SpellEffIndex effIndex)
    {
        Player* player = GetHitUnit() ? GetHitUnit()->ToPlayer() : nullptr;
        if (!player)
            return;

        bool const horde = player->GetTeam() == HORDE;
        if (effIndex == EFFECT_0 && horde)
            player->CastSpell(player, SPELL_TELEPORT_OUT_H, true);
        else if (effIndex == EFFECT_1 && !horde)
            player->CastSpell(player, SPELL_TELEPORT_OUT_A, true);
    }

    void PreventTrigger(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_stv_see_raptor_teleport_out_master::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
        OnEffectHitTarget += SpellEffectFn(spell_stv_see_raptor_teleport_out_master::HandleDummy, EFFECT_1, SPELL_EFFECT_DUMMY);
        OnEffectLaunch += SpellEffectFn(spell_stv_see_raptor_teleport_out_master::PreventTrigger, EFFECT_2, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectLaunchTarget += SpellEffectFn(spell_stv_see_raptor_teleport_out_master::PreventTrigger, EFFECT_2, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectHitTarget += SpellEffectFn(spell_stv_see_raptor_teleport_out_master::PreventTrigger, EFFECT_2, SPELL_EFFECT_TRIGGER_SPELL);
    }
};

// A relog mid-vision (the vehicle and the actors go with the logout; the phase auras are DONT_SAVE), a crash, or a player who walked
// in and logged out there: with a vision quest in the log, a player inside the walls is moved out to the priestess 3 s after the
// login (not from OnLogin itself: the client is still loading). Ours. Players without those quests (level-85s on their way to the
// dungeon portal) are left alone.
class player_stv_zg_visions : public PlayerScript
{
public:
    player_stv_zg_visions() : PlayerScript("player_stv_zg_visions") { }

    void OnLogin(Player* player) override
    {
        if (player->GetVehicle())
            return;

        StripVisionAuras(player);

        if (player->IsGameMaster() || !InVisionArea(player) || !HoldsVisionQuest(player))
            return;

        MoveOutLater(player);
    }

    // Back on map 0 from an instance or battleground taken during a vision: the entry point saved inside the walls (BR-14)
    void OnMapChanged(Player* player) override
    {
        if (player->GetMapId() != MAP_EASTERN_KINGDOMS || player->GetVehicle() || player->IsGameMaster() || !InVisionArea(player) || !HoldsVisionQuest(player))
            return;
        StripVisionAuras(player);
        MoveOutLater(player);
    }

private:
    static void MoveOutLater(Player* player)
    {
        player->m_Events.AddLambdaEventAtOffset([player]()
        {
            if (!player->IsInWorld() || player->GetSession()->PlayerLogout() || player->GetVehicle())
                return;
            if (InVisionArea(player) && HoldsVisionQuest(player))
                TeleportOutNow(player);
        }, 3000);
    }
};

void AddSC_stranglethorn_zg_visions()
{
    new creature_script<npc_stv_see_raptor_hatchling>("npc_stv_see_raptor_hatchling");
    new creature_script<npc_stv_see_raptor_mandokir>("npc_stv_see_raptor_mandokir");
    new creature_script<npc_stv_be_raptor_troll>("npc_stv_be_raptor_troll");
    new creature_script<npc_stv_be_raptor_hatchling>("npc_stv_be_raptor_hatchling");
    new creature_script<npc_stv_be_raptor_shade>("npc_stv_be_raptor_shade");
    new npc_stv_be_raptor_elder();
    new spell_script<spell_stv_be_raptor_light_tiki_fire>("spell_stv_be_raptor_light_tiki_fire");
    new spell_script<spell_stv_be_raptor_drop_skull>("spell_stv_be_raptor_drop_skull");
    new spell_script<spell_stv_be_raptor_jindo_blast>("spell_stv_be_raptor_jindo_blast");
    RegisterGameObjectAI(go_stv_be_raptor_spellcaster);
    new npc_stranglethorn_priestess_hurala();
    new spell_script<spell_stv_see_raptor_teleport_out_master>("spell_stv_see_raptor_teleport_out_master");
    new player_stv_zg_visions();
}
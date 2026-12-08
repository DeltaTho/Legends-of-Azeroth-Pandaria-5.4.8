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
#include "GameObject.h"
#include "Item.h"
#include "Log.h"
#include "ObjectAccessor.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "TaskScheduler.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include <list>
#include <mutex>
#include <tuple>
#include <unordered_map>

// Kezan (map 648) creature scripts.
//
// Quest 14071 "Rolling with my Homies": the player summons the Hot Rod 34840
// ("Keys to the Hot Rod", item 46856, spell 66393) and drives it past Izzy
// 34890, Ace 34892 and Gobber 34954. Each one then summons its SUMMON-flagged
// copy (34959/34957/34958) onto the player, which gives the objective credit
// and boards a rear seat of the Hot Rod.
//
// Ported from the GPL-licensed AshamaneCore kezan.cpp
// (npc_hot_rod_rolling_my_homies / npc_homies / npc_homies_summon /
// spell_radio) and adapted to this core; see
// the substitutions. The key
// fix over the old npc_original_hot_rod: CreatureAI::OnCharmed disables the
// AI as soon as the driver charms the vehicle, so PassengerBoarded never ran.
//
// spell_klaxon (61178) is not ported as its own class: 61178 is already bound to
// spell_wintergrasp_grab_passenger, whose homie branch (below) dispatches
// ACTION_GRAB_PASSENGER to npc_homies for caster 34840. The car really honks
// with 66298 ("Honk Horn"), which is a plain creature spell and needs no script.

enum QuestRollingMyHomies
{
    QUEST_ROLLING_WITH_MY_HOMIES            = 14071,
    OBJECTIVE_HOT_ROD_STARTED               = 265515, // 48323, credited by the keys' 66393
    OBJECTIVE_IZZY_PICKED_UP                = 265516,
    OBJECTIVE_ACE_PICKED_UP                 = 265517,
    OBJECTIVE_GOBBER_PICKED_UP              = 265518,

    NPC_HOT_ROD                             = 34840,

    NPC_IZZY                                = 34890,
    NPC_ACE                                 = 34892,
    NPC_GOBBER                              = 34954,

    NPC_IZZY_SUMMON                         = 34959,
    NPC_ACE_SUMMON                          = 34957,
    NPC_GOBBER_SUMMON                       = 34958,

    SPELL_GENERIC_INVISIBILITY_DETECTION_1  = 49416,
    SPELL_GENERIC_INVISIBILITY_DETECTION_2  = 49417,
    SPELL_GENERIC_INVISIBILITY_DETECTION_3  = 60922,

    SPELL_SUMMON_ACE                        = 66597,
    SPELL_SUMMON_GOBBER                     = 66599,
    SPELL_SUMMON_IZZY                       = 66600,

    SPELL_RESUMMON_ACE                      = 66644,
    SPELL_RESUMMON_GOBBER                   = 66645,
    SPELL_RESUMMON_IZZY                     = 66646,

    SPELL_HOT_ROD_KNOCKBACK                 = 66301,

    SOUND_HOT_ROD_RADIO                     = 23406,

    ACTION_HOMIES_ENTER_VEHICLE             = 1,

    // #207: dispatched by zone_wintergrasp.cpp's spell_wintergrasp_grab_passenger
    // (spell 61178 "Grab Passenger", Hot Rod vehicle bar) to npc_homies. That file
    // repeats the value as a file-local constant - keep the two in sync.
    ACTION_GRAB_PASSENGER                   = 2,
};

// #207: 66301 "...Hot Rod - Knockback" (12 yd) is design intent, not a bug -
// AshamaneCore's npc_citoyen_gob (kezan.cpp:768-801)
// makes the citizen/looter crowd react to it, and it is part of quest 14121. An
// unfiltered 4 Hz cast pushed the quest NPCs around (the homies and Megs all sit
// inside 12 yd, further out than the 10 yd proximity pickup radius), so it was OFF
// until npc_citoyen_gob was ported.
// #438: npc_citoyen_gob is ported below (KezanGoblin::npc_citoyen_gob), so the cast
// is back ON.
// Kezan K-C1 (E3): no longer only during "Robbing Hoods" (14121): the car knocks the
// citizens aside whenever it drives forward (Wowhead 14071 comments 2010-12-11 [+44]
// "run over citizens", 2011-01-04 [+9]). The cone is limited to the Kezan Citizens
// 35063/35075 and the Hired Looters 35234 by conditions (source 13, 66301), so Megs,
// the homies and other players are not pushed any more.
static bool const HOT_ROD_KNOCKBACK_ENABLED = true;

// Kezan K-C1 (E1): Ace, Gobber and Izzy as followers between "Rolling with my Homies"
// (14071) and "Do it Yourself" (14070). Sources: Wowhead 14071 comment 2010-12-08 [+4]
// ("Ace, Gobber & Izzy will become your companions until you turn in the quest Do It
// Yourself. Gobber will assist you with most of the beat-downs ... Once you turn in Do It
// Yourself they will disappear leaving you the Keys to the Hot Rod"); wiki 14070 (Sassy:
// "you three make sure you tag along"; Ace and Izzy's lines during the beat-downs) and
// 24503 (Ace and Izzy after Deathwing). Retail did it with RewardSpell 66607 / 91182,
// which are not in the 5.4.8 Spell.dbc: the mechanism below is ours.
// npc_homies_summon (34957/34959) is also used on the Lost Isles (lovolc_npc_chariot
// seats them from m_Controlled): everything new is limited to zone 4737 and the Kezan
// quest states, so the Lost Isles copies behave as before.
enum KezanHomieFollowers
{
    MAP_KEZAN                               = 648,
    ZONE_KEZAN                              = 4737,
    QUEST_DO_IT_YOURSELF                    = 14070,

    NPC_BRUNO_FLAMERETARDANT                = 34835,
    NPC_FRANKIE_GEARSLIPPER                 = 34876,
    NPC_JACK_THE_HAMMER                     = 34877,
    NPC_SUDSY_MAGEE                         = 34878,

    SPELL_STOP_PLAYING_CURRENT_MUSIC        = 90247, // triggered by 66611 "Hot Rod - Exit Spell" in retail

    TALK_HOMIE_DEADBEAT                     = 0,     // creature_text 34957/34958/34959 group 0, TextRange 5
    TALK_HOMIE_DEATHWING                    = 1,     // 34957/34959 group 1

    ACTION_HOMIES_DEATHWING_LINES           = 3,
};

float const HOMIE_FOLLOW_DIST           = 2.5f;
float const HOMIE_RESUMMON_RANGE        = 100.0f; // a copy further away (teleport, resurrection) is replaced
float const HOMIE_DEADBEAT_RANGE        = 40.0f;
float const HOMIE_SURRENDER_HEALTH_PCT  = 31.0f;  // the deadbeats give up at 30 % (SAI): the player lands that blow
uint32 const HOMIE_CHECK_INTERVAL       = 500;
uint32 const HOMIE_WATCH_INTERVAL       = 2000;

// The three summon entries in seat order (34957 Ace, 34958 Gobber, 34959 Izzy).
static uint32 const kezanHomieEntries[3] = { 34957, 34958, 34959 };

// 14071 rewarded and 14070 not: the homies walk with the player (and ride along in the Hot Rod).
static bool IsKezanHomieFollowState(Player* player)
{
    return player->GetZoneId() == ZONE_KEZAN &&
        player->GetQuestStatus(14071 /*QUEST_ROLLING_WITH_MY_HOMIES*/) == QUEST_STATUS_REWARDED &&
        player->GetQuestStatus(QUEST_DO_IT_YOURSELF) != QUEST_STATUS_REWARDED;
}

// From the first pickup (14071 taken) until 14070 is handed in.
static bool IsKezanHomieRideAlongState(Player* player)
{
    return player->GetZoneId() == ZONE_KEZAN &&
        player->GetQuestStatus(14071 /*QUEST_ROLLING_WITH_MY_HOMIES*/) != QUEST_STATUS_NONE &&
        player->GetQuestStatus(QUEST_DO_IT_YOURSELF) != QUEST_STATUS_REWARDED;
}

static bool IsKezanDeadbeat(Unit const* unit)
{
    if (!unit || unit->GetTypeId() != TYPEID_UNIT)
        return false;

    switch (unit->GetEntry())
    {
        case NPC_BRUNO_FLAMERETARDANT:
        case NPC_FRANKIE_GEARSLIPPER:
        case NPC_JACK_THE_HAMMER:
        case NPC_SUDSY_MAGEE:
            return true;
        default:
            return false;
    }
}

// The player's homie copies (minions) of one entry, map-wide: a near teleport leaves them behind.
static std::list<Creature*> GetKezanHomieMinions(Player* player, uint32 entry)
{
    std::list<Creature*> homies;
    player->GetAllMinionsByEntry(homies, entry);
    return homies;
}

static void DismissKezanHomies(Player* player)
{
    std::list<Creature*> homies;
    for (uint32 entry : kezanHomieEntries)
        player->GetAllMinionsByEntry(homies, entry);

    for (Creature* homie : homies)
        homie->ToTempSummon()->UnSummon();
}

// summon entry -> { Hot Rod seat, resummon spell }
std::unordered_map<uint32, std::tuple<int8, uint32>> const seatPerHomie =
{
    { NPC_ACE_SUMMON,       { 1, SPELL_RESUMMON_ACE }       },
    { NPC_GOBBER_SUMMON,    { 2, SPELL_RESUMMON_GOBBER }    },
    { NPC_IZZY_SUMMON,      { 3, SPELL_RESUMMON_IZZY }      },
};

// in-world homie entry -> { quest objective, summon spell, invisibility detection spell }
std::unordered_map<uint32, std::tuple<uint32, uint32, uint32>> const objectiveAndSpellsPerHomie =
{
    { NPC_ACE,      { OBJECTIVE_ACE_PICKED_UP,      SPELL_SUMMON_ACE,       SPELL_GENERIC_INVISIBILITY_DETECTION_1 } },
    { NPC_GOBBER,   { OBJECTIVE_GOBBER_PICKED_UP,   SPELL_SUMMON_GOBBER,    SPELL_GENERIC_INVISIBILITY_DETECTION_2 } },
    { NPC_IZZY,     { OBJECTIVE_IZZY_PICKED_UP,     SPELL_SUMMON_IZZY,      SPELL_GENERIC_INVISIBILITY_DETECTION_3 } },
};

// The player's own homie summon of the given entry, if one is nearby. Searched
// by summoner rather than through m_Controlled, so it works whether the summon
// spell makes a minion or a plain temporary summon.
static Creature* FindHomieSummon(Player* player, uint32 entry)
{
    std::list<Creature*> summons;
    player->GetCreatureListWithEntryInGrid(summons, entry, 50.0f);
    for (Creature* summon : summons)
        if (summon->IsSummon() && summon->IsAlive() && summon->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
            return summon;

    return nullptr;
}

struct npc_sister_goldskimmer : public ScriptedAI
{
    npc_sister_goldskimmer(Creature* creature) : ScriptedAI(creature) { }

    void MoveInLineOfSight(Unit* who) override
    {
        if (who->GetTypeId() == TYPEID_PLAYER && me->IsFriendlyTo(who) && me->isInFrontInMap(who, 7) && !who->HasAura(74973))
        {
            Talk(0, who);
            me->CastSpell(who, 74973, true);
        }
    }

    // K-C1 (K-Q M6 / KA F-16): her "Learning the Word" (14009) accept line, BroadcastText 49030 (creature_text group 1),
    // as the other Kezan trainers say theirs on accept.
    void OnQuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == 14009)
            Talk(1, player);
    }
};

// 14071
class quest_rolling_with_my_homies : public QuestScript
{
public:
    quest_rolling_with_my_homies() : QuestScript("quest_rolling_with_my_homies") { }

    void OnQuestStatusChange(Player* player, Quest const* /*quest*/, QuestStatus /*oldStatus*/, QuestStatus newStatus) override
    {
        if (newStatus == QUEST_STATUS_INCOMPLETE)
        {
            player->CastSpell(player, SPELL_GENERIC_INVISIBILITY_DETECTION_1, true);
            player->CastSpell(player, SPELL_GENERIC_INVISIBILITY_DETECTION_2, true);
            player->CastSpell(player, SPELL_GENERIC_INVISIBILITY_DETECTION_3, true);
        }
        // K-C1 (E1): abandoned - the picked-up homies leave (they would otherwise stand or ride on, uncredited).
        else if (newStatus == QUEST_STATUS_NONE && player->GetZoneId() == ZONE_KEZAN)
            DismissKezanHomies(player);
    }
};

// 34840
struct npc_hot_rod_rolling_my_homies : public ScriptedAI
{
    npc_hot_rod_rolling_my_homies(Creature* creature) : ScriptedAI(creature) { }

    // Keep the AI running while the driver charms the vehicle, otherwise
    // Vehicle::AddPassenger skips PassengerBoarded.
    void OnCharmed(bool /*apply*/) override { }

    void AttackStart(Unit* /*who*/) override { }
    void EnterCombat(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        scheduler.Update(diff);
    }

    void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
    {
        if (!me->IsSummon())
            return;

        Player* player = who->ToPlayer();
        if (!player)
            return;

        if (!apply)
        {
            // K-C1 (E1): the driver gets out - retail's exit spell 66611 triggers 90247 "Generic - Stop
            // Playing Current Music" on him (a DUMMY: whether the client stops the radio is client-side).
            // The homies dropped from the rear seats walk on with him (npc_homies_summon).
            player->CastSpell(player, SPELL_STOP_PLAYING_CURRENT_MUSIC, true);
            return;
        }

        // Knock citizens aside while driving forward. The task holds the GUID,
        // not the Player*, and stops once the driver is gone or out of the seat.
        // K-C1 (E3): at any time, not only during 14121 (see HOT_ROD_KNOCKBACK_ENABLED above).
        if (HOT_ROD_KNOCKBACK_ENABLED)
        {
            ObjectGuid driverGuid = player->GetGUID();
            scheduler.CancelAll();
            scheduler.Schedule(Milliseconds(250), [this, driverGuid](TaskContext context)
            {
                Player* driver = ObjectAccessor::GetPlayer(*me, driverGuid);
                if (!driver || driver->GetVehicleBase() != me)
                    return;

                if (me->m_movementInfo.HasMovementFlag(MOVEMENTFLAG_FORWARD))
                    driver->CastSpell(driver, SPELL_HOT_ROD_KNOCKBACK, true);

                context.Repeat();
            });
        }

        // Homies already picked up ride along again; after the quest they are resummoned.
        // K-C1 (E1): the player's own copies are looked up map-wide (they follow him on foot now), and
        // they are resummoned only until "Do it Yourself" (14070) is handed in - after it they are gone.
        for (auto const& itr : seatPerHomie)
        {
            // A copy left more than 100 yd away is replaced, not pulled across the map (review M4).
            Creature* homie = nullptr;
            for (Creature* minion : GetKezanHomieMinions(player, itr.first))
            {
                if (minion->IsAlive() && !homie && minion->IsWithinDistInMap(player, HOMIE_RESUMMON_RANGE))
                    homie = minion;
                else
                    minion->ToTempSummon()->UnSummon();
            }

            if (!homie)
                homie = FindHomieSummon(player, itr.first);

            if (homie)
                homie->AI()->DoAction(ACTION_HOMIES_ENTER_VEHICLE);
            else if (IsKezanHomieFollowState(player))
                player->CastSpell(player, std::get<1>(itr.second), true);
        }
    }

private:
    TaskScheduler scheduler;
};

// 66299
class spell_radio : public SpellScript
{
    PrepareSpellScript(spell_radio);

    void HandleOnHit()
    {
        if (Unit* owner = GetCaster()->GetCharmerOrOwner())
            if (Player* player = owner->ToPlayer())
                GetCaster()->PlayDistanceSound(SOUND_HOT_ROD_RADIO, player);
    }

    void Register() override
    {
        OnHit += SpellHitFn(spell_radio::HandleOnHit);
    }
};

// 34892 Ace
// 34954 Gobber
// 34890 Izzy
struct npc_homies : public ScriptedAI
{
    npc_homies(Creature* creature) : ScriptedAI(creature) { }

    void MoveInLineOfSight(Unit* who) override
    {
        // K-C1 coverage 1.1: on foot too, once the car is started. Wowhead 14071 2010-12-07 [+4] "You do have to start
        // the car, but do not need to be in it to pick up"; 2012-11-23 [+4] Gobber only came along once she got out
        // and went up to him. The homies have no npcflag or spellclick in either TDB, so "clicking" him is walking up
        // to him: a player on foot within 10 yd who has started the car once (objective 265515 "Hot Rod used", credit
        // 48323 from 66393) picks the homie up; the copy then walks with him (npc_homies_summon) and boards when he
        // gets back into the car. (Delta review D-W1: the Hot Rod itself is gone ~1 ms after he gets out - a minion
        // vehicle is despawned on exit - so the car cannot be the test.)
        Player* walker = who->ToPlayer();
        if (walker && !walker->GetVehicle())
        {
            if (me->GetDistance(walker) <= 10.0f && walker->GetQuestStatus(QUEST_ROLLING_WITH_MY_HOMIES) == QUEST_STATUS_INCOMPLETE &&
                walker->GetQuestObjectiveCounter(OBJECTIVE_HOT_ROD_STARTED))
                PickUp(walker);
            return;
        }

        // Notified either by the Hot Rod itself or by the player riding it.
        Unit* hotRod = who->GetEntry() == NPC_HOT_ROD ? who : who->GetVehicleBase();
        if (!hotRod || hotRod->GetEntry() != NPC_HOT_ROD || !hotRod->GetVehicleKit())
            return;

        Unit* driver = hotRod->GetVehicleKit()->GetPassenger(0);
        if (!driver)
            return;

        Player* player = driver->ToPlayer();
        if (!player)
            return;

        if (me->GetDistance(player) > 10.0f)
            return;

        PickUp(player);
    }

    // #207: 61178 "Grab Passenger" from the Hot Rod's vehicle bar, dispatched by
    // zone_wintergrasp.cpp's spell_wintergrasp_grab_passenger (it cannot seat the
    // homie itself: the objective is credited by the SUMMON-flagged copy, not by
    // the in-world one). Same effect as the 10 yd proximity pickup above, minus
    // the range gate - the button is its long-range version. 61178 reaches 150 yd.
    void DoAction(int32 action) override
    {
        if (action != ACTION_GRAB_PASSENGER)
            return;

        std::list<Creature*> hotRods;
        me->GetCreatureListWithEntryInGrid(hotRods, NPC_HOT_ROD, 150.0f);
        for (Creature* hotRod : hotRods)
        {
            Vehicle* kit = hotRod->GetVehicleKit();
            if (!kit)
                continue;

            Unit* driver = kit->GetPassenger(0);
            if (!driver)
                continue;

            if (Player* player = driver->ToPlayer())
            {
                PickUp(player);
                return;
            }
        }
    }

private:
    // Reveal this homie and summon the copy that takes the objective credit and
    // boards a rear seat (npc_homies_summon). No-op once credited.
    void PickUp(Player* player)
    {
        if (player->GetQuestStatus(QUEST_ROLLING_WITH_MY_HOMIES) != QUEST_STATUS_INCOMPLETE)
            return;

        // K-C1 walk K1-M3: only a homie the player can see (quest invisibility 66403-66405 vs his detection,
        // spell_area by area) can be picked up - Ace is not taken from outside Bilgewater Port.
        if (!player->CanSeeOrDetect(me))
            return;

        uint32 objectiveId, summonSpell, invisibilityDetectionSpell;
        std::tie(objectiveId, summonSpell, invisibilityDetectionSpell) = objectiveAndSpellsPerHomie.at(me->GetEntry());

        if (player->GetQuestObjectiveCounter(objectiveId))
            return;

        player->RemoveAurasDueToSpell(invisibilityDetectionSpell);
        player->CastSpell(player, summonSpell, true);
    }
};

// 34957 Ace Summon
// 34958 Gobber Summon
// 34959 Izzy Summon
//
// K-C1 (E1), Kezan only (the owner in zone 4737, 14071 taken and 14070 not yet handed in):
// - out of the Hot Rod they follow the player on foot (Ace left, Gobber behind, Izzy right),
//   also when the car despawns under them; setActive so a follower left behind still moves;
// - after 14071 is handed in, when the player fights one of the four deadbeats of 14070,
//   Ace, Izzy and Gobber each say a line of group 0 (TextRange 5: only the player reads
//   them; Ace and Izzy's lines per wiki 14070, Gobber's speaker ours) and Gobber fights it
//   (Wowhead "Gobber will assist you with most of the beat-downs"). He never takes a
//   deadbeat below 31 % (the SAI's give-up point is 30 %) and stops once it gives up
//   (faction 35: no longer a valid target). Ace and Izzy only cheer.
// - after Deathwing (24503/28414 complete) Ace and Izzy say their group 1 line (wiki 24503).
// The copies are kept (resummoned after relog, death, teleport) and removed by
// player_kezan_homie_followers below. Outside Kezan (Lost Isles copies) nothing changes.
struct npc_homies_summon : public ScriptedAI
{
    npc_homies_summon(Creature* creature) : ScriptedAI(creature), _enterVehicleTimer(0), _checkTimer(HOMIE_CHECK_INTERVAL),
        _talkTimer(0), _talkGroup(0), _formationSet(false) { }

    void Reset() override
    {
        _enterVehicleTimer = 0;
        _formationSet = false; // a fresh copy or an evade follows at the stock angle: take its place again (review M1)

        if (Player* player = GetSummonerPlayer())
        {
            player->KilledMonsterCredit(me->GetEntry());

            // Board a moment later rather than from inside the summon/add-to-map call.
            _enterVehicleTimer = 500;
        }
    }

    // In Kezan only Gobber fights, and only the deadbeats; elsewhere the stock behaviour.
    void AttackStart(Unit* who) override
    {
        if (Player* owner = GetKezanOwner())
        {
            if (me->GetEntry() == NPC_GOBBER_SUMMON && IsKezanHomieFollowState(owner) && IsKezanDeadbeat(who) && !me->GetVehicle())
                StartFight(who);
            return;
        }

        ScriptedAI::AttackStart(who);
    }

    void DamageDealt(Unit* victim, uint32& damage, DamageEffectType /*damageType*/) override
    {
        if (!IsKezanDeadbeat(victim) || !GetKezanOwner())
            return;

        // The player lands the blow that makes the deadbeat give up (SAI HEALTH_PCT 0-30 -> credit, faction 35).
        // Signed test (review M2): a hit larger than the health left must not wrap around and kill.
        uint32 floor = victim->CountPctFromMaxHealth(HOMIE_SURRENDER_HEALTH_PCT);
        uint32 health = victim->GetHealth();
        if (damage >= health || health - damage < floor)
            damage = health > floor ? health - floor : 0;
    }

    void UpdateAI(uint32 diff) override
    {
        if (_enterVehicleTimer)
        {
            if (_enterVehicleTimer <= diff)
            {
                _enterVehicleTimer = 0;
                DoAction(ACTION_HOMIES_ENTER_VEHICLE);
            }
            else
                _enterVehicleTimer -= diff;
        }

        Player* owner = GetKezanOwner();
        if (!owner)
            return;

        if (_talkTimer)
        {
            if (_talkTimer <= diff)
            {
                _talkTimer = 0;
                Talk(_talkGroup, owner);
            }
            else
                _talkTimer -= diff;
        }

        if (_checkTimer <= diff)
        {
            _checkTimer = HOMIE_CHECK_INTERVAL;
            KezanCheck(owner);
        }
        else
            _checkTimer -= diff;

        if (Unit* victim = me->GetVictim())
        {
            if (!victim->IsAlive() || !me->IsValidAttackTarget(victim) || me->GetVehicle())
                StopFight(owner);
            else
                DoMeleeAttackIfReady();
        }
    }

    void DoAction(int32 action) override
    {
        if (action == ACTION_HOMIES_DEATHWING_LINES)
        {
            // wiki 24503 order: Ace, then Izzy (timing ours).
            if (me->GetEntry() == NPC_ACE_SUMMON)
                QueueTalk(TALK_HOMIE_DEATHWING, 4000);
            else if (me->GetEntry() == NPC_IZZY_SUMMON)
                QueueTalk(TALK_HOMIE_DEATHWING, 7000);
            return;
        }

        if (action != ACTION_HOMIES_ENTER_VEHICLE || me->GetVehicle())
            return;

        Player* player = GetSummonerPlayer();
        if (!player)
            return;

        Vehicle* vehicle = player->GetVehicle();
        int8 seatIdBefore = seatPerHomie.count(me->GetEntry())
            ? std::get<0>(seatPerHomie.at(me->GetEntry())) : int8(-99);

        if (!vehicle || vehicle->GetBase()->GetEntry() != NPC_HOT_ROD)
            return;

        int8 seatId = seatIdBefore;
        if (!vehicle->HasEmptySeat(seatId))
            seatId = -1;

        me->EnterVehicle(vehicle->GetBase(), seatId);
    }

private:
    Player* GetSummonerPlayer() const
    {
        if (!me->IsSummon())
            return nullptr;

        if (Unit* summoner = me->ToTempSummon()->GetSummoner())
            return summoner->ToPlayer();

        return nullptr;
    }

    // The summoner, while the Kezan follower behaviour applies (E1); null on the Lost Isles.
    Player* GetKezanOwner() const
    {
        Player* owner = GetSummonerPlayer();
        if (!owner || !owner->IsInWorld() || owner->GetMapId() != MAP_KEZAN || !IsKezanHomieRideAlongState(owner))
            return nullptr;

        return owner;
    }

    float GetKezanFollowAngle() const
    {
        switch (me->GetEntry())
        {
            case NPC_ACE_SUMMON:    return float(M_PI) / 2.0f;
            case NPC_IZZY_SUMMON:   return float(M_PI) * 1.5f;
            default:                return float(M_PI);
        }
    }

    void QueueTalk(uint8 group, uint32 delay)
    {
        _talkGroup = group;
        _talkTimer = delay;
    }

    // The deadbeat the player is fighting: his melee victim, his selected target, or one that
    // attacks him (spell casters set no victim) - each only while it is in combat with him.
    Creature* FindDeadbeatFight(Player* owner) const
    {
        if (!owner->IsInCombat())
            return nullptr;

        auto fits = [this, owner](Unit* unit) -> bool
        {
            return IsKezanDeadbeat(unit) && unit->IsAlive() && unit->IsInCombatWith(owner) &&
                unit->IsWithinDistInMap(owner, HOMIE_DEADBEAT_RANGE) && me->IsValidAttackTarget(unit);
        };

        if (Unit* victim = owner->GetVictim())
            if (fits(victim))
                return victim->ToCreature();

        if (Unit* selected = ObjectAccessor::GetUnit(*owner, owner->GetTarget()))
            if (fits(selected))
                return selected->ToCreature();

        for (uint32 entry : { uint32(NPC_BRUNO_FLAMERETARDANT), uint32(NPC_FRANKIE_GEARSLIPPER), uint32(NPC_JACK_THE_HAMMER), uint32(NPC_SUDSY_MAGEE) })
        {
            std::list<Creature*> deadbeats;
            owner->GetCreatureListWithEntryInGrid(deadbeats, entry, HOMIE_DEADBEAT_RANGE);
            for (Creature* deadbeat : deadbeats)
                if (deadbeat->GetVictim() == owner && fits(deadbeat))
                    return deadbeat;
        }

        return nullptr;
    }

    void KezanCheck(Player* owner)
    {
        if (!me->isActiveObject())
            me->setActive(true, ActiveFlags::Script);

        if (me->GetVehicle())
            return;

        if (IsKezanHomieFollowState(owner))
        {
            Creature* deadbeat = FindDeadbeatFight(owner);
            if (!deadbeat)
                _lastDeadbeatGuid.Clear(); // fight over: a new fight with the same deadbeat gets lines again (review M3)
            else if (deadbeat->GetGUID() != _lastDeadbeatGuid)
            {
                // A new beat-down: one line each (Ace first, then Izzy, then Gobber; timing ours).
                _lastDeadbeatGuid = deadbeat->GetGUID();
                switch (me->GetEntry())
                {
                    case NPC_ACE_SUMMON:    QueueTalk(TALK_HOMIE_DEADBEAT, 1000); break;
                    case NPC_IZZY_SUMMON:   QueueTalk(TALK_HOMIE_DEADBEAT, 3500); break;
                    default:                QueueTalk(TALK_HOMIE_DEADBEAT, 6000); break;
                }
            }

            if (me->GetEntry() == NPC_GOBBER_SUMMON)
            {
                if (deadbeat)
                {
                    if (me->GetVictim() != deadbeat)
                        StartFight(deadbeat);
                    return;
                }

                if (me->GetVictim())
                    StopFight(owner);
            }
        }

        if (!me->GetVictim() && (!_formationSet || me->GetMotionMaster()->GetCurrentMovementGeneratorType() != FOLLOW_MOTION_TYPE))
        {
            me->GetMotionMaster()->Clear(false);
            me->GetMotionMaster()->MoveFollow(owner, HOMIE_FOLLOW_DIST, GetKezanFollowAngle());
            _formationSet = true;
        }
    }

    void StartFight(Unit* target)
    {
        if (me->Attack(target, true))
            me->GetMotionMaster()->MoveChase(target);
    }

    // The deadbeat gave up (or died, or the fight moved on): back to following.
    void StopFight(Player* owner)
    {
        me->AttackStop();
        me->CombatStop(true);
        if (me->GetVehicle())
            return;

        me->GetMotionMaster()->Clear(false);
        me->GetMotionMaster()->MoveFollow(owner, HOMIE_FOLLOW_DIST, GetKezanFollowAngle());
        _formationSet = true;
    }

    uint32 _enterVehicleTimer;
    uint32 _checkTimer;
    uint32 _talkTimer;
    uint8 _talkGroup;
    bool _formationSet;
    ObjectGuid _lastDeadbeatGuid;
};

// K-C1 (E1): keeps the three homie followers of a player in Kezan between 14071 and 14070:
// resummons a missing, dead or far-away copy (relog, death, teleport) with 66644-66646 and never
// keeps two of one entry (while 14071 is still in progress, only the homies already picked up); removes them all once 14070 is handed in or 14071 abandoned. Checked on
// the player's update, past the cheap map/zone test, every 2 s per player.
class player_kezan_homie_followers : public PlayerScript
{
public:
    player_kezan_homie_followers() : PlayerScript("player_kezan_homie_followers") { }

    void OnUpdate(Player* player, uint32 /*diff*/) override
    {
        if (player->GetMapId() != MAP_KEZAN || player->GetZoneId() != ZONE_KEZAN)
            return;

        uint32 const now = getMSTime();
        {
            std::lock_guard<std::mutex> lock(_lock);
            uint32& last = _lastCheck[player->GetGUID()];
            if (last && getMSTimeDiff(last, now) < HOMIE_WATCH_INTERVAL)
                return;
            last = now;
        }

        if (!player->IsInWorld() || player->IsBeingTeleported())
            return;

        QuestStatus homies = player->GetQuestStatus(14071 /*QUEST_ROLLING_WITH_MY_HOMIES*/);
        if (homies == QUEST_STATUS_NONE || player->GetQuestStatus(QUEST_DO_IT_YOURSELF) == QUEST_STATUS_REWARDED)
        {
            DismissKezanHomies(player);
            return;
        }

        if (!player->IsAlive())
            return;

        for (auto const& itr : seatPerHomie)
        {
            // While 14071 is in progress only a homie already picked up comes back (after a relog or
            // death); the others are still waiting at their spots.
            if (homies != QUEST_STATUS_REWARDED)
            {
                uint32 objective = itr.first == NPC_ACE_SUMMON ? uint32(OBJECTIVE_ACE_PICKED_UP)
                    : itr.first == NPC_GOBBER_SUMMON ? uint32(OBJECTIVE_GOBBER_PICKED_UP) : uint32(OBJECTIVE_IZZY_PICKED_UP);
                if (!player->GetQuestObjectiveCounter(objective))
                    continue;
            }

            Creature* keep = nullptr;
            for (Creature* homie : GetKezanHomieMinions(player, itr.first))
            {
                bool usable = homie->IsAlive() && (homie->GetVehicle() || homie->IsWithinDistInMap(player, HOMIE_RESUMMON_RANGE));
                if (usable && !keep)
                    keep = homie;
                else
                    homie->ToTempSummon()->UnSummon();
            }

            if (!keep)
                player->CastSpell(player, std::get<1>(itr.second), true);
        }
    }

    void OnQuestRewarded(Player* player, Quest const* quest) override
    {
        // "Once you turn in Do It Yourself they will disappear leaving you the Keys to the Hot Rod."
        if (quest->GetQuestId() == QUEST_DO_IT_YOURSELF && player->GetZoneId() == ZONE_KEZAN)
            DismissKezanHomies(player);
    }

    void OnLogout(Player* player) override
    {
        std::lock_guard<std::mutex> lock(_lock);
        _lastCheck.erase(player->GetGUID());
    }

private:
    std::mutex _lock;
    std::unordered_map<ObjectGuid, uint32> _lastCheck;
};

// ============================================================================
// #438 dev A - the rest of the Kezan (zone 4737) goblin quests, level 1-5.
//
// Ported from the GPL-licensed AshamaneCore kezan.cpp and cross-checked against
// MoPCore's kezan.cpp (the MoP lineage). Every script keeps its MoP
// ScriptName where the entry is bound, so the two DBs stay
// comparable. All creature scripts that drive a vehicle override OnCharmed
// (CreatureAI::OnCharmed disables the AI when a driver boards, #207).
// ============================================================================
namespace KezanGoblin
{
enum Footbomb
{
    QUEST_THE_REPLACEMENTS              = 24488,
    QUEST_NECESSARY_ROUGHNESS           = 24502,
    QUEST_FOURTH_AND_GOAL_ALT           = 24503,
    QUEST_FOURTH_AND_GOAL               = 28414,
    QUEST_GIVE_SASSY_THE_NEWS           = 24520,

    NPC_COACH_CROSSCHECK                = 37106,
    NPC_BILGEWATER_BUCCANEER            = 37179,
    NPC_BILGEWATER_BUCCANEER_GOAL       = 37213,
    NPC_STEAMWHEEDLE_SHARK              = 37114,
    NPC_FOURTH_AND_GOAL_TARGET          = 37203,
    NPC_PARKED_SHREDDER                 = 48526, // spellclick 70015 / 70075

    SPELL_SUMMON_BUCCANEER              = 70015, // Necessary Roughness: summons 37179, rider casts 70016 (ride + credit 48271)
    SPELL_SUMMON_BUCCANEER_GOAL         = 70075, // Fourth and Goal: summons 37213, rider boards with 46598
    SPELL_GROUND_RUMBLE_EARTHQUAKE      = 78607,
    SPELL_SUMMON_DEATHWING              = 66322,
    SPELL_THROW_FOOTBOMB                = 69993,
    SPELL_KICK_FOOTBOMB                 = 70052,

    TALK_COACH_REPLACEMENTS             = 0,
    TALK_COACH_ROUGHNESS                = 1,
    TALK_COACH_NEWS                     = 2,
    TALK_COACH_THROW_HINT               = 3,
    TALK_COACH_KICK_HINT                = 4,

    EVENT_EJECT_DELAY                   = 6000, // ms between "Fourth and Goal" complete and leaving the shredder
};

Position const SharkSpawnPos[8] =
{
    { -8278.00f, 1485.00f, 43.14f, 6.28f },
    { -8285.00f, 1485.00f, 43.90f, 6.28f },
    { -8285.61f, 1489.94f, 43.90f, 6.28f },
    { -8285.76f, 1480.03f, 43.90f, 6.28f },
    { -8290.68f, 1475.38f, 43.95f, 6.28f },
    { -8291.06f, 1480.00f, 43.98f, 6.28f },
    { -8290.98f, 1487.85f, 43.99f, 6.28f },
    { -8290.90f, 1492.98f, 43.90f, 6.28f },
};

// Talk from the Coach standing next to the pitch (the boss-emote hints of 24502/28414).
static void CoachHint(Player* player, uint8 group)
{
    if (Creature* coach = player->FindNearestCreature(NPC_COACH_CROSSCHECK, 200.0f))
        coach->AI()->Talk(group, player);
}

// 37106 - bound as npc_gw (the MoP name).
// Quest accept lines (Wowpedia "On accept") and the Necessary Roughness boarding:
// MoPCore's npc_gw summoned the shredder on accept; retail (and the DB: creature
// 48526 + npc_spellclick_spells 70015/70075) lets the player click the parked
// shredder. Both are supported - the auto-cast needs 48526 near the Coach, if
// the dest-nearby search misses it the player simply clicks the shredder.
class npc_gw : public CreatureScript
{
public:
    npc_gw() : CreatureScript("npc_gw") { }

    bool OnQuestAccept(Player* player, Creature* creature, Quest const* quest) override
    {
        switch (quest->GetQuestId())
        {
            case QUEST_THE_REPLACEMENTS:
                creature->AI()->Talk(TALK_COACH_REPLACEMENTS, player);
                break;
            case QUEST_NECESSARY_ROUGHNESS:
                creature->AI()->Talk(TALK_COACH_ROUGHNESS, player);
                // K-C1 walk K2-M2: the player clicks the parked shredder 48526 (spellclick 70015; TDB, wiki "On getting
                // in the vehicle"). Only when no parked shredder is near is he put into one as before.
                if (!player->IsOnVehicle() && !player->FindNearestCreature(NPC_PARKED_SHREDDER, 100.0f))
                    player->CastSpell(player, SPELL_SUMMON_BUCCANEER, true);
                break;
            case QUEST_GIVE_SASSY_THE_NEWS:
                creature->AI()->Talk(TALK_COACH_NEWS, player);
                break;
            default:
                break;
        }

        return false;
    }
};

// 28414 / 24503 "Fourth and Goal" (bound through quest_template_addon.ScriptName).
// "Necessary Roughness" (24502) auto-submits and 28414 auto-accepts: swap the
// shredder for the goal one (37213), then shake the ground and fly Deathwing
// over on completion (Wowpedia 24520 / Ashamane quest_fourth_and_goal).
class quest_fourth_and_goal : public QuestScript
{
public:
    quest_fourth_and_goal() : QuestScript("quest_fourth_and_goal") { }

    void OnQuestStatusChange(Player* player, Quest const* /*quest*/, QuestStatus oldStatus, QuestStatus newStatus) override
    {
        if (newStatus == QUEST_STATUS_INCOMPLETE && oldStatus == QUEST_STATUS_NONE)
        {
            if (player->IsOnVehicle())
                player->ExitVehicle();

            player->m_Events.Schedule(1000, [player]()
            {
                player->NearTeleportTo(-8250.910156f, 1484.290039f, 41.499901f, 3.124140f);
                player->m_Events.Schedule(1000, [player]()
                {
                    player->CastSpell(player, SPELL_SUMMON_BUCCANEER_GOAL, true);
                });
            });
        }
        else if (newStatus == QUEST_STATUS_COMPLETE)
        {
            player->CastSpell(player, SPELL_GROUND_RUMBLE_EARTHQUAKE, true);
            player->CastSpell(player, SPELL_SUMMON_DEATHWING, true);

            // K-C1 (E1): "What was that thing, toots?" / "Why's the ground shaking, <name>?!" (wiki 24503).
            for (uint32 entry : kezanHomieEntries)
                for (Creature* homie : GetKezanHomieMinions(player, entry))
                    if (homie->IsAlive() && homie->IsAIEnabled)
                        homie->AI()->DoAction(ACTION_HOMIES_DEATHWING_LINES);
        }
        else if (newStatus == QUEST_STATUS_REWARDED)
        {
            player->CastSpell(player, SPELL_GROUND_RUMBLE_EARTHQUAKE, true);
        }
    }
};

// 37179 Bilgewater Buccaneer (Necessary Roughness shredder)
// 37213 Bilgewater Buccaneer (Fourth and Goal shredder)
struct npc_boucanier_gob : public ScriptedAI
{
    npc_boucanier_gob(Creature* creature) : ScriptedAI(creature), _boardTimer(0), _ejectTimer(0), _waveCheckTimer(2000) { }

    void Reset() override
    {
        _ejectTimer = 0;
    }

    // #438 run 1 (build 4, leg L02): "Fourth and Goal" summons 37213 with 70075, which has no ride effect.
    // MoP 5.4.8 seats the summoner from 37213's SmartAI actionlist 3721300 (cross-cast 46598), but this
    // ScriptName replaces that SAI - so seat the summoner here, after the shredder's first update.
    void IsSummonedBy(Unit* summoner) override
    {
        if (me->GetEntry() != NPC_BILGEWATER_BUCCANEER_GOAL || !summoner->IsPlayer())
            return;

        _summonerGuid = summoner->GetGUID();
        _boardTimer = 1000;
    }

    void OnCharmed(bool /*apply*/) override { }

    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
    {
        Player* player = who->ToPlayer();
        if (!player)
            return;

        if (apply)
        {
            // The shredder is a stationary firing platform.
            me->SetSpeed(MOVE_RUN, 0.001f);

            if (me->GetEntry() == NPC_BILGEWATER_BUCCANEER)
            {
                if (player->GetQuestStatus(QUEST_NECESSARY_ROUGHNESS) == QUEST_STATUS_INCOMPLETE)
                {
                    CoachHint(player, TALK_COACH_THROW_HINT);
                    SummonSharks(player);
                }
            }
            else if (player->GetQuestStatus(QUEST_FOURTH_AND_GOAL) == QUEST_STATUS_INCOMPLETE ||
                     player->GetQuestStatus(QUEST_FOURTH_AND_GOAL_ALT) == QUEST_STATUS_INCOMPLETE)
            {
                CoachHint(player, TALK_COACH_KICK_HINT);
            }
        }
        else
        {
            DespawnSharks();
            me->DespawnOrUnsummon(1000);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (me->GetEntry() == NPC_BILGEWATER_BUCCANEER)
        {
            // K-C1 walk K2-M1: while the player sits in the shredder on Necessary Roughness, a new set of eight sharks
            // swims in once the last one is gone (they expire after 2 minutes). Ours: no source on retail's waves.
            if (_waveCheckTimer <= diff)
            {
                _waveCheckTimer = 2000;
                Vehicle* kit = me->GetVehicleKit();
                Unit* passenger = kit ? kit->GetPassenger(0) : nullptr;
                Player* player = passenger ? passenger->ToPlayer() : nullptr;
                if (player && player->GetQuestStatus(QUEST_NECESSARY_ROUGHNESS) == QUEST_STATUS_INCOMPLETE && !HasLiveSharks())
                    SummonSharks(player);
            }
            else
                _waveCheckTimer -= diff;
            return;
        }

        if (me->GetEntry() != NPC_BILGEWATER_BUCCANEER_GOAL)
            return;

        if (_boardTimer)
        {
            if (_boardTimer <= diff)
            {
                _boardTimer = 0;
                if (Player* summoner = ObjectAccessor::GetPlayer(*me, _summonerGuid))
                    if (!summoner->GetVehicle() && summoner->IsWithinDistInMap(me, 30.0f))
                        summoner->EnterVehicle(me, 0);
            }
            else
                _boardTimer -= diff;
        }

        Vehicle* kit = me->GetVehicleKit();
        Unit* passenger = kit ? kit->GetPassenger(0) : nullptr;
        Player* player = passenger ? passenger->ToPlayer() : nullptr;
        if (!player)
            return;

        // The goal is scored (quest COMPLETE): let the earthquake and Deathwing play, then drop the player off.
        QuestStatus s28414 = player->GetQuestStatus(QUEST_FOURTH_AND_GOAL);
        QuestStatus s24503 = player->GetQuestStatus(QUEST_FOURTH_AND_GOAL_ALT);
        bool scored = s28414 == QUEST_STATUS_COMPLETE || s28414 == QUEST_STATUS_REWARDED ||
                      s24503 == QUEST_STATUS_COMPLETE || s24503 == QUEST_STATUS_REWARDED;
        if (!scored)
        {
            _ejectTimer = 0;
            return;
        }

        _ejectTimer += diff;
        if (_ejectTimer >= EVENT_EJECT_DELAY)
        {
            _ejectTimer = 0;
            player->ExitVehicle();
        }
    }

private:
    // K-C1 walk K2-W2: the sharks are the player's own (private to him, like his shredder), so another player
    // neither sees them nor uses them up with his footbombs.
    void SummonSharks(Player* player)
    {
        for (uint8 i = 0; i < 8; ++i)
            me->SummonCreature(NPC_STEAMWHEEDLE_SHARK, SharkSpawnPos[i], TEMPSUMMON_TIMED_OR_CORPSE_DESPAWN, Milliseconds(120000), 0,
                player->GetGUID());
    }

    bool HasLiveSharks()
    {
        std::list<Creature*> sharks;
        me->GetCreatureListWithEntryInGrid(sharks, NPC_STEAMWHEEDLE_SHARK, 100.0f);
        for (Creature* shark : sharks)
            if (shark->IsAlive() && shark->IsSummon() && shark->ToTempSummon()->GetSummonerGUID() == me->GetGUID())
                return true;
        return false;
    }

    // The sharks are summoned by this vehicle.
    void DespawnSharks()
    {
        std::list<Creature*> sharks;
        me->GetCreatureListWithEntryInGrid(sharks, NPC_STEAMWHEEDLE_SHARK, 100.0f);
        for (Creature* shark : sharks)
            if (shark->IsSummon() && shark->ToTempSummon()->GetSummonerGUID() == me->GetGUID())
                shark->DespawnOrUnsummon();
    }

    ObjectGuid _summonerGuid;
    uint32 _boardTimer;
    uint32 _ejectTimer;
    uint32 _waveCheckTimer;
};

// 37114 Steamwheedle Shark: swims at the shredder, dies to the footbomb (69993).
struct npc_shark_gob : public ScriptedAI
{
    npc_shark_gob(Creature* creature) : ScriptedAI(creature), _startTimer(0), _started(false) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        me->SetWalk(true);
        _startTimer = 3000;
        _started = false;
    }

    void AttackStart(Unit* /*who*/) override { }
    void JustReachedHome() override { }

    void UpdateAI(uint32 diff) override
    {
        if (_started)
            return;

        if (_startTimer <= diff)
        {
            _started = true;
            me->GetMotionMaster()->MovePoint(1, -8260.0f, me->GetPositionY(), me->GetPositionZ());
        }
        else
            _startTimer -= diff;
    }

    void SpellHit(Unit* caster, SpellInfo const* spell) override
    {
        if (spell->Id != SPELL_THROW_FOOTBOMB || !me->IsAlive())
            return;

        // The footbomb is a vehicle spell: the caster is the shredder, the thrower its driver.
        if (Vehicle* kit = caster->GetVehicleKit())
            if (Unit* passenger = kit->GetPassenger(0))
                if (Player* player = passenger->ToPlayer())
                    player->KilledMonsterCredit(me->GetEntry(), me->GetGUID());

        caster->Kill(me);
    }

private:
    uint32 _startTimer;
    bool _started;
};

// 37203 Fourth And Goal Target: the invisible target between the smokestacks.
struct npc_fourth_and_goal_target : public ScriptedAI
{
    npc_fourth_and_goal_target(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        me->setActive(true);
    }

    void JustReachedHome() override { }

    void SpellHit(Unit* caster, SpellInfo const* spell) override
    {
        if (spell->Id != SPELL_KICK_FOOTBOMB)
            return;

        if (Vehicle* kit = caster->GetVehicleKit())
            if (Unit* passenger = kit->GetPassenger(0))
                if (Player* player = passenger->ToPlayer())
                    player->KilledMonsterCredit(me->GetEntry(), me->GetGUID());
    }
};

// 70051 Kick Footbomb (the goal shredder 37213's bar spell: TARGET_DEST_TRAJ, triggers the
// missile 70052). The DB's implicit-target condition for 70052 names 37213 (the shredder)
// instead of the goal target, so the 37203 SpellHit above never fires; AshamaneCore credited
// every kick (AfterCast of 70052), so a kick into the crowd scored.
// K-C1 (E2): "Kick the Footbomb between the smokestacks up and behind the opposing goal!"
// (quest text, wiki boss emote): only a kick aimed through the goal scores. Read before target
// selection (BeforeCast), from the client's aim (source, destination, elevation):
// - direction: the kick's line passes within KICK_SIDEWAYS_TOLERANCE yards of the goal target
//   37203 (between the smokestacks);
// - length: the ball comes down no more than KICK_SHORT_TOLERANCE yards short of the goal's
//   distance, or it was kicked at (near) the shredder's full pitch (Vehicle 579 allows 30-45 deg),
//   so a kick at full power toward the goals scores even if the client's arc ends on the slope
//   below the stacks.
// The ball's height at the goal is NOT judged: it depends on the client's missile gravity, which
// no source gives (review round 1, W1); it is only logged. Every kick is logged at error level
// under "scripts" (the live log level) with its numbers, for tuning. Tolerances are ours.
// A miss says nothing (no source for a miss message); kick again. The credit lands when the ball
// reaches the goal (distance / horizontal speed), so the Deathwing scene follows the ball.
float const KICK_SIDEWAYS_TOLERANCE = 15.0f;
float const KICK_SHORT_TOLERANCE    = 20.0f;
float const KICK_FULL_PITCH         = 0.70f;  // rad; the seat's maximum is 0.785
Position const FourthAndGoalTargetPos = { -8385.2f, 1482.47f, 126.73f, 0.0f }; // 37203 spawn 228974

class spell_fourth_and_goal_kick_footbomb : public SpellScript
{
    PrepareSpellScript(spell_fourth_and_goal_kick_footbomb);

    // Returns the delay (ms) until the ball reaches the goal for a scoring kick, -1 for a miss.
    static int32 JudgeKick(Player* player, Position const& src, SpellCastTargets const& targets)
    {
        Position const* dst = targets.GetDstPos();
        float dx = dst->GetPositionX() - src.GetPositionX();
        float dy = dst->GetPositionY() - src.GetPositionY();
        float dist2d = std::sqrt(dx * dx + dy * dy);
        if (dist2d < 1.0f)
        {
            TC_LOG_ERROR("scripts", "Fourth and Goal kick [tuning] by %s: no direction (destination on the kicker), miss", player->GetName().c_str());
            return -1;
        }

        float ux = dx / dist2d;
        float uy = dy / dist2d;
        float tx = FourthAndGoalTargetPos.GetPositionX() - src.GetPositionX();
        float ty = FourthAndGoalTargetPos.GetPositionY() - src.GetPositionY();
        float along = tx * ux + ty * uy;                 // the goal's distance along the kick
        float sideways = std::fabs(tx * uy - ty * ux);   // and off its line
        float elevation = targets.HasTraj() ? targets.GetElevation() : 0.0f;

        // Logged only: the parabola Spell::SelectImplicitTrajTargets uses, height(d) = d * (a * d + b) above the source.
        float height = 0.0f;
        if (targets.HasTraj())
        {
            float b = std::tan(elevation);
            float a = (dst->GetPositionZ() - src.GetPositionZ() - dist2d * b) / (dist2d * dist2d);
            if (a > -0.0001f)
                a = 0.0f;
            height = src.GetPositionZ() + along * (a * along + b);
        }

        bool aimed = along > 0.0f && sideways <= KICK_SIDEWAYS_TOLERANCE;
        bool farEnough = dist2d >= along - KICK_SHORT_TOLERANCE || elevation >= KICK_FULL_PITCH;
        bool scores = aimed && farEnough;

        TC_LOG_ERROR("scripts", "Fourth and Goal kick [tuning] by %s: goal at %.1f yd along the kick, %.1f yd sideways (max %.1f); ball lands at %.1f yd; "
            "elevation %.3f, speed %.1f, traj %u; arc height at goal %.1f (goal %.1f, logged only): %s",
            player->GetName().c_str(), along, sideways, KICK_SIDEWAYS_TOLERANCE, dist2d, elevation, targets.GetSpeed(), targets.HasTraj() ? 1 : 0,
            height, FourthAndGoalTargetPos.GetPositionZ(), scores ? "SCORES" : (aimed ? "miss (short)" : "miss (wide)"));

        if (!scores)
            return -1;

        float speedXY = targets.HasTraj() ? targets.GetSpeedXY() : 0.0f;
        if (speedXY < 1.0f)
            return 0;

        return int32(std::min(5000.0f, std::max(0.0f, along / speedXY * 1000.0f)));
    }

    void CheckKick()
    {
        Unit* caster = GetCaster();
        if (!caster || !caster->IsVehicle())
            return;

        Unit* passenger = caster->GetVehicleKit()->GetPassenger(0);
        Player* player = passenger ? passenger->ToPlayer() : nullptr;
        if (!player)
            return;

        SpellCastTargets const& targets = GetSpell()->m_targets;
        if (!targets.HasDst())
            return;

        Position src = targets.HasSrc() ? Position(*targets.GetSrcPos()) : caster->GetPosition();
        int32 delay = JudgeKick(player, src, targets);
        if (delay < 0)
            return;

        if (!delay)
        {
            player->KilledMonsterCredit(NPC_FOURTH_AND_GOAL_TARGET);
            return;
        }

        // The event belongs to the player, so it dies with him (logout).
        player->m_Events.Schedule(uint32(delay), [player]()
        {
            player->KilledMonsterCredit(NPC_FOURTH_AND_GOAL_TARGET);
        });
    }

    void Register() override
    {
        BeforeCast += SpellCastFn(spell_fourth_and_goal_kick_footbomb::CheckKick);
    }
};

// ---------------------------------------------------------------------------
// 14122 "The Great Bank Heist"
//
// Right-clicking one of the First Bank of Kezan vault doors (gameobject 195449,
// type 22, spell 67555) summons a private vault vehicle (35486) the player boards
// with "Vault Cracking Toolset" (67476). The vault asks for one of five tools at
// a time (Blastcrackers, Kaja'mite Drill, Ear-O-Scope, Infinifold Lockpick,
// Amazing G-Ray - the vehicle bar spells 67508/67522/67524/67525/67526); the
// right tool is +10 on the 0-100 "Vault Breaking" bar, a wrong one -10, a missed
// 5 second window "Timed out!", and the bar fades 5 every 4 s (KB-B3). At 100 the player gets the credit and 67492 creates
// the Personal Riches. Ported from AshamaneCore (spell_great_bank_heist_vault_interact
// / npc_first_bank_of_kezan_vault). The "use X now" prompt is a raid-boss whisper
// to the rider (creature_text 35486 groups 5-9, BroadcastText 35576-35579/35700,
// "Use your <tool>!" + icon), followed by "Correct!"/"Incorrect!" (groups 10/11,
// BroadcastText 35702/35704); the retail "Bunny - ... Aura" hint spell 67495-67499
// stays on the vault as a server-side marker only (the client shows nothing for it,
// #443). The vault seat controls the vehicle (VehicleSeat 5326 flags 0x62000806,
// CAN_CONTROL), so the bar spells are cast BY the vault (SpellHandler: mover has the
// spell) and their TARGET_UNIT_VEHICLE (94) resolves to the vault's own vehicle base,
// i.e. nothing - SpellHit never fires. spell_great_bank_heist_vault_tool hands the
// cast to the vault AI instead (AfterCast).
// ---------------------------------------------------------------------------
enum GreatBankHeist
{
    QUEST_THE_GREAT_BANK_HEIST      = 14122,
    NPC_FBOK_VAULT                  = 35486,

    SPELL_VAULT_CONTROL_VEHICLE     = 67476,
    SPELL_VAULT_BLASTCRACKERS       = 67508,
    SPELL_VAULT_KAJAMITE_DRILL      = 67522,
    SPELL_VAULT_EAR_O_SCOPE         = 67524,
    SPELL_VAULT_INFINIFOLD_LOCKPICK = 67525,
    SPELL_VAULT_AMAZIN_G_RAY        = 67526,

    SPELL_HINT_DRILL                = 67495,
    SPELL_HINT_EXPLOSIVES           = 67496,
    SPELL_HINT_LISTEN               = 67497,
    SPELL_HINT_LOCKPICK             = 67498,
    SPELL_HINT_G_RAY                = 67499,

    SPELL_VAULT_TIMER               = 67502,
    SPELL_VAULT_SUCCESS_CREATE_ITEM = 67492,
    ITEM_PERSONAL_RICHES            = 46858,

    TALK_VAULT_BREAKING_IN          = 0,
    TALK_VAULT_USE_TOOLS            = 1,
    TALK_VAULT_PROGRESS_BAR         = 2,
    TALK_VAULT_GOOD_LUCK            = 3,
    TALK_VAULT_SUCCESS              = 4,
    TALK_VAULT_USE_BLASTCRACKERS    = 5,    // BroadcastText 35577
    TALK_VAULT_USE_KAJAMITE_DRILL   = 6,    // BroadcastText 35576
    TALK_VAULT_USE_EAR_O_SCOPE      = 7,    // BroadcastText 35578
    TALK_VAULT_USE_LOCKPICK         = 8,    // BroadcastText 35579
    TALK_VAULT_USE_G_RAY            = 9,    // BroadcastText 35700
    TALK_VAULT_CORRECT              = 10,   // BroadcastText 35702
    TALK_VAULT_INCORRECT            = 11,   // BroadcastText 35704
    TALK_VAULT_TIMED_OUT            = 12,   // BroadcastText 35773 "Timed Out!"

    DATA_VAULT_TOOL_USED            = 1,

    VAULT_STEP                      = 10,
    VAULT_MAX                       = 100,
    VAULT_INTRO_END                 = 23000,
    VAULT_PROMPT_DELAY              = 1000,
    VAULT_PROMPT_WINDOW             = 5000,
    VAULT_DECAY_STEP                = 5,    // KB-B3, wiki: "5% fades every few seconds"
    VAULT_DECAY_INTERVAL            = 4000, // "a few seconds": ours, the less grindy end
};

// 67555 "The Great Bank Heist: Vault Interact" (cast by the player through gameobject 195449)
class spell_great_bank_heist_vault_interact : public SpellScript
{
    PrepareSpellScript(spell_great_bank_heist_vault_interact);

    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!player || player->IsOnVehicle())
            return;

        if (player->GetQuestStatus(QUEST_THE_GREAT_BANK_HEIST) != QUEST_STATUS_INCOMPLETE)
            return;

        // Private summon: only this player sees and uses his vault.
        if (Creature* vault = player->SummonCreature(NPC_FBOK_VAULT, player->GetPosition(), TEMPSUMMON_MANUAL_DESPAWN, Milliseconds(0), 0, player->GetGUID()))
            player->CastSpell(vault, SPELL_VAULT_CONTROL_VEHICLE, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_great_bank_heist_vault_interact::HandleHit, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 35486 First Bank of Kezan Vault
struct npc_first_bank_of_kezan_vault : public ScriptedAI
{
    enum State
    {
        STATE_IDLE,
        STATE_INTRO,
        STATE_GAP,
        STATE_PROMPT,
        STATE_DONE,
    };

    npc_first_bank_of_kezan_vault(Creature* creature) : ScriptedAI(creature), _state(STATE_IDLE), _timer(0), _introStep(0), _wanted(0), _progress(0), _decayTimer(0) { }

    void Reset() override
    {
        _state = STATE_IDLE;
        _timer = 0;
        _introStep = 0;
        _progress = 0;
        _decayTimer = 0;
    }

    void OnCharmed(bool /*apply*/) override { }

    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
    {
        if (!apply)
        {
            // #938: the toolset spell also left a dummy aura on the rider; without this, leaving the vault early blocked the
            // vault spell (67555, TARGET_AURASTATE) until relog (and for good before 67476 became unsaveable).
            who->RemoveAurasDueToSpell(SPELL_VAULT_CONTROL_VEHICLE);

            if (who->GetGUID() == _riderGuid)
            {
                _state = STATE_DONE;
                me->DespawnOrUnsummon(2000);
            }
            return;
        }

        if (!who->IsPlayer() || _state != STATE_IDLE)
            return;

        _riderGuid = who->GetGUID();
        _progress = 0;
        me->SetMaxPower(POWER_MANA, VAULT_MAX);
        me->SetPower(POWER_MANA, 0);
        me->SetControlled(true, UNIT_STATE_ROOT);
        _timer = 0;
        _introStep = 0;
        _state = STATE_INTRO;
    }

    void UpdateAI(uint32 diff) override
    {
        if (_state == STATE_IDLE || _state == STATE_DONE)
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _riderGuid);
        if (!player)
        {
            _state = STATE_DONE;
            me->DespawnOrUnsummon(1000);
            return;
        }

        // Walk K4-m5: the quest abandoned (or otherwise no longer in progress) inside the vault ends it, so no
        // Personal Riches without the quest.
        if (player->GetQuestStatus(QUEST_THE_GREAT_BANK_HEIST) != QUEST_STATUS_INCOMPLETE)
        {
            ClearPrompt(player);
            _state = STATE_DONE;
            player->ExitVehicle();
            me->DespawnOrUnsummon(2000);
            return;
        }

        _timer += diff;

        // KB-B3 (wiki Notes): once the prompts have started the bar fades 5 % every few seconds.
        if (_state == STATE_GAP || _state == STATE_PROMPT)
        {
            _decayTimer += diff;
            if (_decayTimer >= VAULT_DECAY_INTERVAL)
            {
                _decayTimer = 0;
                if (_progress > 0)
                {
                    _progress = std::max<int32>(_progress - VAULT_DECAY_STEP, 0);
                    me->SetPower(POWER_MANA, _progress);
                }
            }
        }

        switch (_state)
        {
            case STATE_INTRO:
            {
                static uint32 const introTime[4]  = { 1000, 6000, 13000, 20000 };
                static uint8 const introGroup[4]  = { TALK_VAULT_BREAKING_IN, TALK_VAULT_USE_TOOLS, TALK_VAULT_PROGRESS_BAR, TALK_VAULT_GOOD_LUCK };
                while (_introStep < 4 && _timer >= introTime[_introStep])
                {
                    Talk(introGroup[_introStep], player);
                    ++_introStep;
                }
                if (_timer >= VAULT_INTRO_END)
                {
                    _state = STATE_GAP;
                    _timer = 0;
                    _decayTimer = 0;
                }
                break;
            }
            case STATE_GAP:
                if (_timer >= VAULT_PROMPT_DELAY)
                    Prompt(player);
                break;
            case STATE_PROMPT:
                if (_timer >= VAULT_PROMPT_WINDOW)
                {
                    // Too slow (wiki: "Timed out!"); the fade above is the cost. Ask again.
                    ClearPrompt(player);
                    Talk(TALK_VAULT_TIMED_OUT, player);
                    _state = STATE_GAP;
                    _timer = 0;
                }
                break;
            default:
                break;
        }
    }

    // A tool spell that did reach the vault as its target (a passenger-cast variant).
    // The normal path is SetData from spell_great_bank_heist_vault_tool (vault-cast).
    void SpellHit(Unit* caster, SpellInfo const* spell) override
    {
        if (caster != me)
            ToolUsed(spell->Id);
    }

    void SetData(uint32 type, uint32 value) override
    {
        if (type == DATA_VAULT_TOOL_USED)
            ToolUsed(value);
    }

    void ToolUsed(uint32 spellId)
    {
        if (_state != STATE_PROMPT)
            return;

        int8 used = -1;
        for (uint8 i = 0; i < 5; ++i)
            if (ToolSpells[i] == spellId)
                used = int8(i);

        if (used < 0)
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _riderGuid);
        if (!player)
            return;

        ClearPrompt(player);

        if (used == _wanted)
        {
            _progress = std::min<int32>(_progress + VAULT_STEP, VAULT_MAX);
            if (_progress < VAULT_MAX)
                Talk(TALK_VAULT_CORRECT, player);
        }
        else
        {
            _progress = std::max<int32>(_progress - VAULT_STEP, 0);
            Talk(TALK_VAULT_INCORRECT, player);
        }

        me->SetPower(POWER_MANA, _progress);

        if (_progress >= VAULT_MAX)
        {
            _state = STATE_DONE;
            if (player->GetQuestStatus(QUEST_THE_GREAT_BANK_HEIST) == QUEST_STATUS_INCOMPLETE)
            {
                Talk(TALK_VAULT_SUCCESS, player);
                player->KilledMonsterCredit(me->GetEntry());
                me->CastSpell(player, SPELL_VAULT_SUCCESS_CREATE_ITEM, true);
                if (!player->HasItemCount(ITEM_PERSONAL_RICHES, 1))
                    player->AddItem(ITEM_PERSONAL_RICHES, 1);
            }
            player->ExitVehicle();
            me->DespawnOrUnsummon(2000);
            return;
        }

        _state = STATE_GAP;
        _timer = 0;
    }

private:
    static uint32 const ToolSpells[5];
    static uint32 const HintSpells[5];
    static uint8 const PromptTexts[5];

    void Prompt(Player* player)
    {
        _wanted = urand(0, 4);
        Talk(PromptTexts[_wanted], player);
        me->CastSpell(me, HintSpells[_wanted], true);
        me->CastSpell(player, SPELL_VAULT_TIMER, true);
        _state = STATE_PROMPT;
        _timer = 0;
    }

    void ClearPrompt(Player* player)
    {
        for (uint8 i = 0; i < 5; ++i)
            me->RemoveAurasDueToSpell(HintSpells[i]);
        player->RemoveAurasDueToSpell(SPELL_VAULT_TIMER);
    }

    ObjectGuid _riderGuid;
    uint8 _state;
    uint32 _timer;
    uint8 _introStep;
    uint8 _wanted;
    int32 _progress;
    uint32 _decayTimer;
};

uint32 const npc_first_bank_of_kezan_vault::ToolSpells[5] =
{
    SPELL_VAULT_BLASTCRACKERS, SPELL_VAULT_KAJAMITE_DRILL, SPELL_VAULT_EAR_O_SCOPE, SPELL_VAULT_INFINIFOLD_LOCKPICK, SPELL_VAULT_AMAZIN_G_RAY
};

uint32 const npc_first_bank_of_kezan_vault::HintSpells[5] =
{
    SPELL_HINT_EXPLOSIVES, SPELL_HINT_DRILL, SPELL_HINT_LISTEN, SPELL_HINT_LOCKPICK, SPELL_HINT_G_RAY
};

uint8 const npc_first_bank_of_kezan_vault::PromptTexts[5] =
{
    TALK_VAULT_USE_BLASTCRACKERS, TALK_VAULT_USE_KAJAMITE_DRILL, TALK_VAULT_USE_EAR_O_SCOPE, TALK_VAULT_USE_LOCKPICK, TALK_VAULT_USE_G_RAY
};

// 67508 Blastcrackers, 67522 Kaja'mite Drill, 67524 Ear-O-Scope, 67525 Infinifold Lockpick,
// 67526 Amazing G-Ray (the vault's vehicle bar). The vault casts them itself (control seat) and
// TARGET_UNIT_VEHICLE finds no target, so tell the vault AI which tool was used. A rider-cast
// variant (caster = player) hits the vault and is handled by its SpellHit instead.
class spell_great_bank_heist_vault_tool : public SpellScript
{
    PrepareSpellScript(spell_great_bank_heist_vault_tool);

    void HandleAfterCast()
    {
        Creature* vault = GetCaster() ? GetCaster()->ToCreature() : nullptr;
        if (!vault || vault->GetEntry() != NPC_FBOK_VAULT || !vault->IsAIEnabled)
            return;

        vault->AI()->SetData(DATA_VAULT_TOOL_USED, GetSpellInfo()->Id);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_great_bank_heist_vault_tool::HandleAfterCast);
    }
};

// ---------------------------------------------------------------------------
// 14124 "Liberate the Kaja'mite": Kablooey Bombs (item 48768, spell 67682)
// blow a Kaja'mite Deposit (195488) into three Kaja'mite Chunks (195492).
// The deposit's own linked trap (195493 -> spell 67507) is not in the DBC, so
// the chunks are spawned here (AshamaneCore spell_kabummbomb).
// #716: effect 1 is a DUMMY on TARGET_UNIT_DEST_AREA_ENEMY (5 yd) - the slot
// where the engineering bombs (e.g. Rough Copper Bomb 4064) carry their 1 s
// MOD_STUN aura. The item text says the bombs "stun those unruly Rebellious
// Trolls" and Wowpedia (Liberate the Kaja'mite, Notes) says "if for a second
// or so". No public core handles it, so the dummy applies the 1 s generic Stun
// (23454, "Stuns target for $d") to each Rebellious Troll it hits. AddAura, not
// CastSpell: 23454 has a 5 yd combat range, the troll can be 10 yd away (5 yd
// toss + 5 yd radius).
// ---------------------------------------------------------------------------
enum LiberateKajamite
{
    QUEST_LIBERATE_THE_KAJAMITE     = 14124,
    GO_KAJAMITE_DEPOSIT             = 195488,
    GO_KAJAMITE_CHUNK               = 195492,
    KAJAMITE_CHUNK_LIFETIME         = 300,
    NPC_REBELLIOUS_TROLL            = 35294,
    SPELL_KABLOOEY_TROLL_STUN       = 23454,
};

// 67682
class spell_kabummbomb : public SpellScript
{
    PrepareSpellScript(spell_kabummbomb);

    void HandleActivateGameobject(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        GameObject* deposit = GetHitGObj();
        if (!player || !deposit || deposit->GetEntry() != GO_KAJAMITE_DEPOSIT)
            return;

        if (player->GetQuestStatus(QUEST_LIBERATE_THE_KAJAMITE) != QUEST_STATUS_INCOMPLETE)
            return;

        float x = deposit->GetPositionX();
        float y = deposit->GetPositionY();
        float z = deposit->GetPositionZ() + 1.0f;

        player->SummonGameObject(GO_KAJAMITE_CHUNK, x - 1.0f, y,        z, 0.0f, { }, KAJAMITE_CHUNK_LIFETIME);
        player->SummonGameObject(GO_KAJAMITE_CHUNK, x - 1.0f, y - 1.0f, z, 0.0f, { }, KAJAMITE_CHUNK_LIFETIME);
        player->SummonGameObject(GO_KAJAMITE_CHUNK, x - 1.0f, y + 1.0f, z, 0.0f, { }, KAJAMITE_CHUNK_LIFETIME);

        // Gone for now; it respawns on its normal timer for the next player.
        deposit->ForcedDespawn();
    }

    void HandleStunTroll(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        Creature* troll = GetHitCreature();
        if (!caster || !troll || troll->GetEntry() != NPC_REBELLIOUS_TROLL || !troll->IsAlive())
            return;

        caster->AddAura(SPELL_KABLOOEY_TROLL_STUN, troll);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_kabummbomb::HandleActivateGameobject, EFFECT_0, SPELL_EFFECT_ACTIVATE_OBJECT);
        OnEffectHitTarget += SpellEffectFn(spell_kabummbomb::HandleStunTroll, EFFECT_1, SPELL_EFFECT_DUMMY);
    }
};

// ---------------------------------------------------------------------------
// 14121 "Robbing Hoods": the Hot Rod's knockback (66301, see
// HOT_ROD_KNOCKBACK_ENABLED above) runs over Hired Looters, who die and hand
// over Stolen Loot (47530); the citizens are shoved aside and walk home
// (AshamaneCore npc_citoyen_gob, bound to 35075 and 35234).
// ---------------------------------------------------------------------------
enum RobbingHoods
{
    QUEST_ROBBING_HOODS             = 14121,
    NPC_HIRED_LOOTER                = 35234,
    ITEM_STOLEN_LOOT                = 47530,
    STOLEN_LOOT_REQUIRED            = 12,
    SPELL_TORCH_TOSS                = 6257,
};

struct npc_citoyen_gob : public ScriptedAI
{
    npc_citoyen_gob(Creature* creature) : ScriptedAI(creature), _homeTimer(0), _calmTimer(0), _torchTimer(0), _bagErrorTimer(0) { }

    void Reset() override
    {
        _homeTimer = 0;
        _calmTimer = 0;
        _torchTimer = urand(5000, 11000);
        _bagErrorTimer = 0;
    }

    void UpdateAI(uint32 diff) override
    {
        _bagErrorTimer = _bagErrorTimer <= diff ? 0 : _bagErrorTimer - diff;

        if (_homeTimer)
        {
            if (_homeTimer <= diff)
            {
                _homeTimer = 0;
                if (me->IsAlive())
                    me->GetMotionMaster()->MoveTargetedHome();
            }
            else
                _homeTimer -= diff;
        }

        // K-C1 review W2/M8: a Hired Looter pushed aside outside 14121 does not turn on the car: if, in the
        // moments after the hit, he goes for that driver or his car, he evades and walks home. A fight with
        // anyone else (a player on foot) is left alone.
        if (_calmTimer)
        {
            _calmTimer = _calmTimer <= diff ? 0 : _calmTimer - diff;
            Unit* victim = me->GetVictim();
            if (victim && me->IsAlive() && (victim->GetGUID() == _calmDriverGuid || victim->GetGUID() == _calmVehicleGuid))
            {
                _calmTimer = 0;
                _homeTimer = 0;
                EnterEvadeMode(EVADE_REASON_OTHER);
                return;
            }
        }

        // K-C1 coverage 1.9: Hired Looters throw Torch Toss 6257 in combat (both TDBs SAI 35234: IC 5-11 s, then
        // every 7.8-21.3 s, at the victim).
        if (me->GetEntry() == NPC_HIRED_LOOTER && me->IsInCombat() && me->GetVictim() && me->IsAlive())
        {
            if (_torchTimer <= diff)
            {
                if (!me->HasUnitState(UNIT_STATE_CASTING))
                {
                    DoCastVictim(SPELL_TORCH_TOSS);
                    _torchTimer = urand(7800, 21300);
                }
            }
            else
                _torchTimer -= diff;
        }

        // The Hired Looters are hostile: keep the stock victim/melee handling.
        ScriptedAI::UpdateAI(diff);
    }

    void SpellHit(Unit* caster, SpellInfo const* spell) override
    {
        if (spell->Id != SPELL_HOT_ROD_KNOCKBACK)
            return;

        Player* player = caster->ToPlayer();
        if (!player || !me->IsAlive())
            return;

        // K-C1: the knockback now runs whenever the Hot Rod drives forward (E3), so a looter is run
        // over only by a driver on 14121 who still needs loot; for anyone else he is knocked aside,
        // drops the fight the hit started and walks back (review W2).
        if (me->GetEntry() == NPC_HIRED_LOOTER &&
            player->GetQuestStatus(QUEST_ROBBING_HOODS) == QUEST_STATUS_INCOMPLETE && !player->HasItemCount(ITEM_STOLEN_LOOT, STOLEN_LOOT_REQUIRED))
        {
            // K-C1 walk K3-M5: with no room for the Stolen Loot the looter is not run over (the loot would be lost with
            // him): the player gets the bag-full error and the looter is only pushed aside, as below.
            ItemPosCountVec dest;
            InventoryResult msg = player->CanStoreNewItem(NULL_BAG, NULL_SLOT, dest, ITEM_STOLEN_LOOT, 1);
            if (msg == EQUIP_ERR_OK)
            {
                player->AddItem(ITEM_STOLEN_LOOT, 1);
                me->setDeathState(JUST_DIED);
                return;
            }

            // Delta review D-M1: the cone hits 4 times a second - the error once per looter every 5 s.
            if (!_bagErrorTimer)
            {
                player->SendEquipError(msg, nullptr, nullptr, ITEM_STOLEN_LOOT);
                _bagErrorTimer = 5000;
            }
        }

        if (me->GetEntry() == NPC_HIRED_LOOTER)
        {
            Unit* vehicle = player->GetVehicleBase();
            Unit* victim = me->GetVictim();

            // Review M8: he is fighting someone else (a player on foot): keep that fight, no walk home.
            if (victim && victim != player && victim != vehicle)
                return;

            // Only the driver's (and his car's) threat goes; combat ends if nobody else is on the list.
            me->GetThreatManager().ClearThreat(player);
            if (vehicle)
                me->GetThreatManager().ClearThreat(vehicle);
            if (me->GetThreatManager().IsThreatListEmpty())
                me->CombatStop(true);

            _calmDriverGuid = player->GetGUID();
            _calmVehicleGuid = vehicle ? vehicle->GetGUID() : ObjectGuid::Empty;
            _calmTimer = 3000;
        }

        _homeTimer = 3000;
    }

private:
    uint32 _homeTimer;
    uint32 _calmTimer;
    uint32 _torchTimer;
    uint32 _bagErrorTimer;
    ObjectGuid _calmDriverGuid;
    ObjectGuid _calmVehicleGuid;
};

// ---------------------------------------------------------------------------
// K-C1 coverage 1.4: the Kezan Citizens notice the boss's new look (14109 / 14110 "The New You").
// - On accepting the quest (from the FBoK Bank Teller), the nearest citizen whispers "Hey look, it's
//   <name>. I bet <he/she>'s loaded. I hear that <he/she>'s going after the Trade Prince's job!"
//   (wiki The_New_You "On accept": whisper from a Kezan Citizen; BroadcastText 40307; creature_text
//   35063/35075 group 0).
// - When Szabo makes the Hip New Outfit (66781), a citizen nearby says "Szabo. He's so hot right now!"
//   (BroadcastText 40308, creature_text group 1). That a citizen says it is from KB's claim; the moment
//   is ours (no source places it).
// Neither TDB has rows for these lines. Citizens out of range: nothing is said.
// ---------------------------------------------------------------------------
enum KezanNewYou
{
    QUEST_THE_NEW_YOU_MALE          = 14109,
    QUEST_THE_NEW_YOU_FEMALE        = 14110,
    NPC_KEZAN_CITIZEN_A             = 35063,
    NPC_KEZAN_CITIZEN_B             = 35075,
    TALK_CITIZEN_NEW_YOU_LOADED     = 0,
    TALK_CITIZEN_SZABO_HOT          = 1,
};

static Creature* FindNearestKezanCitizen(Player* player, float range)
{
    Creature* a = player->FindNearestCreature(NPC_KEZAN_CITIZEN_A, range);
    Creature* b = player->FindNearestCreature(NPC_KEZAN_CITIZEN_B, range);
    if (!a)
        return b;
    if (!b)
        return a;
    return player->GetDistance(a) <= player->GetDistance(b) ? a : b;
}

// 14109 / 14110 (quest_template_addon ScriptName)
class quest_kezan_the_new_you : public QuestScript
{
public:
    quest_kezan_the_new_you() : QuestScript("quest_kezan_the_new_you") { }

    void OnQuestStatusChange(Player* player, Quest const* /*quest*/, QuestStatus oldStatus, QuestStatus newStatus) override
    {
        if (oldStatus != QUEST_STATUS_NONE || newStatus != QUEST_STATUS_INCOMPLETE)
            return;

        if (Creature* citizen = FindNearestKezanCitizen(player, 40.0f))
            if (citizen->IsAIEnabled && !citizen->IsInCombat())
                citizen->AI()->Talk(TALK_CITIZEN_NEW_YOU_LOADED, player);
    }
};

// 66781 The New You: Create Hip New Outfit (cast by the player on himself from Szabo's gossip)
class spell_kezan_create_hip_new_outfit : public SpellScript
{
    PrepareSpellScript(spell_kezan_create_hip_new_outfit);

    void HandleAfterCast()
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        if (!player)
            return;

        if (Creature* citizen = FindNearestKezanCitizen(player, 25.0f))
            if (citizen->IsAIEnabled && !citizen->IsInCombat())
                citizen->AI()->Talk(TALK_CITIZEN_SZABO_HOT, player);
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_kezan_create_hip_new_outfit::HandleAfterCast);
    }
};

// ---------------------------------------------------------------------------
// 14125 "447": Gasbot Control Panel (gameobject 201736, type 22, spell 70253)
// summons the Gasbot (70252 -> 37598); it flies to KTC Headquarters, blows up
// and credits the player (AshamaneCore spell_summon_gasbot / npc_kezan_gasbot).
// The Defective Generator / Leaky Stove / Flammable Bed objectives are plain
// quest goobers (data1 = 14125); their visuals are spell_447_sabotage_visual
// (zone_kezan_escape.cpp).
// U2 (KB): the credit came only from MovementInform, i.e. only if a ground path
// from the panel into HQ exists. A Detour query on the live 0648 mmaps finds one
// (panel -8422.5,1325.7 -> -8424.8,1359.5 -> -8426.7,1365.3 -> target, 43 yd,
// 2026-12-01), so the path-found walk stays; if it has not arrived 30 s after
// leaving (no path, blocked) the Gasbot is put at the target and explodes there,
// so the credit no longer depends on the path. On arrival it also joins phase 128,
// the one the credit moves the player into, so he sees it burn instead of
// losing it the moment 447 completes (ours).
// ---------------------------------------------------------------------------
enum Quest447
{
    QUEST_447                       = 14125,
    NPC_GASBOT                      = 37598,

    SPELL_GASBOT_SUMMON             = 70252,
    SPELL_GASBOT_SUMMON_VISUAL      = 70254,
    SPELL_GASBOT_GAS_STREAM         = 70256,
    SPELL_GASBOT_BIG_FIRE           = 70259,
    SPELL_GASBOT_EXPLOSION          = 70262,

    POINT_GASBOT_HEADQUARTERS       = 1,
    PHASE_447_COMPLETE              = 128,  // phase_definitions zone 4737: 14125 complete or rewarded
    GASBOT_ARRIVAL_TIMEOUT          = 30000,
};

// 70253
class spell_summon_gasbot : public SpellScript
{
    PrepareSpellScript(spell_summon_gasbot);

    void HandleHit(SpellEffIndex /*effIndex*/)
    {
        Unit* caster = GetCaster();
        Player* player = caster ? caster->ToPlayer() : nullptr;
        if (!player || player->GetQuestStatus(QUEST_447) != QUEST_STATUS_INCOMPLETE)
            return;

        player->CastSpell(player, SPELL_GASBOT_SUMMON, true);
        player->CastSpell(player, SPELL_GASBOT_SUMMON_VISUAL, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_summon_gasbot::HandleHit, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 37598 Gasbot (only the summoned copy moves; the parked spawn stays decoration)
struct npc_kezan_gasbot : public ScriptedAI
{
    npc_kezan_gasbot(Creature* creature) : ScriptedAI(creature), _startTimer(0), _despawnTimer(0), _arrivalTimer(0), _arrived(false) { }

    void Reset() override
    {
        _startTimer = 0;
        _despawnTimer = 0;
        _arrivalTimer = 0;
    }

    void OnCharmed(bool /*apply*/) override { }

    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void IsSummonedBy(Unit* summoner) override
    {
        _summonerGuid = summoner->GetGUID();
        me->CastSpell(me, SPELL_GASBOT_GAS_STREAM, true);
        _startTimer = 500;
    }

    void UpdateAI(uint32 diff) override
    {
        if (_startTimer)
        {
            if (_startTimer <= diff)
            {
                _startTimer = 0;
                me->GetMotionMaster()->MovePoint(POINT_GASBOT_HEADQUARTERS, -8423.85f, 1365.88f, 104.7f);
                _arrivalTimer = GASBOT_ARRIVAL_TIMEOUT;
            }
            else
                _startTimer -= diff;
        }

        if (_arrivalTimer)
        {
            if (_arrivalTimer <= diff)
            {
                _arrivalTimer = 0;
                me->GetMotionMaster()->Clear();
                me->NearTeleportTo(-8423.85f, 1365.88f, 104.7f, me->GetOrientation());
                Arrive();
            }
            else
                _arrivalTimer -= diff;
        }

        if (_despawnTimer)
        {
            if (_despawnTimer <= diff)
            {
                _despawnTimer = 0;
                me->DespawnOrUnsummon();
            }
            else
                _despawnTimer -= diff;
        }
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE || id != POINT_GASBOT_HEADQUARTERS)
            return;

        Arrive();
    }

    void Arrive()
    {
        if (_arrived)
            return;
        _arrived = true;
        _arrivalTimer = 0;

        me->SetPhaseMask(me->GetPhaseMask() | PHASE_447_COMPLETE, true);
        me->CastSpell(me, SPELL_GASBOT_BIG_FIRE, true);
        me->CastSpell(me, SPELL_GASBOT_EXPLOSION, true);
        _despawnTimer = 15000;

        if (Player* player = ObjectAccessor::GetPlayer(*me, _summonerGuid))
            player->KilledMonsterCredit(me->GetEntry());
    }

private:
    ObjectGuid _summonerGuid;
    uint32 _startTimer;
    uint32 _despawnTimer;
    uint32 _arrivalTimer;
    bool _arrived;
};

// ---------------------------------------------------------------------------
// 66912 "Fireworks" (party bar, "Life of the Party"): effect 1 launches one of
// the three cosmetic firework spells on the caster (AshamaneCore
// spell_kezan_fireworks). The partygoers' needs are plain SmartAI.
// ---------------------------------------------------------------------------
class spell_kezan_fireworks : public SpellScript
{
    PrepareSpellScript(spell_kezan_fireworks);

    void HandleFireworks(SpellEffIndex /*effIndex*/)
    {
        static uint32 const fireworks[3] = { 66917, 66918, 66919 }; // blue, green, red
        if (Unit* caster = GetCaster())
            caster->CastSpell(caster, fireworks[urand(0, 2)], true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_kezan_fireworks::HandleFireworks, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// ---------------------------------------------------------------------------
// 14126 "Life Savings": the reward spell 91847 plays movie 22 (core effect 45)
// and puts the screen effect on; when the client reports the movie finished
// (Player::GetMovie() is reset by CMSG_COMPLETE_MOVIE) the player is bound and
// teleported to the Lost Isles with 74100 (AshamaneCore spell_life_saving_complete,
// which used a movie-complete hook this core does not have, so the movie id is
// polled). Fallback after 4 minutes in case the client never answers.
// KB-B1 / L1 hand-off H5: 91847's spell_linked_spell rows (-> 74100 and 69010 Near Death, LoA
// world data, no TDB has them) already bind and teleport the player at the turn-in, behind the
// movie. That is kept on purpose: the bind and the new position are on the player before the
// movie starts, so a logout during it no longer strands him on Kezan. After the movie only the
// screen effect is removed; 74100 is cast again only if he is still on Kezan (the linked cast
// failed). A logout during the movie is finished by player_kezan_life_savings (zone_kezan_escape.cpp).
// ---------------------------------------------------------------------------
enum LifeSavings
{
    SPELL_LIFE_SAVINGS_COMPLETE         = 91847,
    SPELL_LIFE_SAVINGS_TELEPORT         = 74100,
    LIFE_SAVINGS_POLL_MS                = 500,
    LIFE_SAVINGS_TIMEOUT_MS             = 240000,
};

static void FinishLifeSavings(Player* player, uint32 elapsed)
{
    if (elapsed < LIFE_SAVINGS_TIMEOUT_MS && player->GetMovie())
    {
        player->m_Events.Schedule(LIFE_SAVINGS_POLL_MS, [player, elapsed]()
        {
            FinishLifeSavings(player, elapsed + LIFE_SAVINGS_POLL_MS);
        });
        return;
    }

    player->RemoveAurasDueToSpell(SPELL_LIFE_SAVINGS_COMPLETE);

    // Kezan (zone 4737) lies west of x = -7000 on map 648, the Lost Isles far to the east.
    if (player->GetMapId() == 648 && player->GetPositionX() < -7000.0f)
        player->CastSpell(player, SPELL_LIFE_SAVINGS_TELEPORT, true);
}

// 91847
class spell_life_saving_complete : public SpellScript
{
    PrepareSpellScript(spell_life_saving_complete);

    void HandleAfterHit()
    {
        Unit* target = GetHitUnit();
        Player* player = target ? target->ToPlayer() : nullptr;
        if (!player)
            return;

        // Give the movie packet a second to start before polling for its end.
        player->m_Events.Schedule(1000, [player]()
        {
            FinishLifeSavings(player, 1000);
        });
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_life_saving_complete::HandleAfterHit);
    }
};
} // namespace KezanGoblin

// #438: the Lost Isles half of the Goblin start (same map 648) lives in its own
// files but registers through AddSC_kezan, so ScriptLoader.cpp needs no edit.
void AddSC_lost_isles();          // zone_lost_isles.cpp (crash landing -> Town-In-A-Box defence)
void AddSC_lost_isles_volcano();  // zone_lost_isles_volcano.cpp (Oomlot -> Gallywix -> Orgrimmar)
void AddSC_kezan_escape();        // zone_kezan_escape.cpp (Life Savings ride and hand-off, 447 / Bazillion Macaroons visuals)

void AddSC_kezan()
{
    AddSC_lost_isles();
    AddSC_lost_isles_volcano();
    AddSC_kezan_escape();

    new creature_script<npc_sister_goldskimmer>("npc_sister_goldskimmer");
    new quest_rolling_with_my_homies();
    new creature_script<npc_hot_rod_rolling_my_homies>("npc_hot_rod_rolling_my_homies");
    new spell_script<spell_radio>("spell_radio");
    new creature_script<npc_homies>("npc_homies");
    new creature_script<npc_homies_summon>("npc_homies_summon");
    new player_kezan_homie_followers();

    // #438 dev A: Kezan level 1-5 quests (see namespace KezanGoblin above).
    new KezanGoblin::npc_gw();
    new KezanGoblin::quest_fourth_and_goal();
    new creature_script<KezanGoblin::npc_boucanier_gob>("npc_boucanier_gob");
    new creature_script<KezanGoblin::npc_shark_gob>("npc_shark_gob");
    new creature_script<KezanGoblin::npc_fourth_and_goal_target>("npc_fourth_and_goal_target");
    new spell_script<KezanGoblin::spell_fourth_and_goal_kick_footbomb>("spell_fourth_and_goal_kick_footbomb");
    new spell_script<KezanGoblin::spell_great_bank_heist_vault_interact>("spell_great_bank_heist_vault_interact");
    new creature_script<KezanGoblin::npc_first_bank_of_kezan_vault>("npc_first_bank_of_kezan_vault");
    new spell_script<KezanGoblin::spell_great_bank_heist_vault_tool>("spell_great_bank_heist_vault_tool");
    new spell_script<KezanGoblin::spell_kabummbomb>("spell_kabummbomb");
    new creature_script<KezanGoblin::npc_citoyen_gob>("npc_citoyen_gob");
    new KezanGoblin::quest_kezan_the_new_you();
    new spell_script<KezanGoblin::spell_kezan_create_hip_new_outfit>("spell_kezan_create_hip_new_outfit");
    new spell_script<KezanGoblin::spell_summon_gasbot>("spell_summon_gasbot");
    new creature_script<KezanGoblin::npc_kezan_gasbot>("npc_kezan_gasbot");
    new spell_script<KezanGoblin::spell_kezan_fireworks>("spell_kezan_fireworks");
    new spell_script<KezanGoblin::spell_life_saving_complete>("spell_life_saving_complete");
}

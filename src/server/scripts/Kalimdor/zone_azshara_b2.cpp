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
SDName: Azshara, Archmage Xylem's trials
SDComment: Quest support: 14296 Watch Your Step, 14300 The Trial of Fire, 24478 The Trial of Frost, 24479 The Trial of Shadow
SDCategory: Azshara
EndScriptData */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "CreatureTextMgr.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "WorldSession.h"
#include "GameObject.h"
#include "Map.h"
#include "MotionMaster.h"
#include "SpellMgr.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "TemporarySummon.h"
#include "MoveSpline.h"

enum XylemTrials
{
    // Portal stones at the summit
    SPELL_SEE_SHADOW_PORTAL             = 68694,
    SPELL_SEE_FIRE_PORTAL               = 68695,
    SPELL_SEE_FROST_PORTAL              = 68696,
    SPELL_SEE_QUEST_INVIS_1             = 68653,

    AREA_TRIAL_OF_FIRE                  = 4799,
    AREA_TRIAL_OF_SHADOW                = 4800,
    AREA_ARCANE_PINNACLE                = 4801,
    AREA_TRIAL_OF_FROST                 = 5333,

    NPC_IMAGE_OF_XYLEM_BASE             = 36334,
    NPC_IMAGE_OF_XYLEM_FIRE             = 36335,
    NPC_IMAGE_OF_XYLEM_FROST            = 36336,
    NPC_IMAGE_OF_XYLEM_SHADOW           = 36337,
    NPC_IMAGE_OF_XYLEM_SUMMIT           = 36361,
    NPC_ZOEY_WIZZLESPARK                = 36365,

    // The Images' instruction lines (creature_text groups, boss whispers)
    TRIAL_INSTRUCTION_FIRST_DELAY       = 1500,
    TRIAL_INSTRUCTION_INTERVAL          = 6000,

    // 14296 Watch Your Step
    QUEST_WATCH_YOUR_STEP               = 14296,
    SPELL_ENERGIZED                     = 68613,
    SPELL_ARCANE_DETONATION_TRIGGER     = 68606,
    SPELL_ARCANE_DETONATION             = 68602,
    SPELL_ARCANE_PUZZLE_CREDIT_FORCE    = 68681,
    NPC_ARCANE_DETONATION               = 36295,
    GO_LATENT_ENERGY                    = 195367,
    GO_LATENT_ENERGY_2                  = 196407,
    SPAWN_ARCANE_CREDIT_BUNNY_SUMMIT    = 311456,
    ENERGIZED_STACKS_NEEDED             = 6,
    ENERGY_PAD_ARMING_MIN               = 800,
    ENERGY_PAD_ARMING_MAX               = 1600,
    ARCANE_DETONATION_LIFETIME          = 4500,
    TEXT_SUMMIT_CONGRATULATION          = 0,

    // 14300 The Trial of Fire
    SPELL_PRE_STRIKE                    = 66189,
    SPELL_FLAME_STRIKE                  = 66190,
    SPELL_ACTIVATION_TRIGGER            = 66194,
    SPELL_FIZZLE                        = 66222,
    SPELL_FIRE_DANCING                  = 66212,
    NPC_FIRE_PILLAR_BUNNY               = 34773,
    NPC_FIRE_PILLAR_CONTROLLER          = 34774,
    NPC_DARWIN                          = 36368,
    FIRE_PULSE_INTERVAL                 = 4500,
    FIRE_FIRST_PULSE                    = 4000,
    FIRE_DARWIN_DELAY                   = 1000,
    FIRE_GLOWING_MIN                    = 7,
    FIRE_GLOWING_MAX                    = 9,
    FIRE_IDLE_RUNES                     = 3,

    // 24478 The Trial of Frost
    SPELL_ESSENCE_OF_ICE                = 68189,
    SPELL_CHILLED_GROUND                = 66757,
    SPELL_FROST_BURST                   = 66743,
    NPC_EYE_OF_FROST                    = 35064,
    NPC_EYE_OF_FROST_BEAM_BUNNY         = 35065,
    CHILLED_GROUND_INTERVAL             = 118000,
    FROSTBURN_REACH_HEIGHT              = 4,

    // 24479 The Trial of Shadow
    SPELL_UNDER_THE_LOOMING_SHADOW      = 69863,
    SPELL_SHADOW_BAIT                   = 69862,
    SPELL_SHADOW_PUZZLE_CREDIT          = 68651,
    SPELL_SOUL_CONSUMPTION              = 68242,
    NPC_WEEPING_SOUL                    = 35913,
    NPC_SHADOW_PORTAL_BUNNY             = 36345,
    GO_SHADOW_RUNE                      = 195661,
    SPELL_SUMMON_WEEPING_SOUL_MISSILE   = 69881,
    MAX_WEEPING_SOULS_PER_PLAYER        = 12,
    WEEPING_SOUL_SLOW_TICKS             = 5,
    POINT_WEEPING_SOUL_PORTAL           = 1
};

static bool IsTrialTarget(Player const* player)
{
    return player && player->IsInWorld() && player->IsAlive() && !player->IsGameMaster();
}

// The instruction lines of a trial ("a series of warnings flash across the screen", broadcast texts 50209-50232): the trial's
// Image whispers them to one player, one line every six seconds. Each line looks its speaker up again, so a player who has left
// hears no more of them. When they are said is ours: nothing describes it
static void WhisperTrialInstructions(Player* player, uint32 speakerEntry, uint8 firstGroup, uint8 count, uint32 areaId)
{
    for (uint8 i = 0; i < count; ++i)
    {
        uint8 group = firstGroup + i;
        player->m_Events.AddLambdaEventAtOffset([player, speakerEntry, group, areaId]()
        {
            if (!player->IsInWorld() || player->GetSession()->PlayerLogout() || player->GetAreaId() != areaId)
                return;

            if (Creature* speaker = player->FindNearestCreature(speakerEntry, 150.0f))
                sCreatureTextMgr->SendChat(speaker, group, player);
        }, TRIAL_INSTRUCTION_FIRST_DELAY + i * TRIAL_INSTRUCTION_INTERVAL);
    }
}

// 68694 - See Shadow Portal, 68695 - See Fire Portal, 68696 - See Frost Portal
// The portal stones. Three portals stand on one spot at the summit, each seen only with its own stone's detection; effects 1
// and 2 of each spell name the other two, which a new stone takes away: "click the different stones and the portal will change
// colors appropriately"
class spell_azshara_see_trial_portal : public SpellScript
{
    PrepareSpellScript(spell_azshara_see_trial_portal);

    void HandleAfterHit()
    {
        Unit* target = GetHitUnit();
        if (!target)
            return;

        for (uint32 spellId : { SPELL_SEE_SHADOW_PORTAL, SPELL_SEE_FIRE_PORTAL, SPELL_SEE_FROST_PORTAL })
            if (spellId != GetSpellInfo()->Id)
                target->RemoveAurasDueToSpell(spellId);
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_azshara_see_trial_portal::HandleAfterHit);
    }
};

// 14296 Watch Your Step

struct EnergyPadLanding
{
    uint32 padSpawnId;
    float x, y, z;
    float arc;
};

// Where each Latent Energy pad throws the player: onto the ledge of the next pad, 12 to 26 yd short of it, with that ledge's
// Energy Conduit on the way ("the conduits are stationary on some of the platform between where you land and where you take
// off", "keep running toward the next jump pad and click the conduits on the way"). The points are ours (no source gives
// them): level ground for 3 yd around, a walk to the pad without a step, the conduit 5 to 8 yd ahead and within 4 yd of the
// straight line. The order is ours too: the twelve pads alternate between the two templates (195367 casts Energy Jump, 196407
// Energy Jump 2) and wind once and three quarters round the pinnacle. Pad 183656 stands on a slope with no level ground at
// its height within 30 yd: its landing is the gentlest spot beside it (28 degrees), 3.4 yd from the pad. Heights are the terrain's; arc is the top of the flight above the straight line,
// the least that clears the terrain by 1.5 yd
static EnergyPadLanding const energyPadLandings[] =
{
    { 183663, 4840.95f, -6441.34f,  19.7f, 17.0f }, // in the water -> the first ledge: the Image, conduit 171288, 32 yd to pad 183662
    { 183662, 4853.96f, -6502.41f,  26.3f, 12.0f }, // -> conduit 171290 -> pad 183664 (16 yd)
    { 183664, 4894.67f, -6541.92f,  32.1f, 11.0f }, // -> pad 183665 (15 yd)
    { 183665, 4944.67f, -6545.52f,  38.1f, 12.0f }, // -> conduit 4101901 -> pad 183655 (26 yd)
    { 183655, 4991.37f, -6496.10f,  63.4f, 20.0f }, // -> pad 183659 (16 yd)
    { 183659, 4992.52f, -6439.27f,  83.3f, 17.0f }, // -> conduit 4101902 -> pad 183654 (21 yd)
    { 183654, 4932.40f, -6406.51f,  89.2f, 12.0f }, // -> pad 183660 (14 yd)
    { 183660, 4902.54f, -6434.17f, 121.2f, 22.0f }, // -> the slope beside pad 183656 (3.4 yd)
    { 183656, 4886.25f, -6471.94f, 108.6f, 14.0f }, // -> conduit 171289 -> pad 183661 (15 yd)
    { 183661, 4935.55f, -6503.29f, 121.6f, 17.0f }, // -> pad 183653 (12 yd)
    { 183653, 4971.07f, -6474.85f, 134.3f, 14.0f }, // -> conduit 4101900 -> pad 183666 (15 yd)
    { 183666, 4940.07f, -6458.68f, 161.0f, 19.0f }  // -> the summit, beside Xylem's Image
};

// 66860 - Energy Jump, 68583 - Energy Jump 2
// Cast by the player a Latent Energy pad caught (the pad is a trap: every second it makes the nearest player within 3 yd cast
// this). The jump's destination is "a nearby entry" with nothing to say which, so the core would take the nearest object of
// any kind and hop the player on the spot: the pad he stands on names the landing instead.
// "Pause next to or on them, it takes them just a sec to activate"; "running over it wrecked it": a pad's catch only arms it
// for the players standing on it, and its next catch, a second later, throws those it had armed. Everybody within the pad's
// 3 yd is taken at each catch, not only the nearest player the trap picked, so that several climbers on one pad are armed
// and thrown together. The trap's own one second arming (startDelay) is applied by the core to owned traps only
class spell_azshara_energy_jump : public SpellScript
{
    PrepareSpellScript(spell_azshara_energy_jump);

    struct ArmedPad
    {
        uint32 padSpawnId;
        uint32 time;
    };

    // Was this player armed by the same pad at its last catch? If not he is armed now. Map 1 is one map: its objects are
    // updated by one thread
    static bool IsArmed(Unit const* climber, uint32 padSpawnId)
    {
        static std::map<ObjectGuid, ArmedPad> armed;

        uint32 now = getMSTime();
        std::map<ObjectGuid, ArmedPad>::iterator itr = armed.find(climber->GetGUID());
        if (itr != armed.end() && itr->second.padSpawnId == padSpawnId)
        {
            uint32 waited = getMSTimeDiff(itr->second.time, now);
            if (waited < ENERGY_PAD_ARMING_MIN)
                return false;

            if (waited <= ENERGY_PAD_ARMING_MAX)
            {
                armed.erase(itr);
                return true;
            }
        }

        if (armed.size() > 200)
            armed.clear();

        armed[climber->GetGUID()] = { padSpawnId, now };
        return false;
    }

    void HandleJump(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);

        Unit* caster = GetCaster();

        GameObject* pad = nullptr;
        for (uint32 entry : { GO_LATENT_ENERGY, GO_LATENT_ENERGY_2 })
            if (GameObject* go = caster->FindNearestGameObject(entry, 8.0f))
                if (!pad || caster->GetExactDistSq(go) < caster->GetExactDistSq(pad))
                    pad = go;

        if (!pad)
            return;

        EnergyPadLanding const* landing = nullptr;
        for (EnergyPadLanding const& candidate : energyPadLandings)
            if (candidate.padSpawnId == pad->GetDBTableGUIDLow())
                landing = &candidate;

        if (!landing)
            return;

        std::list<Player*> climbers;
        caster->GetPlayerListInGrid(climbers, 8.0f);
        for (Player* climber : climbers)
        {
            if (!IsTrialTarget(climber) || climber->IsInFlight() || !climber->movespline->Finalized() || climber->GetExactDist(pad) > 3.0f)
                continue;

            if (!IsArmed(climber, landing->padSpawnId))
                continue;

            // About two seconds in the air
            float dist = climber->GetExactDist2d(landing->x, landing->y);
            float speedXY = std::max(15.0f, std::min(dist / 2.0f, 35.0f));
            float speedZ = std::sqrt(2.0f * float(Movement::gravity) * landing->arc);
            climber->GetMotionMaster()->MoveJump(landing->x, landing->y, landing->z, speedXY, speedZ);
        }
    }

    void Register() override
    {
        OnEffectLaunch += SpellEffectFn(spell_azshara_energy_jump::HandleJump, EFFECT_0, SPELL_EFFECT_JUMP_DEST);
    }
};

// 68612 - Arcane Detonation Targetting
// Every 5 s from each Arcane Detonation Bunny, at the players within 30 yd: the bunny sends a missile (68606) to where each one
// stands, and an Arcane Detonation (68601) appears there. One orb for each climber at each pulse; an orb is gone before the
// next pulse (npc_azshara_arcane_detonation), so a bunny never has more of them than it has climbers
class spell_azshara_arcane_detonation_targetting : public SpellScript
{
    PrepareSpellScript(spell_azshara_arcane_detonation_targetting);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* target) { return !IsTrialTarget(target->ToPlayer()); });
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        if (Unit* target = GetHitUnit())
            GetCaster()->CastSpell(target, SPELL_ARCANE_DETONATION_TRIGGER, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_arcane_detonation_targetting::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        OnEffectHitTarget += SpellEffectFn(spell_azshara_arcane_detonation_targetting::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 36295 - Arcane Detonation
// The orb that falls where a climber stood. It only waits: its aura 67921 pulses every 2 s (below). Ours: an orb that caught
// nobody on its second pulse is gone after 4.5 s instead of the summon's 60 s. The landing spots are the same for everybody,
// and an orb left lying on one would blast the next climber as he touched down, which no source describes
struct npc_azshara_arcane_detonation : public ScriptedAI
{
    npc_azshara_arcane_detonation(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->DespawnOrUnsummon(ARCANE_DETONATION_LIFETIME);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void DamageTaken(Unit* /*attacker*/, uint32& damage) override
    {
        damage = 0;
    }

    void UpdateAI(uint32 /*diff*/) override { }
};

// 67926 - Arcane Detection Pulse
// Every 2 s from an Arcane Detonation: a player within 10 yd sets it off (68602), once, and it is gone. The 2 s are the time a
// climber has to move on. The pulse's own targets are every unit within 10 yd (an area of "entries"; the conditions table
// narrows it to players): the script looks for a living player who is not a game master itself.
// The same pulse is the Arcane Charge's (35762, Renewable Resource 14250), which looks for Balboa and must never go off on a
// player: only the trial's orb is handled here
class spell_azshara_arcane_detection_pulse : public SpellScript
{
    PrepareSpellScript(spell_azshara_arcane_detection_pulse);

    void HandleAfterCast()
    {
        Creature* caster = GetCaster()->ToCreature();
        if (!caster || caster->GetEntry() != NPC_ARCANE_DETONATION || !caster->IsAlive())
            return;

        std::list<Player*> players;
        caster->GetPlayerListInGrid(players, 10.0f);
        for (Player* player : players)
        {
            if (!IsTrialTarget(player))
                continue;

            caster->CastSpell(caster, SPELL_ARCANE_DETONATION, true);
            caster->DespawnOrUnsummon(500);
            return;
        }
    }

    void Register() override
    {
        AfterCast += SpellCastFn(spell_azshara_arcane_detection_pulse::HandleAfterCast);
    }
};

// 68602 - Arcane Detonation
// 47 to 52 damage, a knockback (24 / 18) and 20 s of safe fall for whoever is within 8 yd: "hurl you into the waters below".
// All three effects take every unit within 8 yd (an area of "entries", which looks at no faction): pets, other orbs and game
// masters too. The conditions table narrows it to players; the living players in reach are taken by hand here
class spell_azshara_arcane_detonation : public SpellScript
{
    PrepareSpellScript(spell_azshara_arcane_detonation);

    void SelectPlayers(std::list<WorldObject*>& targets)
    {
        targets.clear();

        std::list<Player*> players;
        GetCaster()->GetPlayerListInGrid(players, 8.0f);
        for (Player* player : players)
            if (IsTrialTarget(player))
                targets.push_back(player);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_arcane_detonation::SelectPlayers, EFFECT_0, TARGET_UNIT_DEST_AREA_ENTRY);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_arcane_detonation::SelectPlayers, EFFECT_1, TARGET_UNIT_DEST_AREA_ENTRY);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_arcane_detonation::SelectPlayers, EFFECT_2, TARGET_UNIT_DEST_AREA_ENTRY);
    }
};

// Standing at the top with all six charges and the quest still open: not flying, not falling and not still in the last pad's
// arc ("didn't turn yellow until I actually landed")
static bool HasFinishedTheClimb(Player const* player)
{
    return IsTrialTarget(player)
        && player->GetQuestStatus(QUEST_WATCH_YOUR_STEP) == QUEST_STATUS_INCOMPLETE
        && player->GetAuraCount(SPELL_ENERGIZED) >= ENERGIZED_STACKS_NEEDED
        && !player->IsFlying() && !player->IsFalling() && player->movespline->Finalized();
}

// 36408 - Arcane Credit Bunny
// Four stand at the summit. Three are the glow of the portal stones; the one beside Xylem's Image (spawn 311456) is the end of
// the climb: once a second it casts 68681 while somebody within 20 yd has earned it (the second is ours)
struct npc_azshara_arcane_credit_bunny : public ScriptedAI
{
    npc_azshara_arcane_credit_bunny(Creature* creature) : ScriptedAI(creature), _timer(1 * IN_MILLISECONDS) { }

    void UpdateAI(uint32 diff) override
    {
        if (me->GetSpawnId() != SPAWN_ARCANE_CREDIT_BUNNY_SUMMIT)
            return;

        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }

        _timer = 1 * IN_MILLISECONDS;

        std::list<Player*> players;
        me->GetPlayerListInGrid(players, 20.0f);
        for (Player* player : players)
        {
            if (HasFinishedTheClimb(player))
            {
                me->CastSpell(me, SPELL_ARCANE_PUZZLE_CREDIT_FORCE, true);
                return;
            }
        }
    }

private:
    uint32 _timer;
};

// 68681 - Arcane Puzzle Credit Forcecast
// Makes the players within 20 yd of the summit bunny cast 68650 (credit) on themselves. The credit spell carries no check of its
// own: only those who landed at the top with six charges of Energized are let through. Zoey and Xylem's Image then congratulate
// the climber, heard by him alone (said to one player: ours)
class spell_azshara_arcane_puzzle_credit_forcecast : public SpellScript
{
    PrepareSpellScript(spell_azshara_arcane_puzzle_credit_forcecast);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        targets.remove_if([](WorldObject* target) { return !HasFinishedTheClimb(target->ToPlayer()); });
    }

    void HandleForceCast(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetHitPlayer();
        if (!player)
            return;

        if (Creature* zoey = player->FindNearestCreature(NPC_ZOEY_WIZZLESPARK, 50.0f))
            zoey->AI()->Talk(TEXT_SUMMIT_CONGRATULATION, player);

        player->m_Events.AddLambdaEventAtOffset([player]()
        {
            if (!player->IsInWorld() || player->GetSession()->PlayerLogout())
                return;

            if (Creature* xylem = player->FindNearestCreature(NPC_IMAGE_OF_XYLEM_SUMMIT, 50.0f))
                xylem->AI()->Talk(TEXT_SUMMIT_CONGRATULATION, player);
        }, 3 * IN_MILLISECONDS);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_arcane_puzzle_credit_forcecast::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        OnEffectHitTarget += SpellEffectFn(spell_azshara_arcane_puzzle_credit_forcecast::HandleForceCast, EFFECT_0, SPELL_EFFECT_FORCE_CAST);
    }
};

// 14296 - Watch Your Step
// Taken from the Image at the foot of the pinnacle, who then explains the climb (broadcast texts 50228-50232)
class quest_azshara_watch_your_step : public QuestScript
{
public:
    quest_azshara_watch_your_step() : QuestScript("quest_azshara_watch_your_step") { }

    void OnQuestStatusChange(Player* player, Quest const* /*quest*/, QuestStatus oldStatus, QuestStatus newStatus) override
    {
        if (oldStatus == QUEST_STATUS_NONE && newStatus == QUEST_STATUS_INCOMPLETE && player->GetAreaId() == AREA_ARCANE_PINNACLE)
            WhisperTrialInstructions(player, NPC_IMAGE_OF_XYLEM_BASE, 0, 5, AREA_ARCANE_PINNACLE);
    }
};

// 14300 The Trial of Fire

template <class T>
static void ShuffleFireRunes(std::vector<T>& items)
{
    for (uint32 i = items.size(); i > 1; --i)
        std::swap(items[i - 1], items[urand(0, i - 1)]);
}

// 34774 - Fire Pillar Controller Bunny
// Runs the field of fifteen fire runes (Fire Pillar Bunny 34773) while a player is on the platform, with the trial's own
// spells (the DBC block 66187-66222; achievement 5448 counts hits of 66212 and starts over on a hit of 66190).
// A rune that is going to burst glows for four seconds (66189 Pre Strike). Every 4.5 s comes the burst: most of the glowing
// runes strike (66190 Flame Strike: 87 to 102 fire damage within 5 yd) and each of those sends bolts (66194 Activation
// Trigger, a missile that reaches the runes within 12 yd) to one or more of the runes beside it, which glow in turn and
// burst next. Some of the glowing runes fizzle with black smoke instead (66222 Fizzle): no bolt goes to them at that burst,
// they do not fire in the following one, and a player who stands on one when that burst comes gains Fire Dancing (66212).
// A smoking rune goes on smoking, and giving Fire Dancing at every burst, until a bolt jumps to it: then it glows and
// bursts next ("sometimes you can even stand on the same rune as long as no fireball jumps to it"). About two runes
// smoke at a time, one at least; a smoking rune keeps on for 1.4 bursts on average before a bolt finds it. A player struck in two bursts running loses all his Fire Dancing ("getting hit by
// multiple bursts in a row will require you to start over", 50221); one hit costs health and the achievement only.
// Darwin goes to a smoking rune a second after each burst.
// Sourced: the bursts every few seconds, the bolts that name the next runes, the puffs of smoke on runes that fizzle "rather
// than burst flame" and will not fire in the following burst, "watch for one of these to happen nearby then run to it, stand on
// it as the others burst" (broadcast texts 50216-50220, Wowhead 14300 2010-07-08), Darwin (2010-11-28).
// Ours: the 4.5 s (the four seconds of the glow plus the bolt's flight; the smoke is kept up as long), how many runes glow
// (seven to nine if the bolts can reach as many) and smoke, "in a row" read as two consecutive bursts, Darwin's one slip in six, and that Fire Dancing comes with the burst: in the
// data Fizzle gives it at once, to whoever happens to stand on the rune as it starts to smoke, which rewards nobody for
// reading the field. Nothing throws the player: no source has it
struct npc_azshara_fire_pillar_controller : public ScriptedAI
{
    npc_azshara_fire_pillar_controller(Creature* creature) : ScriptedAI(creature),
        _checkTimer(1 * IN_MILLISECONDS), _pulseTimer(0), _darwinTimer(0), _running(false) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    bool IsBoltTarget(ObjectGuid from, ObjectGuid to) const
    {
        return _bolts.count(std::make_pair(from, to)) != 0;
    }

    // A player a Flame Strike hit. Struck at the last burst too: he starts over
    void PlayerStruck(Player* player)
    {
        _struck.insert(player->GetGUID());
        if (_struckLastBurst.count(player->GetGUID()))
            player->RemoveAurasDueToSpell(SPELL_FIRE_DANCING);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer <= diff)
        {
            _checkTimer = 1 * IN_MILLISECONDS;
            CheckPlayers();
        }
        else
            _checkTimer -= diff;

        if (!_running)
            return;

        if (_darwinTimer)
        {
            if (_darwinTimer <= diff)
            {
                _darwinTimer = 0;
                MoveDarwin();
            }
            else
                _darwinTimer -= diff;
        }

        if (_pulseTimer <= diff)
        {
            _pulseTimer = FIRE_PULSE_INTERVAL;
            Burst();
        }
        else
            _pulseTimer -= diff;
    }

private:
    void CheckPlayers()
    {
        std::list<Player*> players;
        me->GetPlayerListInGrid(players, 60.0f);

        bool present = false;
        for (Player* player : players)
        {
            if (!IsTrialTarget(player) || player->GetAreaId() != AREA_TRIAL_OF_FIRE)
                continue;

            present = true;

            // The Image explains the trial once a visit, not again after a death or a relog on the platform
            if (_instructed.insert(player->GetGUID()).second)
                WhisperTrialInstructions(player, NPC_IMAGE_OF_XYLEM_FIRE, 0, 6, AREA_TRIAL_OF_FIRE);
        }

        // A player who has left the platform (in the world, somewhere else) hears the lines again on his next visit
        for (std::set<ObjectGuid>::iterator itr = _instructed.begin(); itr != _instructed.end();)
        {
            Player* player = ObjectAccessor::FindPlayer(*itr);
            if (player && player->IsInWorld() && player->GetAreaId() != AREA_TRIAL_OF_FIRE)
                itr = _instructed.erase(itr);
            else
                ++itr;
        }

        // A strike puts its rune in combat with the players it burned; the runes never fight, so it is dropped at once and
        // the players can mount between bursts, as they did
        for (Creature* rune : GetRunes())
            if (rune->IsInCombat())
                rune->CombatStop();

        if (!present)
        {
            _running = false;
            _glowing.clear();
            _smoking.clear();
            _bolts.clear();
            _struck.clear();
            _struckLastBurst.clear();
            _darwinTimer = 0;
            return;
        }

        if (_running)
            return;

        // A new round: the first runes glow, the first burst follows when the glow ends
        std::vector<Creature*> runes = GetRunes();
        if (runes.size() <= FIRE_IDLE_RUNES)
            return;

        Glow(runes, urand(FIRE_GLOWING_MIN, FIRE_GLOWING_MAX));

        _running = true;
        _pulseTimer = FIRE_FIRST_PULSE;
        _darwinTimer = FIRE_DARWIN_DELAY;
    }

    std::vector<Creature*> GetRunes() const
    {
        std::list<Creature*> found;
        me->GetCreatureListWithEntryInGrid(found, NPC_FIRE_PILLAR_BUNNY, 60.0f);

        std::vector<Creature*> runes;
        for (Creature* rune : found)
            if (rune->IsAlive())
                runes.push_back(rune);

        return runes;
    }

    // Without a bursting rune to send bolts (the start of a round): runes that do not smoke begin to glow by themselves
    void Glow(std::vector<Creature*> runes, uint32 count)
    {
        ShuffleFireRunes(runes);
        for (Creature* rune : runes)
        {
            if (_glowing.size() >= count || _glowing.size() + _smoking.size() + FIRE_IDLE_RUNES >= runes.size())
                break;

            if (_smoking.count(rune->GetGUID()))
                continue;

            rune->CastSpell(rune, SPELL_PRE_STRIKE, true);
            _glowing.insert(rune->GetGUID());
        }
    }

    // The smoke lasts 4 s by itself: kept up until the burst at which the rune gives Fire Dancing
    void Smoke(Creature* rune)
    {
        rune->CastSpell(rune, SPELL_FIZZLE, true);
        if (Aura* smoke = rune->GetAura(SPELL_FIZZLE))
        {
            smoke->SetMaxDuration(FIRE_PULSE_INTERVAL + 500);
            smoke->SetDuration(FIRE_PULSE_INTERVAL + 500);
        }

        _smoking.insert(rune->GetGUID());
    }

    void Burst()
    {
        std::vector<Creature*> runes = GetRunes();
        if (runes.size() <= FIRE_IDLE_RUNES)
            return;

        _struckLastBurst.swap(_struck);
        _struck.clear();

        // The smoking runes kept their word: Fire Dancing for the players standing on them
        for (Creature* rune : runes)
            if (_smoking.count(rune->GetGUID()))
                rune->CastSpell(rune, SPELL_FIRE_DANCING, true);

        std::vector<Creature*> glowing;
        for (Creature* rune : runes)
            if (_glowing.count(rune->GetGUID()))
                glowing.push_back(rune);

        // Glowing runes fizzle until three or four smoke in all (the bolts then end the smoke of one or two); one always strikes
        ShuffleFireRunes(glowing);
        uint32 smokeWanted = urand(3, 4);
        uint32 fizzles = _smoking.size() < smokeWanted ? smokeWanted - _smoking.size() : 0;
        if (fizzles + 1 > glowing.size())
            fizzles = glowing.empty() ? 0 : glowing.size() - 1;

        std::set<ObjectGuid> smokingBefore;
        smokingBefore.swap(_smoking);
        _glowing.clear();
        _bolts.clear();

        std::vector<Creature*> bursting;
        for (Creature* rune : glowing)
        {
            rune->RemoveAurasDueToSpell(SPELL_PRE_STRIKE);
            if (_smoking.size() < fizzles)
                Smoke(rune);
            else
            {
                rune->CastSpell(rune, SPELL_FLAME_STRIKE, true);
                bursting.push_back(rune);
            }
        }

        // The bolts. The runes stand on a 10.5 yd grid and a bolt reaches 12 yd: the runes beside this one, not the diagonal
        // ones. A rune that fizzled just now takes none; one that was smoking before does, and that ends its smoke
        std::vector<std::pair<Creature*, Creature*>> reach;
        for (Creature* rune : bursting)
            for (Creature* other : runes)
                if (other != rune && !_smoking.count(other->GetGUID()) && other->GetExactDist2d(rune) <= 12.0f)
                    reach.push_back(std::make_pair(rune, other));

        ShuffleFireRunes(reach);

        uint32 wanted = std::min<uint32>(urand(FIRE_GLOWING_MIN, FIRE_GLOWING_MAX), runes.size() - _smoking.size() - FIRE_IDLE_RUNES);

        // "A bolt of fire will travel to one or more nearby runes": one from every bursting rune, then more until enough glow
        std::set<ObjectGuid> senders;
        for (uint32 pass = 0; pass < 2; ++pass)
        {
            for (std::pair<Creature*, Creature*> const& bolt : reach)
            {
                ObjectGuid from = bolt.first->GetGUID();
                ObjectGuid to = bolt.second->GetGUID();
                if (pass == 0 ? senders.count(from) != 0 : (_glowing.size() >= wanted || _glowing.count(to) != 0))
                    continue;

                senders.insert(from);
                _glowing.insert(to);
                _bolts.insert(std::make_pair(from, to));
            }
        }

        // The struck runes begin to glow when the bolt arrives (spell_azshara_activation_trigger)
        for (Creature* rune : bursting)
            if (senders.count(rune->GetGUID()))
                rune->CastSpell(rune, SPELL_ACTIVATION_TRIGGER, true);

        // Never a round without a burst
        if (_glowing.empty())
            Glow(runes, urand(FIRE_GLOWING_MIN, FIRE_GLOWING_MAX));

        // The runes that smoked before and took no bolt go on smoking
        for (Creature* rune : runes)
            if (smokingBefore.count(rune->GetGUID()) && !_glowing.count(rune->GetGUID()))
                Smoke(rune);

        // Never a burst without a stack to be had: a quiet rune fizzles by itself
        if (_smoking.empty())
        {
            ShuffleFireRunes(runes);
            for (Creature* rune : runes)
            {
                if (_glowing.count(rune->GetGUID()))
                    continue;

                Smoke(rune);
                break;
            }
        }

        _darwinTimer = FIRE_DARWIN_DELAY;
    }

    // "She always jumps and moves to the safe spot"; "Darwin the apprentice isn't failproof"
    void MoveDarwin()
    {
        Creature* darwin = me->FindNearestCreature(NPC_DARWIN, 80.0f);
        if (!darwin)
            return;

        std::vector<Creature*> runes = GetRunes();
        if (runes.empty())
            return;

        // The nearest smoking rune; before the first burst, the nearest that does not glow
        Creature* goal = nullptr;
        if (roll_chance_i(17))
            goal = runes[urand(0, runes.size() - 1)];
        else
        {
            for (Creature* rune : runes)
            {
                bool safe = _smoking.empty() ? !_glowing.count(rune->GetGUID()) : _smoking.count(rune->GetGUID()) != 0;
                if (safe && (!goal || darwin->GetExactDist2dSq(rune) < darwin->GetExactDist2dSq(goal)))
                    goal = rune;
            }
        }

        if (!goal || darwin->GetExactDist2d(goal) < 1.5f)
            return;

        if (darwin->GetExactDist2d(goal) > 8.0f)
            darwin->GetMotionMaster()->MoveJump(goal->GetPositionX(), goal->GetPositionY(), goal->GetPositionZ(), 14.0f, 9.0f);
        else
        {
            darwin->SetWalk(false);
            darwin->GetMotionMaster()->MovePoint(1, goal->GetPositionX(), goal->GetPositionY(), goal->GetPositionZ());
        }
    }

    uint32 _checkTimer;
    uint32 _pulseTimer;
    uint32 _darwinTimer;
    bool _running;
    std::set<ObjectGuid> _instructed;
    std::set<ObjectGuid> _glowing;
    std::set<ObjectGuid> _smoking;
    std::set<ObjectGuid> _struck;
    std::set<ObjectGuid> _struckLastBurst;
    std::set<std::pair<ObjectGuid, ObjectGuid>> _bolts;
};

// 66194 - Activation Trigger
// The bolt of a bursting rune: a missile (speed 20) to every "entry" within 12 yd of it, by the conditions table every fire
// rune. Only the runes the controller picked for this rune are kept; each begins to glow (66189 Pre Strike, 4 s) when its bolt
// arrives, about half a second later: "watch these bolts of fire closely to see which runes are not hit"
class spell_azshara_activation_trigger : public SpellScript
{
    PrepareSpellScript(spell_azshara_activation_trigger);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit* caster = GetCaster();
        npc_azshara_fire_pillar_controller* controller = nullptr;
        if (Creature* creature = caster->FindNearestCreature(NPC_FIRE_PILLAR_CONTROLLER, 80.0f))
            controller = CAST_AI(npc_azshara_fire_pillar_controller, creature->AI());

        targets.remove_if([caster, controller](WorldObject* target)
        {
            return !controller || !controller->IsBoltTarget(caster->GetGUID(), target->GetGUID());
        });
    }

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        if (Creature* rune = GetHitCreature())
        {
            if (rune->GetEntry() == NPC_FIRE_PILLAR_BUNNY)
            {
                rune->RemoveAurasDueToSpell(SPELL_FIZZLE);
                rune->CastSpell(rune, SPELL_PRE_STRIKE, true);
            }
        }
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_activation_trigger::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        OnEffectHitTarget += SpellEffectFn(spell_azshara_activation_trigger::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 66222 - Fizzle
// Effect 0 is the smoke (a 4 s aura on the rune). Effect 1 triggers Fire Dancing at the rune at once: held back, the
// controller has the rune cast it when the burst it sits out comes. The effect aims at a point (the caster's), so the core
// handles it at launch; the hook on the launch at a target is there in case a core change moves it
class spell_azshara_fizzle : public SpellScript
{
    PrepareSpellScript(spell_azshara_fizzle);

    void HandleTrigger(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectLaunch += SpellEffectFn(spell_azshara_fizzle::HandleTrigger, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL);
        OnEffectLaunchTarget += SpellEffectFn(spell_azshara_fizzle::HandleTrigger, EFFECT_1, SPELL_EFFECT_TRIGGER_SPELL);
    }
};

// The living players within 5 yd of a rune, game masters left out
static void SelectFireRunePlayers(Unit* rune, std::list<WorldObject*>& targets)
{
    targets.clear();

    std::list<Player*> players;
    rune->GetPlayerListInGrid(players, 5.0f);
    for (Player* player : players)
        if (IsTrialTarget(player))
            targets.push_back(player);
}

// 66212 - Fire Dancing (effect 0, the counter), 71233 - Flame Strike (effect 0, the flames' 3 s mark; triggered by 66190)
// Both take every unit within 5 yd of the rune (an area of "entries", which looks at no faction): Darwin, the controller and
// pets too. The living players in reach are taken by hand
class spell_azshara_fire_rune_players : public SpellScript
{
    PrepareSpellScript(spell_azshara_fire_rune_players);

    void SelectPlayers(std::list<WorldObject*>& targets)
    {
        SelectFireRunePlayers(GetCaster(), targets);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_fire_rune_players::SelectPlayers, EFFECT_0, TARGET_UNIT_DEST_AREA_ENTRY);
    }
};

// 66190 - Flame Strike
// The burst of a rune: 87 to 102 fire damage (effect 0) and a 3 s mark (effect 1) for whoever is within 5 yd, both areas of
// "entries" like the above. Achievement 5448 starts over on a hit of this spell (the core does that for every spell hit); the
// controller is told who was burned, and takes Fire Dancing from a player burned at two bursts running
class spell_azshara_flame_strike : public SpellScript
{
    PrepareSpellScript(spell_azshara_flame_strike);

    void HandleDamage(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetHitPlayer();
        if (!player)
            return;

        if (Creature* creature = GetCaster()->FindNearestCreature(NPC_FIRE_PILLAR_CONTROLLER, 80.0f))
            if (npc_azshara_fire_pillar_controller* controller = CAST_AI(npc_azshara_fire_pillar_controller, creature->AI()))
                controller->PlayerStruck(player);
    }

    void SelectPlayers(std::list<WorldObject*>& targets)
    {
        SelectFireRunePlayers(GetCaster(), targets);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_flame_strike::SelectPlayers, EFFECT_0, TARGET_UNIT_DEST_AREA_ENTRY);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_flame_strike::SelectPlayers, EFFECT_1, TARGET_UNIT_DEST_AREA_ENTRY);
        OnEffectHitTarget += SpellEffectFn(spell_azshara_flame_strike::HandleDamage, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
    }
};

// 66212 - Fire Dancing, 68189 - Essence of Ice, 69862 - Shadow Bait
// The three trials' counters. Each carries its trial's credit spell as the value of its dummy aura (68648, 68649, 68651): the
// stack that fills the aura makes its owner cast it, once
class spell_azshara_trial_stack_credit : public SpellScript
{
    PrepareSpellScript(spell_azshara_trial_stack_credit);

    uint32 StacksOf(Unit* target)
    {
        return target ? target->GetAuraCount(GetSpellInfo()->Id) : 0;
    }

    void HandleBeforeHit()
    {
        _stacksBefore[GetHitUnit() ? GetHitUnit()->GetGUID() : ObjectGuid::Empty] = StacksOf(GetHitUnit());
    }

    void HandleAfterHit()
    {
        Unit* target = GetHitUnit();
        uint32 needed = GetSpellInfo()->StackAmount;
        if (!target || !needed || StacksOf(target) < needed || _stacksBefore[target->GetGUID()] >= needed)
            return;

        target->CastSpell(target, uint32(GetSpellInfo()->Effects[EFFECT_0].CalcValue()), true);
    }

    void Register() override
    {
        BeforeHit += SpellHitFn(spell_azshara_trial_stack_credit::HandleBeforeHit);
        AfterHit += SpellHitFn(spell_azshara_trial_stack_credit::HandleAfterHit);
    }

    std::map<ObjectGuid, uint32> _stacksBefore;
};

// 24478 The Trial of Frost

// 68653 - See Quest Invis 1
// Given by spell_area on the frost and the shadow platform, where it shows the Image, the Eyes of Frost and the shadow portals.
// It lands when a player arrives, so it also starts the Image's instruction lines (broadcast texts 50222-50226 on the frost
// platform, 50209 "touch the altar" on the shadow platform); each series is only said in its own area, and once a visit (ours):
// not again after a relog or a step out of the area's edge and back, but again when he comes back from elsewhere

// The series of lines each player has been given on this visit. Map 1 is one map: its objects are updated by one thread
static std::set<std::pair<ObjectGuid, uint32>>& TrialInstructionsTold()
{
    static std::set<std::pair<ObjectGuid, uint32>> told;
    return told;
}

static bool IsFirstTrialInstruction(Player const* player, uint32 series)
{
    return TrialInstructionsTold().insert(std::make_pair(player->GetGUID(), series)).second;
}

// He has left the platform: on his next visit the lines are said again
static void ForgetTrialInstructions(Player const* player)
{
    std::set<std::pair<ObjectGuid, uint32>>& told = TrialInstructionsTold();
    told.erase(told.lower_bound(std::make_pair(player->GetGUID(), uint32(0))), told.upper_bound(std::make_pair(player->GetGUID(), std::numeric_limits<uint32>::max())));
}

class spell_azshara_trial_arrival : public AuraScript
{
    PrepareAuraScript(spell_azshara_trial_arrival);

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;

        uint32 areaId = player->GetAreaId();
        if (areaId == AREA_TRIAL_OF_FROST && IsFirstTrialInstruction(player, NPC_IMAGE_OF_XYLEM_FROST))
            WhisperTrialInstructions(player, NPC_IMAGE_OF_XYLEM_FROST, 0, 5, AREA_TRIAL_OF_FROST);
        else if (areaId == AREA_TRIAL_OF_SHADOW && IsFirstTrialInstruction(player, NPC_IMAGE_OF_XYLEM_SHADOW))
            WhisperTrialInstructions(player, NPC_IMAGE_OF_XYLEM_SHADOW, 0, 1, AREA_TRIAL_OF_SHADOW);
    }

    // The aura goes when he leaves the area (it is limited to it). A logout is not a departure
    void HandleRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (player && player->IsInWorld() && !player->GetSession()->PlayerLogout())
            ForgetTrialInstructions(player);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_azshara_trial_arrival::HandleApply, EFFECT_0, SPELL_AURA_MOD_INVISIBILITY_DETECT, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_trial_arrival::HandleRemove, EFFECT_0, SPELL_AURA_MOD_INVISIBILITY_DETECT, AURA_EFFECT_HANDLE_REAL);
    }
};

struct EyeOfFrostBeam
{
    uint32 eyeSpawnId;
    uint32 beamSpawnId;
};

// Which Beam Bunny circles which Eye of Frost (spawn ids)
static EyeOfFrostBeam const eyeOfFrostBeams[] =
{
    { 311489, 245234  },
    { 311496, 245235  },
    { 311497, 4101950 }
};

// Beam Aura 01 / 02 / 03 and the Beam Dummy each one triggers
static uint32 const beamAuras[3][2] =
{
    { 69032, 66764 },
    { 69033, 69025 },
    { 69036, 69026 }
};

// 35064 - Eye of Frost
// Three spheres. Each keeps Chilled Ground (66757, 120 s) under itself and, through its aura 66730, breathes Frostburn (66731: a
// cone of 8 degrees, 18 yd) every half second. Frostburn's own visual, drawn along the Eye's facing, is the stream of frost:
// nothing else in the id block shows anything (66730, the Beam Auras and the Beam Dummies have no visual). The Eye's Beam Bunny
// 35065 runs a circle round it, one turn in 9.5 s ("they turn slightly faster than you can run around them"); the Eye turns
// to it, a little ahead of it ("it hits a little ahead of its graphic"), and each turn is sent to the clients as a facing
// move, so that the stream is seen to sweep.
// Sourced: the spells, the bunnies' sniffed circles. Ours: that the cone follows the bunny, and the lead of 7 degrees
struct npc_azshara_eye_of_frost : public ScriptedAI
{
    npc_azshara_eye_of_frost(Creature* creature) : ScriptedAI(creature), _chillTimer(0), _turnTimer(0), _lastAngle(0.0f), _lead(0.0f), _tickFacing(0.0f), _hasTick(false), _pairingReported(false) { }

    // How far the Eye has turned since its last Frostburn (radians, counter-clockwise positive); 0 before the first one
    float TurnedSinceLastFrostburn() const
    {
        if (!_hasTick)
            return 0.0f;

        float turned = Position::NormalizeOrientation(me->GetOrientation() - _tickFacing);
        return turned > float(M_PI) ? turned - 2.0f * float(M_PI) : turned;
    }

    void FrostburnCast()
    {
        _tickFacing = me->GetOrientation();
        _hasTick = true;
    }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
        _chillTimer = 0;
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        if (_chillTimer <= diff)
        {
            _chillTimer = CHILLED_GROUND_INTERVAL;
            me->CastSpell(me, SPELL_CHILLED_GROUND, true);
        }
        else
            _chillTimer -= diff;

        if (_turnTimer > diff)
        {
            _turnTimer -= diff;
            return;
        }

        _turnTimer = 250;

        // Frostburn puts the Eye in combat with whom it burns. It never fights: dropped at once, so that players can mount
        if (me->IsInCombat())
            me->CombatStop();

        Creature* beam = ObjectAccessor::GetCreature(*me, _beamGUID);
        if (!beam || !beam->IsAlive())
        {
            // The bunny whose circle is round this Eye, by spawn: another Eye's bunny can pass nearer than its own
            uint32 beamSpawnId = 0;
            for (EyeOfFrostBeam const& pair : eyeOfFrostBeams)
                if (pair.eyeSpawnId == me->GetSpawnId())
                    beamSpawnId = pair.beamSpawnId;

            beam = nullptr;
            std::list<Creature*> beams;
            me->GetCreatureListWithEntryInGrid(beams, NPC_EYE_OF_FROST_BEAM_BUNNY, 40.0f);
            for (Creature* candidate : beams)
                if (candidate->IsAlive() && candidate->GetSpawnId() == beamSpawnId)
                    beam = candidate;

            if (!beam)
            {
                // Spawn ids changed: say so once and take the nearest bunny
                if (!_pairingReported)
                {
                    _pairingReported = true;
                    TC_LOG_ERROR("scripts", "npc_azshara_eye_of_frost: Eye of Frost (spawn %u) has no Beam Bunny of spawn %u, using the nearest", uint32(me->GetSpawnId()), beamSpawnId);
                }

                beam = me->FindNearestCreature(NPC_EYE_OF_FROST_BEAM_BUNNY, 20.0f);
            }

            _beamGUID = beam ? beam->GetGUID() : ObjectGuid::Empty;
            if (!beam)
                return;

            // The beam itself is the bunny's aura, which ticks every two minutes and not as it lands: draw it now
            for (uint32 const* aura : { beamAuras[0], beamAuras[1], beamAuras[2] })
                if (beam->HasAura(aura[0]))
                    beam->CastSpell(beam, aura[1], true);

            _lastAngle = me->GetAngle(beam);
        }

        float angle = me->GetAngle(beam);
        float turned = Position::NormalizeOrientation(angle - _lastAngle);
        if (turned > float(M_PI))
            turned -= 2.0f * float(M_PI);

        if (turned > 0.005f)
            _lead = 0.12f;
        else if (turned < -0.005f)
            _lead = -0.12f;

        _lastAngle = angle;
        me->SetFacingTo(Position::NormalizeOrientation(angle + _lead));
    }

private:
    uint32 _chillTimer;
    uint32 _turnTimer;
    float _lastAngle;
    float _lead;
    float _tickFacing;
    bool _hasTick;
    bool _pairingReported;
    ObjectGuid _beamGUID;
};

// 66764, 69025, 69026 - Eye of Frost Beam Dummy 01, 02, 03
// The beam a Beam Bunny draws to "a nearby" Eye of Frost: the nearest one, which on part of a circle is another bunny's Eye. The
// bunny's own Eye is given
class spell_azshara_eye_of_frost_beam : public SpellScript
{
    PrepareSpellScript(spell_azshara_eye_of_frost_beam);

    void SelectOwnEye(WorldObject*& target)
    {
        Creature* caster = GetCaster()->ToCreature();
        if (!caster)
            return;

        uint32 eyeSpawnId = 0;
        for (EyeOfFrostBeam const& pair : eyeOfFrostBeams)
            if (pair.beamSpawnId == caster->GetSpawnId())
                eyeSpawnId = pair.eyeSpawnId;

        std::list<Creature*> eyes;
        caster->GetCreatureListWithEntryInGrid(eyes, NPC_EYE_OF_FROST, 40.0f);
        for (Creature* eye : eyes)
            if (eye->IsAlive() && eye->GetSpawnId() == eyeSpawnId)
                target = eye;
    }

    void Register() override
    {
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_azshara_eye_of_frost_beam::SelectOwnEye, EFFECT_0, TARGET_UNIT_NEARBY_ENTRY);
    }
};

// 66731 - Frostburn
// The stream of an Eye of Frost: 20 damage (effect 0) and the loss of a stack (effect 1, a forced cast of 69888), both for the
// "enemies" in a cone of 8 degrees and 18 yd, twice a second. The Eye turns 19 degrees between two casts, so the cone as it
// stands at each cast would burn a standing player on every pass or on none, by where he stands. Everything the stream has
// passed over since the last cast is taken instead: the arc from the cone's leading edge then to its leading edge now, so that
// each pass burns once. Players only: their pets were burned too. The stream runs along the ground, and a player in the air
// is over it: "you can use the rune traps to jump over them as they rotate by". The arc and the 4 yd are ours
class spell_azshara_frostburn : public SpellScript
{
    PrepareSpellScript(spell_azshara_frostburn);

    void SelectSwept(std::list<WorldObject*>& targets)
    {
        targets.clear();

        Creature* eye = GetCaster()->ToCreature();
        npc_azshara_eye_of_frost* eyeAI = eye ? dynamic_cast<npc_azshara_eye_of_frost*>(eye->AI()) : nullptr;
        if (!eyeAI)
            return;

        float const half = 4.0f * float(M_PI) / 180.0f;
        float turned = eyeAI->TurnedSinceLastFrostburn();

        // Standing still, the first cast or a jump of the facing: the cone itself
        float from = -half;
        float to = half;
        if (turned > 0.01f && turned < 1.2f)
        {
            from = half - turned;
            to = half;
        }
        else if (turned < -0.01f && turned > -1.2f)
        {
            from = -half;
            to = -half - turned;
        }

        std::list<Player*> players;
        eye->GetPlayerListInGrid(players, 18.0f);
        for (Player* player : players)
        {
            if (!IsTrialTarget(player) || !player->IsWithinDist3d(eye, 18.0f))
                continue;

            float ground = player->GetMap()->GetHeight(player->GetPhaseMask(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ());
            if (ground > INVALID_HEIGHT && player->GetPositionZ() - ground > float(FROSTBURN_REACH_HEIGHT))
                continue;

            // The player's bearing from the Eye's facing now, counter-clockwise positive
            float bearing = Position::NormalizeOrientation(eye->GetAngle(player) - eye->GetOrientation());
            if (bearing > float(M_PI))
                bearing -= 2.0f * float(M_PI);

            if (bearing >= from && bearing <= to)
                targets.push_back(player);
        }
    }

    void HandleAfterCast()
    {
        if (Creature* eye = GetCaster()->ToCreature())
            if (npc_azshara_eye_of_frost* eyeAI = dynamic_cast<npc_azshara_eye_of_frost*>(eye->AI()))
                eyeAI->FrostburnCast();
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_frostburn::SelectSwept, EFFECT_0, TARGET_UNIT_CONE_ENEMY_24);
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_frostburn::SelectSwept, EFFECT_1, TARGET_UNIT_CONE_ENEMY_24);
        AfterCast += SpellCastFn(spell_azshara_frostburn::HandleAfterCast);
    }
};

// 68189 - Essence of Ice
// Cast for an orb, by a trigger standing on it, at the player who came within 3 yd. Its aura takes every player within 5 yd
// of the orb; the orbs are shared and players compete for them (Wowhead 24478 2010-11-26), so an orb is one player's: the
// nearest, who is the one the orb picked
class spell_azshara_essence_of_ice : public SpellScript
{
    PrepareSpellScript(spell_azshara_essence_of_ice);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        if (targets.size() <= 1)
            return;

        Unit* orb = GetCaster();
        WorldObject* taker = targets.front();
        for (WorldObject* target : targets)
            if (orb->GetExactDistSq(target) < orb->GetExactDistSq(taker))
                taker = target;

        targets.clear();
        targets.push_back(taker);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_essence_of_ice::FilterTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENTRY);
    }
};

// 69888 - Cancel Frost Credit Application
// Cast by a player Frostburn hit: one stack of Essence of Ice is lost
class spell_azshara_cancel_frost_credit : public SpellScript
{
    PrepareSpellScript(spell_azshara_cancel_frost_credit);

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        if (Unit* target = GetHitUnit())
            target->RemoveAuraFromStack(SPELL_ESSENCE_OF_ICE);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_azshara_cancel_frost_credit::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 35076 - Frost Burst Bunny
// Summoned for 4 s by a Frost Rune a player stepped on (66746): it bursts at once (66743) and flings whoever is within 4 yd into
// the air. The rune's spell is cast for it with the player as the original caster and summon properties 61 make a guardian, so the
// bunny is that player's guardian for its 4 s: it is rooted so that it does not follow him, and bursts as it appears
struct npc_azshara_frost_burst_bunny : public ScriptedAI
{
    npc_azshara_frost_burst_bunny(Creature* creature) : ScriptedAI(creature), _burstTimer(250), _burst(false) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetControlled(true, UNIT_STATE_ROOT);
        _burst = true;
        me->CastSpell(me, SPELL_FROST_BURST, true);
    }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        if (_burst)
            return;

        if (_burstTimer > diff)
        {
            _burstTimer -= diff;
            return;
        }

        _burst = true;
        me->CastSpell(me, SPELL_FROST_BURST, true);
    }

private:
    uint32 _burstTimer;
    bool _burst;
};

// 24479 The Trial of Shadow

static uint32 CountWeepingSoulsOf(Unit* summoner)
{
    std::list<Creature*> souls;
    summoner->GetCreatureListWithEntryInGrid(souls, NPC_WEEPING_SOUL, 120.0f);

    uint32 count = 0;
    for (Creature* soul : souls)
        if (soul->IsAlive())
            if (TempSummon* summon = soul->ToTempSummon())
                if (summon->GetSummonerGUID() == summoner->GetGUID())
                    ++count;

    return count;
}

// The shadows of each player that are on their way to a portal (the time each left). A shadow flies for up to 4 s and counts
// toward the cap of souls from the moment it leaves. Map 1 is one map: its objects are updated by one thread
static std::vector<uint32>& ShadowsInFlight(ObjectGuid playerGUID)
{
    static std::map<ObjectGuid, std::vector<uint32>> shadows;

    std::vector<uint32>& flights = shadows[playerGUID];
    uint32 now = getMSTime();
    flights.erase(std::remove_if(flights.begin(), flights.end(), [now](uint32 left) { return getMSTimeDiff(left, now) > 6000; }), flights.end());
    return flights;
}

// 69863 - Under the Looming Shadow
// The trial's own aura, from the altar "Touch to Begin": every 4 s a shadow leaves the player (69881). When it lands the Image
// explains the trial (broadcast texts 50210-50214), once to each player.
// "Two or three souls up at first", "before they start spawning faster", 14 to 20 gathered at once by a mounted level 85: the
// first five shadows leave one every 4 s, as the aura ticks; after that a second one leaves between two ticks, one every 2 s.
// The numbers are ours (five slow ones, then double, twelve souls at most): twelve level 18 souls are what a player of the
// quest's level can still run from, at 7 yd a second against their 5.5, and enough for the twenty stacks in under a minute.
// The tick's shadow is cast from here, not by the aura: the core ends a periodic aura whose own triggered spell is refused
// (Spell::prepare), so the first tick that met the twelve souls, a channel or a dead moment took the trial away for good and
// the altar had to be touched again. A refused shadow now only waits for the next tick: the trial runs until the credit
// (68651) or until the player has left the platform (ours: the area), has died or has logged out
class spell_azshara_under_the_looming_shadow : public AuraScript
{
    PrepareAuraScript(spell_azshara_under_the_looming_shadow);

    void HandleApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
            if (IsFirstTrialInstruction(player, SPELL_UNDER_THE_LOOMING_SHADOW))
                WhisperTrialInstructions(player, NPC_IMAGE_OF_XYLEM_SHADOW, 1, 5, AREA_TRIAL_OF_SHADOW);
    }

    void HandlePeriodic(AuraEffect const* aurEff)
    {
        PreventDefaultAction();

        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;

        if (player->GetAreaId() != AREA_TRIAL_OF_SHADOW)
        {
            Remove();
            return;
        }

        player->CastSpell(player, SPELL_SUMMON_WEEPING_SOUL_MISSILE, true);

        if (aurEff->GetTickNumber() <= WEEPING_SOUL_SLOW_TICKS)
            return;

        player->m_Events.AddLambdaEventAtOffset([player]()
        {
            if (player->IsInWorld() && player->IsAlive() && player->HasAura(SPELL_UNDER_THE_LOOMING_SHADOW))
                player->CastSpell(player, SPELL_SUMMON_WEEPING_SOUL_MISSILE, true);
        }, aurEff->GetAmplitude() / 2);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_azshara_under_the_looming_shadow::HandleApply, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL, AURA_EFFECT_HANDLE_REAL);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_azshara_under_the_looming_shadow::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

// 69881 - Summon Weeping Soul Missile
// "Shadows from under you will periodically break free, traveling to a nearby portal": a missile (speed 20) whose arrival
// summons a Weeping Soul (68233, 60 s) with the player as its summoner. Its destination is "the caster of the channel" and
// there is no channel, so it went nowhere: a random Shadow Portal Bunny within 80 yd is given instead. Ours: no more than
// twelve souls of one player at a time
class spell_azshara_summon_weeping_soul_missile : public SpellScript
{
    PrepareSpellScript(spell_azshara_summon_weeping_soul_missile);

    Creature* SelectPortal()
    {
        std::list<Creature*> found;
        GetCaster()->GetCreatureListWithEntryInGrid(found, NPC_SHADOW_PORTAL_BUNNY, 80.0f);

        std::vector<Creature*> portals;
        for (Creature* portal : found)
            if (portal->IsAlive())
                portals.push_back(portal);

        return portals.empty() ? nullptr : portals[urand(0, portals.size() - 1)];
    }

    SpellCastResult CheckCast()
    {
        Unit* caster = GetCaster();
        if (!caster->IsAlive() || caster->HasAura(SPELL_SHADOW_PUZZLE_CREDIT))
            return SPELL_FAILED_DONT_REPORT;

        // A channelling player would have the destination replaced by himself: that shadow waits for the next tick
        if (caster->GetCurrentSpell(CURRENT_CHANNELED_SPELL))
            return SPELL_FAILED_DONT_REPORT;

        if (CountWeepingSoulsOf(caster) + ShadowsInFlight(caster->GetGUID()).size() >= MAX_WEEPING_SOULS_PER_PLAYER)
            return SPELL_FAILED_DONT_REPORT;

        std::list<Creature*> portals;
        caster->GetCreatureListWithEntryInGrid(portals, NPC_SHADOW_PORTAL_BUNNY, 80.0f);
        return portals.empty() ? SPELL_FAILED_DONT_REPORT : SPELL_CAST_OK;
    }

    void HandleBeforeCast()
    {
        if (Creature* portal = SelectPortal())
        {
            WorldLocation dest(portal->GetMapId(), portal->GetPositionX(), portal->GetPositionY(), portal->GetPositionZ(), portal->GetOrientation());
            SetExplTargetDest(dest);
        }

        ShadowsInFlight(GetCaster()->GetGUID()).push_back(getMSTime());
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_azshara_summon_weeping_soul_missile::CheckCast);
        BeforeCast += SpellCastFn(spell_azshara_summon_weeping_soul_missile::HandleBeforeCast);
    }
};

// 35913 - Weeping Soul
// Appears at a shadow portal and goes straight for the player whose shadow it was, and for nobody else. On a Shadow Rune that is
// up it sets the rune off (68242): the rune consumes it, its player gains a stack of Shadow Bait, and the rune is gone for a few
// seconds. It leaves when its player is dead, gone from the platform or done (68651).
// Sourced: "lure them into the rune traps", a stack per trapped soul, runes that take a few seconds to return, killing a soul
// by hand gives nothing (broadcast texts 50210-50214, Wowhead 24479 2010-07-08, 2010-11-27). Ours: the 2 yd, and a soul that
// lost its player by more than 100 yd goes.
// "Take off and they break off combat and return to their entrance; land and they go on" (Wowhead 24479 2011-01-05,
// 2012-09-15): while its player flies the soul lets go of him and walks back to the portal it came from
struct npc_azshara_weeping_soul : public ScriptedAI
{
    npc_azshara_weeping_soul(Creature* creature) : ScriptedAI(creature), _checkTimer(250), _brokenOff(false) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _summonerGUID = summoner->GetGUID();

        // Its shadow has arrived
        std::vector<uint32>& flights = ShadowsInFlight(_summonerGUID);
        if (!flights.empty())
            flights.erase(flights.begin());

        me->SetReactState(REACT_AGGRESSIVE);
        ScriptedAI::AttackStart(summoner);
    }

    void AttackStart(Unit* who) override
    {
        if (!_brokenOff && who && who->GetGUID() == _summonerGUID)
            ScriptedAI::AttackStart(who);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void JustDied(Unit* /*killer*/) override
    {
        me->DespawnOrUnsummon(3 * IN_MILLISECONDS);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!me->IsAlive())
            return;

        if (_checkTimer <= diff)
        {
            _checkTimer = 250;

            Player* summoner = ObjectAccessor::GetPlayer(*me, _summonerGUID);
            if (!summoner || !summoner->IsAlive() || summoner->GetAreaId() != AREA_TRIAL_OF_SHADOW
                || summoner->HasAura(SPELL_SHADOW_PUZZLE_CREDIT) || !me->IsWithinDistInMap(summoner, 100.0f))
            {
                me->DespawnOrUnsummon();
                return;
            }

            if (summoner->IsFlying())
            {
                if (!_brokenOff)
                {
                    _brokenOff = true;
                    me->AttackStop();
                    me->CombatStop(true);
                    me->GetMotionMaster()->MovePoint(POINT_WEEPING_SOUL_PORTAL, me->GetHomePosition());
                }

                return;
            }

            _brokenOff = false;

            if (GameObject* rune = me->FindNearestGameObject(GO_SHADOW_RUNE, 2.0f))
            {
                if (rune->isSpawned() && rune->getLootState() == GO_READY)
                {
                    // Consumes every soul on the rune, this one included (spell_azshara_soul_consumption)
                    rune->CastSpell(nullptr, SPELL_SOUL_CONSUMPTION);
                    rune->SetLootState(GO_JUST_DEACTIVATED);
                    return;
                }
            }

            if (me->GetVictim() != summoner)
                ScriptedAI::AttackStart(summoner);
        }
        else
            _checkTimer -= diff;

        if (me->GetVictim())
            DoMeleeAttackIfReady();
    }

private:
    uint32 _checkTimer;
    bool _brokenOff;
    ObjectGuid _summonerGUID;
};

// 68242 - Soul Consumption
// A Shadow Rune's instant kill of every unit within 2 yd (an area of "entries" with no condition), which for a trap that only
// players can spring was the player: stepping on a rune killed him. It takes the Weeping Souls on the rune and nothing else, and each soul gives its
// own player a stack of Shadow Bait (69862, aimed at the summoner) as it goes
class spell_azshara_soul_consumption : public SpellScript
{
    PrepareSpellScript(spell_azshara_soul_consumption);

    void SelectSouls(std::list<WorldObject*>& targets)
    {
        targets.clear();

        std::list<Creature*> souls;
        GetCaster()->GetCreatureListWithEntryInGrid(souls, NPC_WEEPING_SOUL, 3.0f);
        for (Creature* soul : souls)
            if (soul->IsAlive())
                targets.push_back(soul);
    }

    void HandleKill(SpellEffIndex /*effIndex*/)
    {
        Creature* soul = GetHitCreature();
        if (!soul || soul->GetEntry() != NPC_WEEPING_SOUL)
            return;

        if (TempSummon* summon = soul->ToTempSummon())
            if (Unit* summoner = summon->GetSummoner())
                soul->CastSpell(summoner, SPELL_SHADOW_BAIT, true);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_soul_consumption::SelectSouls, EFFECT_0, TARGET_UNIT_DEST_AREA_ENTRY);
        OnEffectHitTarget += SpellEffectFn(spell_azshara_soul_consumption::HandleKill, EFFECT_0, SPELL_EFFECT_INSTAKILL);
    }
};

// 69883 - Consume Shadow
// From a Weeping Soul's melee hit (its aura 69884): "each time a Weeping Soul strikes you, you will lose a stack of Shadow Bait".
// The core casts a proc's spell on the proc's owner when the spell counts as positive, as this one did (a script effect on any
// unit target): the soul cast it on itself and no stack was lost. spell_custom_attribute marks it as having a negative effect,
// so it is cast on the soul's victim
class spell_azshara_consume_shadow : public SpellScript
{
    PrepareSpellScript(spell_azshara_consume_shadow);

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        if (Unit* target = GetHitUnit())
            target->RemoveAuraFromStack(SPELL_SHADOW_BAIT);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_azshara_consume_shadow::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 68651 - Shadow Puzzle Credit
// Cast by the player on the twentieth stack of Shadow Bait: the credit, and the end of the shadows (effect 1 names 69863). His
// souls see the 20 s aura and leave
class spell_azshara_shadow_puzzle_credit : public SpellScript
{
    PrepareSpellScript(spell_azshara_shadow_puzzle_credit);

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        GetCaster()->RemoveAurasDueToSpell(SPELL_UNDER_THE_LOOMING_SHADOW);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_azshara_shadow_puzzle_credit::HandleScript, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

void AddSC_azshara_b2()
{
    new spell_script<spell_azshara_see_trial_portal>("spell_azshara_see_trial_portal");
    new spell_script<spell_azshara_energy_jump>("spell_azshara_energy_jump");
    new spell_script<spell_azshara_arcane_detonation_targetting>("spell_azshara_arcane_detonation_targetting");
    new creature_script<npc_azshara_arcane_detonation>("npc_azshara_arcane_detonation");
    new spell_script<spell_azshara_arcane_detection_pulse>("spell_azshara_arcane_detection_pulse");
    new spell_script<spell_azshara_arcane_detonation>("spell_azshara_arcane_detonation");
    new creature_script<npc_azshara_arcane_credit_bunny>("npc_azshara_arcane_credit_bunny");
    new spell_script<spell_azshara_arcane_puzzle_credit_forcecast>("spell_azshara_arcane_puzzle_credit_forcecast");
    new quest_azshara_watch_your_step();
    new creature_script<npc_azshara_fire_pillar_controller>("npc_azshara_fire_pillar_controller");
    new spell_script<spell_azshara_activation_trigger>("spell_azshara_activation_trigger");
    new spell_script<spell_azshara_fizzle>("spell_azshara_fizzle");
    new spell_script<spell_azshara_fire_rune_players>("spell_azshara_fire_rune_players");
    new spell_script<spell_azshara_flame_strike>("spell_azshara_flame_strike");
    new spell_script<spell_azshara_trial_stack_credit>("spell_azshara_trial_stack_credit");
    new aura_script<spell_azshara_trial_arrival>("spell_azshara_trial_arrival");
    new creature_script<npc_azshara_eye_of_frost>("npc_azshara_eye_of_frost");
    new spell_script<spell_azshara_eye_of_frost_beam>("spell_azshara_eye_of_frost_beam");
    new spell_script<spell_azshara_frostburn>("spell_azshara_frostburn");
    new spell_script<spell_azshara_essence_of_ice>("spell_azshara_essence_of_ice");
    new spell_script<spell_azshara_cancel_frost_credit>("spell_azshara_cancel_frost_credit");
    new creature_script<npc_azshara_frost_burst_bunny>("npc_azshara_frost_burst_bunny");
    new aura_script<spell_azshara_under_the_looming_shadow>("spell_azshara_under_the_looming_shadow");
    new spell_script<spell_azshara_summon_weeping_soul_missile>("spell_azshara_summon_weeping_soul_missile");
    new creature_script<npc_azshara_weeping_soul>("npc_azshara_weeping_soul");
    new spell_script<spell_azshara_soul_consumption>("spell_azshara_soul_consumption");
    new spell_script<spell_azshara_consume_shadow>("spell_azshara_consume_shadow");
    new spell_script<spell_azshara_shadow_puzzle_credit>("spell_azshara_shadow_puzzle_credit");
}

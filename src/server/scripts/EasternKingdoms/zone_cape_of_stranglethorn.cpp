/*
 * Cape of Stranglethorn: the Bloodsail ship events of the Bloodsail arc (Swabbing Duty 26633, Our Mortal Enemies 26648,
 * Drive-By Piracy 26649).
 *
 * Research: internal notes F1.md (event briefs E1, E2, E3 with their [pass 2] changes) and plan.md
 * section S7. No TDB, TCPP or Legion tree has a script for any of the three; the DBC spell blocks and the broadcast texts are
 * the skeleton, the comments on Wowhead tell how they played. What is sourced and what is ours is said at each script.
 */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "GameObjectAI.h"
#include "CombatAI.h"
#include "SpellScript.h"
#include "SpellAuras.h"
#include "SpellMgr.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "MotionMaster.h"
#include "Map.h"
#include "DBCStores.h"
#include "WorldSession.h"
#include "PetDefines.h"
#include <iterator>

// ---------------------------------------------------------------------------------------------------------------------------
// Swabbing Duty (26633) - brief E1
// ---------------------------------------------------------------------------------------------------------------------------

enum SwabbingDuty
{
    QUEST_SWABBING_DUTY             = 26633,

    NPC_DECK_STAIN                  = 43511,   // personal (SummonProperties 492), Swabbing Duty: Summon Stain 81346
    NPC_SWABBING_DUTY_CONTROLLER    = 43512,   // personal, Swabbing Duty: Summon Controller 81347
    NPC_PRETTY_BOY_DUNCAN           = 2545,

    SPELL_SWABBIES_MOP              = 81358,   // server-side SCRIPT_EFFECT of the Swabbie's Mop (GO 204422, type 22)
    SPELL_SUMMON_SWAB_CONTROLLER    = 81347,   // summons 43512 at the caster, triggers 81349
    SPELL_SWABBING_THE_DECKS        = 81349,   // dummy aura, 120 s: the round's clock on the buff bar
    SPELL_MOP_STAIN                 = 81353,   // dummy, unit target, 10 yd: the stain's spellclick
    SPELL_STAIN_ARROW               = 81355,   // Hunter's Mark Aura: the red arrow over an old stain (id block + visual 3239, [i])
    SPELL_SWABBING_CREDIT           = 81357,   // KILL_CREDIT 43511 on the summoner

    DISPLAY_INVISIBLE_STALKER       = 11686,

    // creature_text 43512 (boss whispers to the swabber; broadcast texts 43603-43610)
    TEXT_SWAB_START                 = 0,       // 43610 You have your mop, now look for stains to swab!
    TEXT_SWAB_FIRST_STAIN           = 1,       // 43605 You spot a stain on the deck!
    TEXT_SWAB_TWO_MORE              = 2,       // 43606 Two more stains appear!  Keep cleaning!
    TEXT_SWAB_FASTER                = 3,       // 43607 The stains are appearing more quickly now!
    TEXT_SWAB_DONT_LET_SIT          = 4,       // 43603 Don't let stains sit for too long!
    TEXT_SWAB_ABOUT_TO_RUIN         = 5,       // 43604 A stain is about to ruin the deck!
    TEXT_SWAB_RUINED                = 6,       // 43608 The deck is ruined.  Pick up another mop and try again.
    // creature_text 2545
    TEXT_DUNCAN_NEED_HELP           = 5,       // 50832 Having some trouble there, sailor?  Need some help?

    // stain -> controller (SetGUID ids)
    STAIN_EVENT_ARROW               = 1,
    STAIN_EVENT_WARN                = 2,
    STAIN_EVENT_RUINED              = 3,
    STAIN_EVENT_CLEANED             = 4,

    ACTION_STAIN_MOPPED             = 1,
};

// The round (ours, the gentler mid-2011 pace of plan question Q8; the sources give the shape, not the numbers):
// one stain at 3 s, then one every 8 s to 30 s; two at a time every 10 s from 30 s to 75 s; one every 5 s after that; never more
// than six uncleaned at once. A stain gets the red arrow at 10 s, the warning at 20 s and ruins the deck at 25 s; it grows from
// scale 1 to about 2 over those 25 s. The deck is clean when the 120 s of Swabbing the Decks run out.
uint32 constexpr SWAB_ROUND_LENGTH      = 120 * IN_MILLISECONDS;
uint32 constexpr SWAB_FIRST_STAIN       = 3 * IN_MILLISECONDS;
uint32 constexpr SWAB_PHASE_B           = 30 * IN_MILLISECONDS;
uint32 constexpr SWAB_PHASE_C           = 75 * IN_MILLISECONDS;
uint32 constexpr SWAB_LAST_SPAWN        = 115 * IN_MILLISECONDS;
uint32 constexpr SWAB_MAX_STAINS        = 6;
uint32 constexpr STAIN_ARROW_AGE        = 10 * IN_MILLISECONDS;
uint32 constexpr STAIN_WARN_AGE         = 20 * IN_MILLISECONDS;
uint32 constexpr STAIN_RUIN_AGE         = 25 * IN_MILLISECONDS;
uint32 constexpr STAIN_FADE_TIME        = 4 * IN_MILLISECONDS;   // 'it vanishes a few seconds later' (2010-12-03, 2014-01-04)
float constexpr  STAIN_SCALE_START      = 1.0f;
float constexpr  STAIN_SCALE_END        = 2.0f;

// Stain spots on the Riptide's main deck (ours: read from the vmaps, every spot open deck at z 12.7-13.2 with nothing within
// 5 yd overhead, at least 3 yd from the mops and 4.8 yd from Duncan; internal notes deckpts2.py).
static Position const SwabStainSpots[] =
{
    { -14953.0f, 356.5f, 12.75f }, { -14952.5f, 345.0f, 12.81f }, { -14955.0f, 355.0f, 12.75f }, { -14955.5f, 342.5f, 12.79f },
    { -14957.5f, 346.0f, 12.93f }, { -14959.0f, 340.0f, 12.78f }, { -14962.5f, 350.0f, 12.92f }, { -14962.5f, 340.5f, 12.87f },
    { -14965.0f, 354.0f, 12.81f }, { -14965.5f, 345.0f, 13.02f }, { -14968.0f, 352.0f, 12.89f }, { -14968.0f, 339.5f, 12.97f },
    { -14971.0f, 347.0f, 13.06f }, { -14972.5f, 352.5f, 12.92f }, { -14974.0f, 341.0f, 13.17f }, { -14976.5f, 349.0f, 13.10f },
};

// Off the deck = more than 30 yd from its middle, or below the deck (the cabins and the sea are under z 9.5). Ours.
static Position const SwabDeckCentre = { -14963.0f, 348.0f, 12.9f };
float constexpr SWAB_DECK_RADIUS    = 30.0f;
float constexpr SWAB_DECK_MIN_Z     = 9.5f;

static Creature* FindPrivateCreatureOf(Player* player, uint32 entry, float range)
{
    std::list<Creature*> creatures;
    player->GetCreatureListWithEntryInGrid(creatures, entry, range);
    for (Creature* creature : creatures)
        if (creature->IsAlive() && !creature->IsDestroyedObject() && creature->GetPrivateObjectOwner() == player->GetGUID())
            return creature;
    return nullptr;
}

// A round may start for a player with Swabbing Duty in progress and no round running (no carry-over: a failed round is gone at
// once, so the next mop always starts from 0 s; brief E1 step 6)
static bool CanStartSwabbing(Player* player)
{
    return player->IsAlive() && player->GetQuestStatus(QUEST_SWABBING_DUTY) == QUEST_STATUS_INCOMPLETE
        && !player->HasAura(SPELL_SWABBING_THE_DECKS) && !FindPrivateCreatureOf(player, NPC_SWABBING_DUTY_CONTROLLER, 100.0f);
}

// 204422 - Swabbie's Mop (type 22, 81358, one charge, 4 on the Riptide's deck)
// What the player sees (sourced, 26633's objective and comments): with the quest he picks up a mop (it disappears for its
// respawn) and the round begins. Ours: without the quest, or while a round runs, the click does nothing and the mop stays
// (the mop's PlayerCondition 10132 is client data this core does not evaluate).
struct go_swabbies_mop : public GameObjectAI
{
    go_swabbies_mop(GameObject* go) : GameObjectAI(go) { }

    bool OnGossipHello(Player* player, bool isUse) override
    {
        // The client's report of the same click comes with isUse false
        if (!isUse)
            return false;

        if (!CanStartSwabbing(player))
            return true;

        // The round starts here; the mop's own server-side spell (81358, cast on him by a trigger right after) then finds it
        // running and does nothing. Either alone would start it.
        player->CastSpell(player, SPELL_SUMMON_SWAB_CONTROLLER, true);
        return false;
    }
};

// 81358 - (server-side spell of the Swabbie's Mop): the swabber summons the controller and gets the 120 s clock
class spell_swabbing_duty_mop : public SpellScript
{
    PrepareSpellScript(spell_swabbing_duty_mop);

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        Player* player = GetHitPlayer();
        if (!player || !CanStartSwabbing(player))
            return;

        player->CastSpell(player, SPELL_SUMMON_SWAB_CONTROLLER, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_swabbing_duty_mop::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 43512 - Swabbing Duty Controller (personal, invisible; one per round)
// What the player sees (texts sourced: broadcast 43603-43610 in the quest's block, shown as boss whispers in the middle of his
// screen; 50832 Duncan's offer after a failure, 2011-02-03 [+70]): "You have your mop...", then stains appear on the deck one by
// one, two at a time, then faster; old ones grow and get a red arrow; one left too long ruins the deck ("The deck is ruined...",
// Swabbing the Decks gone, every stain gone) and Duncan asks whether he needs help - his paid option is the way round it. Two
// minutes without a ruined stain: the stains go and the objective completes (81357). Numbers ours (see above).
// Ends (ours): leaving the deck or the clock cancelled -> ruined as above; death -> the round is cleared without the ruined line
// or Duncan's offer (he is dead; the next mop after the rez starts afresh); the quest abandoned or completed another way
// (Duncan's option) or the player gone -> the round is cleared without a word.
struct npc_swabbing_duty_controller : public ScriptedAI
{
    npc_swabbing_duty_controller(Creature* creature) : ScriptedAI(creature) { }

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
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetDisplayId(DISPLAY_INVISIBLE_STALKER);

        // 81347's second effect gives the clock; should it not land, the round still has one
        if (!player->HasAura(SPELL_SWABBING_THE_DECKS))
            player->AddAura(SPELL_SWABBING_THE_DECKS, player);

        _started = true;
        _elapsed = 0;
        _nextSpawn = SWAB_FIRST_STAIN;
        _checkTimer = 500;
        Talk(TEXT_SWAB_START, player);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    Player* GetSwabber() const
    {
        return ObjectAccessor::GetPlayer(*me, _playerGUID);
    }

    uint32 CountUncleaned() const
    {
        uint32 count = 0;
        for (auto const& stain : _stains)
            if (!stain.second)
                ++count;
        return count;
    }

    void SpawnStain()
    {
        if (CountUncleaned() >= SWAB_MAX_STAINS)
            return;

        // A free spot: none of this round's stains within 2.5 yd
        uint32 const count = uint32(std::size(SwabStainSpots));
        uint32 const first = urand(0, count - 1);
        for (uint32 i = 0; i < count; ++i)
        {
            Position const& spot = SwabStainSpots[(first + i) % count];
            bool taken = false;
            for (auto const& stain : _stains)
                if (Creature* other = ObjectAccessor::GetCreature(*me, stain.first))
                    if (other->GetExactDist2d(&spot) < 2.5f)
                    {
                        taken = true;
                        break;
                    }
            if (taken)
                continue;

            Position pos = spot;
            pos.SetOrientation(frand(0.0f, 2.0f * float(M_PI)));
            if (TempSummon* stain = me->SummonCreature(NPC_DECK_STAIN, pos, TEMPSUMMON_MANUAL_DESPAWN, 0ms, 0, _playerGUID))
                _stains[stain->GetGUID()] = false;
            return;
        }
    }

    // The next wave: how many stains, and when the one after it comes
    void SpawnWave(Player* player)
    {
        uint32 count = 1;
        if (_nextSpawn < SWAB_PHASE_B)
        {
            if (!_toldFirst)
            {
                _toldFirst = true;
                Talk(TEXT_SWAB_FIRST_STAIN, player);
            }
            _nextSpawn += 8 * IN_MILLISECONDS;
            if (_nextSpawn > SWAB_PHASE_B - 3 * IN_MILLISECONDS)
                _nextSpawn = SWAB_PHASE_B;
        }
        else if (_nextSpawn < SWAB_PHASE_C)
        {
            count = 2;
            if (!_toldTwoMore)
            {
                _toldTwoMore = true;
                Talk(TEXT_SWAB_TWO_MORE, player);
            }
            _nextSpawn += 10 * IN_MILLISECONDS;
            if (_nextSpawn > SWAB_PHASE_C)
                _nextSpawn = SWAB_PHASE_C;
        }
        else
        {
            if (!_toldFaster)
            {
                _toldFaster = true;
                Talk(TEXT_SWAB_FASTER, player);
            }
            _nextSpawn += 5 * IN_MILLISECONDS;
        }

        for (uint32 i = 0; i < count; ++i)
            SpawnStain();
    }

    void SetGUID(ObjectGuid guid, int32 id) override
    {
        if (_done)
            return;

        auto itr = _stains.find(guid);
        if (itr == _stains.end())
            return;

        Player* player = GetSwabber();
        switch (id)
        {
            case STAIN_EVENT_ARROW:
                if (!_toldArrow && player)
                {
                    _toldArrow = true;
                    Talk(TEXT_SWAB_DONT_LET_SIT, player);
                }
                break;
            case STAIN_EVENT_WARN:
                // At most once every 5 s, so that two stains warning together say it once (ours)
                if (player && _elapsed >= _lastWarn + 5 * IN_MILLISECONDS)
                {
                    _lastWarn = _elapsed;
                    Talk(TEXT_SWAB_ABOUT_TO_RUIN, player);
                }
                break;
            case STAIN_EVENT_RUINED:
                Fail(true);
                break;
            case STAIN_EVENT_CLEANED:
                itr->second = true;
                break;
            default:
                break;
        }
    }

    // Every half second: is the round still on?
    bool CheckRound(Player* player)
    {
        if (!player || !player->IsInWorld() || player->GetMapId() != me->GetMapId() || player->GetSession()->PlayerLogout())
        {
            Finish();
            return false;
        }

        if (player->GetQuestStatus(QUEST_SWABBING_DUTY) != QUEST_STATUS_INCOMPLETE)
        {
            // Abandoned, or completed through Duncan's paid option during the round: the clock goes too, or it would refuse
            // the next mop for up to two minutes after a retake
            player->RemoveAurasDueToSpell(SPELL_SWABBING_THE_DECKS);
            Finish();
            return false;
        }

        if (!player->HasAura(SPELL_SWABBING_THE_DECKS))
        {
            // The clock ran out in the same tick as ours: the deck is clean. Cancelled or lost to death: ruined.
            if (_elapsed + 2 * IN_MILLISECONDS >= SWAB_ROUND_LENGTH && player->IsAlive())
                Succeed(player);
            else
                Fail(player->IsAlive());
            return false;
        }

        if (!player->IsAlive() || player->GetExactDist2d(&SwabDeckCentre) > SWAB_DECK_RADIUS || player->GetPositionZ() < SWAB_DECK_MIN_Z)
        {
            Fail(player->IsAlive());
            return false;
        }

        return true;
    }

    void Succeed(Player* player)
    {
        if (_done)
            return;

        // 81357 credits the summoner (target 92); the direct credit only if the spell did not land
        DoCast(me, SPELL_SWABBING_CREDIT, true);
        if (player->GetQuestStatus(QUEST_SWABBING_DUTY) == QUEST_STATUS_INCOMPLETE)
            player->KilledMonsterCredit(NPC_DECK_STAIN);

        player->RemoveAurasDueToSpell(SPELL_SWABBING_THE_DECKS);
        Finish();
    }

    void Fail(bool tell)
    {
        if (_done)
            return;

        if (Player* player = GetSwabber())
        {
            player->RemoveAurasDueToSpell(SPELL_SWABBING_THE_DECKS);

            if (tell && player->IsInWorld())
            {
                Talk(TEXT_SWAB_RUINED, player);
                if (Creature* duncan = player->FindNearestCreature(NPC_PRETTY_BOY_DUNCAN, 50.0f))
                    if (duncan->IsAIEnabled && !duncan->IsInCombat())
                        duncan->AI()->Talk(TEXT_DUNCAN_NEED_HELP, player);
            }
        }

        Finish();
    }

    // Every stain and the controller go at once
    void Finish()
    {
        if (_done)
            return;
        _done = true;

        for (auto const& stain : _stains)
            if (Creature* creature = ObjectAccessor::GetCreature(*me, stain.first))
                creature->DespawnOrUnsummon();
        _stains.clear();

        me->DespawnOrUnsummon();
    }

    // The swabber leaving the world unsummons his summons without running Finish
    void Unsummoned() override
    {
        if (_done)
            return;
        _done = true;

        for (auto const& stain : _stains)
            if (Creature* creature = ObjectAccessor::GetCreature(*me, stain.first))
                creature->DespawnOrUnsummon();
        _stains.clear();
    }

    void UpdateAI(uint32 diff) override
    {
        if (!_started || _done)
            return;

        _elapsed += diff;

        if (_checkTimer <= diff)
        {
            _checkTimer = 500;
            if (!CheckRound(GetSwabber()))
                return;
        }
        else
            _checkTimer -= diff;

        Player* player = GetSwabber();
        if (!player)
            return;

        if (_elapsed >= SWAB_ROUND_LENGTH)
        {
            Succeed(player);
            return;
        }

        while (!_done && _nextSpawn <= SWAB_LAST_SPAWN && _elapsed >= _nextSpawn)
            SpawnWave(player);
    }

private:
    ObjectGuid _playerGUID;
    std::map<ObjectGuid, bool> _stains;    // stain -> cleaned
    uint32 _elapsed = 0;
    uint32 _nextSpawn = SWAB_FIRST_STAIN;
    uint32 _checkTimer = 500;
    uint32 _lastWarn = 0;
    bool _started = false;
    bool _done = false;
    bool _toldFirst = false;
    bool _toldTwoMore = false;
    bool _toldFaster = false;
    bool _toldArrow = false;
};

// 43511 - Deck Stain (personal; npcflag spellclick, npc_spellclick_spells 81353)
// What the player sees (sourced: comments 2010-11-28 [+1], 2010-12-03 [+2], 2010-12-31 [+3], 2011-01-05 [+2], 2011-01-17 [+2],
// 2014-01-04 [+3]): a slime stain on the deck that grows as it ages and gets a red arrow over it; a click on it (cog cursor, from
// up to 10 yd) swabs it - it counts at once and is gone about 4 s later; a second click does nothing. Sizes and times ours.
struct npc_swabbing_duty_stain : public ScriptedAI
{
    npc_swabbing_duty_stain(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _controllerGUID = summoner->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetObjectScale(STAIN_SCALE_START);
        _age = 0;
        _tick = 0;
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    Creature* GetController() const
    {
        return ObjectAccessor::GetCreature(*me, _controllerGUID);
    }

    void Notify(int32 event)
    {
        if (Creature* controller = GetController())
            if (controller->IsAIEnabled)
                controller->AI()->SetGUID(me->GetGUID(), event);
    }

    void DoAction(int32 action) override
    {
        if (action != ACTION_STAIN_MOPPED || _cleaned || _ruined)
            return;

        _cleaned = true;
        _fadeTimer = STAIN_FADE_TIME;
        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        me->RemoveAurasDueToSpell(SPELL_STAIN_ARROW);
        Notify(STAIN_EVENT_CLEANED);
    }

    void UpdateAI(uint32 diff) override
    {
        _tick += diff;
        if (_tick >= IN_MILLISECONDS)
        {
            _tick -= IN_MILLISECONDS;
            // No round, no stain
            Creature* controller = GetController();
            if (!controller || !controller->IsAlive() || controller->IsDestroyedObject())
            {
                me->DespawnOrUnsummon();
                return;
            }
        }

        if (_cleaned)
        {
            if (_fadeTimer <= diff)
            {
                _fadeTimer = 0;
                me->DespawnOrUnsummon();
            }
            else
                _fadeTimer -= diff;
            return;
        }

        if (_ruined)
            return;

        _age += diff;
        if (_age / 500 != (_age - diff) / 500)
            me->SetObjectScale(STAIN_SCALE_START + (STAIN_SCALE_END - STAIN_SCALE_START) * std::min(1.0f, float(_age) / float(STAIN_RUIN_AGE)));

        if (!_arrow && _age >= STAIN_ARROW_AGE)
        {
            _arrow = true;
            DoCast(me, SPELL_STAIN_ARROW, true);
            Notify(STAIN_EVENT_ARROW);
        }

        if (!_warned && _age >= STAIN_WARN_AGE)
        {
            _warned = true;
            Notify(STAIN_EVENT_WARN);
        }

        if (_age >= STAIN_RUIN_AGE)
        {
            _ruined = true;
            Notify(STAIN_EVENT_RUINED);
        }
    }

private:
    ObjectGuid _controllerGUID;
    uint32 _age = 0;
    uint32 _tick = 0;
    uint32 _fadeTimer = 0;
    bool _arrow = false;
    bool _warned = false;
    bool _ruined = false;
    bool _cleaned = false;
};

// 81353 - Swabbing Duty: Mop Stain (the stain's spellclick; the clicker casts it on the stain)
class spell_swabbing_duty_mop_stain : public SpellScript
{
    PrepareSpellScript(spell_swabbing_duty_mop_stain);

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Creature* stain = GetHitCreature();
        Unit* caster = GetCaster();
        if (!stain || !caster || stain->GetEntry() != NPC_DECK_STAIN || stain->GetPrivateObjectOwner() != caster->GetGUID())
            return;

        if (stain->IsAIEnabled)
            stain->AI()->DoAction(ACTION_STAIN_MOPPED);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_swabbing_duty_mop_stain::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// ---------------------------------------------------------------------------------------------------------------------------
// Our Mortal Enemies (26648) - brief E2
// ---------------------------------------------------------------------------------------------------------------------------

enum OurMortalEnemies
{
    QUEST_OUR_MORTAL_ENEMIES        = 26648,
    SPELL_DEAD_EYES_INTUITION       = 81471,   // APPLY_AREA_AURA_PET, MOD_INVISIBILITY_DETECT type 7 / 1000, 60 yd, area 297
    AREA_JAGUERO_ISLE               = 297,

    TEXT_DEAD_EYE_SUMMONED          = 0,       // 43635 Let's take these ninjas out, boss.  I already see some of 'em up ahead.
    TEXT_DEAD_EYE_DONE              = 1,       // 43634 I should get going back to the Crimson Veil.  See you there.
};

// 43557 - "Dead-Eye" Drederick McGumm (summoned by the flare gun 59226: 81490, SummonProperties 2945, personal, Jaguero Isle only)
// What the player sees (sourced: comments 2010-11-25 [+42], 2012-11-26 [+1], 2013-08-25 [+20]; broadcast 43635 / 43634; DBC
// 81471): Dead-Eye appears, says "Let's take these ninjas out, boss...", follows him, and the ninjas (quest invisibility 81464,
// type 7 / 100) become visible to him; at the 15th ninja he says "I should get going back to the Crimson Veil. See you there." and
// leaves. Fire the flare again if he is gone (81490 is refused only while the player has 81471).
// The sight is the DBC's own: Dead-Eye carries Dead-Eye's Intuition, an area aura that reaches his owner within 60 yd (the
// summon effect makes the player his owner, SpellEffects.cpp ALLY category: SetOwnerGUID), so it ends when he goes. Brief E2
// assumed the area aura reaches nobody and put the aura on the player; that path is kept only as a fallback for a Dead-Eye
// without an owner. Ours: he does not fight (passive, not attackable); he leaves quietly when the player dies, is 100 yd away,
// leaves the map or abandons the quest.
struct npc_dead_eye_mcgumm : public ScriptedAI
{
    npc_dead_eye_mcgumm(Creature* creature) : ScriptedAI(creature) { }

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
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->GetMotionMaster()->MoveFollow(player, 2.5f, PET_FOLLOW_ANGLE);
        Talk(TEXT_DEAD_EYE_SUMMONED, player);
        // The summon effect makes the player his owner only after this hook (SpellEffects.cpp: SummonCreature, then SetOwnerGUID),
        // so the sight is given on the first tick
        _checkTimer = 100;
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    Player* GetPlayer() const
    {
        return ObjectAccessor::GetPlayer(*me, _playerGUID);
    }

    bool OwnsSight() const
    {
        return me->GetOwnerGUID() == _playerGUID;
    }

    void GiveSight(Player* player)
    {
        if (OwnsSight())
        {
            if (!me->HasAura(SPELL_DEAD_EYES_INTUITION))
                me->AddAura(SPELL_DEAD_EYES_INTUITION, me);
        }
        else if (player->GetAreaId() == AREA_JAGUERO_ISLE && !player->HasAura(SPELL_DEAD_EYES_INTUITION))
            player->AddAura(SPELL_DEAD_EYES_INTUITION, player);
    }

    void TakeSight(Player* player)
    {
        me->RemoveAurasDueToSpell(SPELL_DEAD_EYES_INTUITION);
        // The fallback aura is the player's own (caster = the player); one cast by Dead-Eye goes with him
        if (player && player->IsInWorld() && !player->GetSession()->PlayerLogout())
            player->RemoveAurasDueToSpell(SPELL_DEAD_EYES_INTUITION, player->GetGUID());
    }

    void Leave(bool done)
    {
        if (_leaving)
            return;
        _leaving = true;

        Player* player = GetPlayer();
        if (done && player)
            Talk(TEXT_DEAD_EYE_DONE, player);
        TakeSight(player);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        me->DespawnOrUnsummon(done ? 3000 : 0);
    }

    void Unsummoned() override
    {
        if (!_leaving)
        {
            _leaving = true;
            TakeSight(GetPlayer());
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (_leaving)
            return;

        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = IN_MILLISECONDS;

        Player* player = GetPlayer();
        if (!player || !player->IsInWorld() || !player->IsAlive() || player->GetMapId() != me->GetMapId() || me->GetDistance(player) > 100.0f)
        {
            Leave(false);
            return;
        }

        QuestStatus const status = player->GetQuestStatus(QUEST_OUR_MORTAL_ENEMIES);
        if (status == QUEST_STATUS_COMPLETE || status == QUEST_STATUS_REWARDED)
        {
            Leave(true);
            return;
        }
        if (status != QUEST_STATUS_INCOMPLETE)
        {
            Leave(false);
            return;
        }

        GiveSight(player);
        if (me->GetMotionMaster()->GetCurrentMovementGeneratorType() != FOLLOW_MOTION_TYPE)
            me->GetMotionMaster()->MoveFollow(player, 2.5f, PET_FOLLOW_ANGLE);
    }

private:
    ObjectGuid _playerGUID;
    uint32 _checkTimer = IN_MILLISECONDS;
    bool _leaving = false;
};

// ---------------------------------------------------------------------------------------------------------------------------
// Drive-By Piracy (26649) - brief E3
// ---------------------------------------------------------------------------------------------------------------------------

enum DriveByPiracy
{
    QUEST_DRIVE_BY_PIRACY           = 26649,

    NPC_BLOODSAIL_ATTACK_BOAT       = 43588,   // vehicle 974: seat 0 (8240) the oarsman, seat 1 (8241, can attack, turns) the cannon
    NPC_BLOODSAIL_OARSMAN_RIDER     = 43587,   // accessory, Holding an Oar 81534
    NPC_PORTABLE_OL_BLASTY          = 43595,   // accessory, vehicle 972: seat 0 (8235) CAN_CONTROL - the player
    NPC_VENTURE_CO_OIL_WORKER       = 43596,

    SPELL_BLOODSAIL_ATTACK_BOAT     = 81537,   // SUMMON 43588, SummonProperties 161 (vehicle), DEST_DB
    SPELL_RIDE_VEHICLE_HARDCODED    = 46598,

    BOAT_SEAT_OARSMAN               = 0,
    BOAT_SEAT_CANNON                = 1,
    CANNON_SEAT_PLAYER              = 0,

    SUMMON_PROPERTIES_ATTACK_BOAT   = 161,
    BOAT_SUMMON_DURATION            = 900,     // s; the ride turns home at 600 s at the latest

    ACTION_DRIVEBY_RETURN           = 1,       // Return to Shore 81570 (button 5)
    ACTION_DRIVEBY_PLAYER_LEFT      = 2,       // the player left the cannon

    // creature_text 43587 (broadcast 43660-43677)
    TEXT_OARS_START                 = 0,       // 43660 Yarr, hold on tight, me hearty...
    TEXT_OARS_UNDER_WAY_1           = 1,       // 43662 We be headin' up t' where the goblins say they found black gold...
    TEXT_OARS_UNDER_WAY_2           = 2,       // 43664 I'll steer, you handle Ol' Blasty...
    TEXT_OARS_AT_STOP               = 3,       // 43665 / 43666 / 43667 / 43669 / 43675
    TEXT_OARS_MOVE_ON               = 4,       // 43672 / 43673
    TEXT_OARS_RETREAT               = 5,       // 43671 Retreat, says I!
    TEXT_OARS_RETURN_TO_SHORE       = 6,       // 43677 Aye-aye, sir.  Heavin' to and returnin' back t' shore.

    EVENT_DRIVEBY_BOARD_CHECK       = 1,
    EVENT_DRIVEBY_START             = 2,
    EVENT_DRIVEBY_CHECK             = 3,
    EVENT_DRIVEBY_TEXT_1            = 4,
    EVENT_DRIVEBY_TEXT_2            = 5,
    EVENT_DRIVEBY_LEAVE_STOP        = 6,
    EVENT_DRIVEBY_TURN_HOME         = 7,
    EVENT_DRIVEBY_STEP_OVERDUE      = 8,
    EVENT_DRIVEBY_ASHORE            = 9,

    POINT_DRIVEBY_STEP              = 1,
};

// The route (all ours, nothing sniffed: plan question Q7). Out of the Oarsman's cove, north up the channel between the mainland
// and Jaguero Isle, then a loop round the six oil-rig clusters (two today, six with S3's spawns: 43 -> 108 Oil Workers), one
// stop beside each, 15 s per stop ("he stops at each for 2-3 shots", 2011-01-29 [+19]), looping until the 75th kill. Every
// stop 38-52 yd from its nearest worker (Fire! 81541 reaches 150 yd, SpellRange 152) and the lower decks within 70 yd; the upper
// decks are farther than the 74 yd of group kill credit from any spot on the water, so a grouped rider is credited by the shell's
// script (spell_drive_by_piracy_fire_effect). Every leg over water at least 2.5 yd deep (the boat's summon spot, both TDBs', is
// 2.1 yd), no rig model within 5 yd at sea level and no platform overhead (vmaps; internal notes route.py and
// cover.py, table in coders\S7.md). Legs longer than 150 yd are driven in pieces (archetypes: a long linear spline draws wrong on
// the client). Sea level is z 0 all the way.
struct DriveByNode
{
    float X, Y;
    bool Stop;
};

static DriveByNode const DriveByNodes[] =
{
    { -14865.4f,  296.4f, false },   //  0 the boat's summon point (spell_target_position 81537, both TDBs), the end of the ride
    { -14820.0f,  240.0f, false },   //  1 out of the cove
    { -14760.0f,  160.0f, false },   //  2 the channel west of Jaguero Isle
    { -14680.0f,  100.0f, false },   //  3
    { -14590.0f,   75.0f, false },   //  4
    { -14500.0f,   50.0f, false },   //  5
    { -14440.0f,    0.0f, false },   //  6 out of the channel
    { -14401.0f,  -93.0f, true  },   //  7 stop: the rig at (-14366,-73)     12 / 19 workers within 70 yd
    { -14335.0f, -245.0f, false },   //  8 round the south side of the next rig
    { -14290.0f, -230.0f, true  },   //  9 stop: the rig at (-14290,-190)    24 / 24
    { -14136.0f, -272.0f, true  },   // 10 stop: the rig at (-14151,-246)     7 / 15
    { -13985.0f, -315.0f, true  },   // 11 stop: the rig at (-13985,-280)     8 / 15
    { -13964.0f, -356.0f, true  },   // 12 stop: the rig at (-13924,-356)    16 / 16
    { -14152.0f, -342.0f, true  },   // 13 stop: the rig at (-14152,-372)     9 / 19
    { -14240.0f, -300.0f, false },   // 14 back west, south of the (-14290,-190) rig
    { -14340.0f, -250.0f, false },   // 15
    { -14420.0f, -140.0f, false },   // 16 to the first stop again
};

uint8 constexpr DRIVEBY_NODE_COUNT      = uint8(std::size(DriveByNodes));
uint8 constexpr DRIVEBY_LAST_OUTBOUND   = 6;
float constexpr DRIVEBY_Z               = 0.0f;
float constexpr DRIVEBY_SPEED           = 21.0f;   // yd/s: 'rows like a power boat' (2010-11-25 replies)
float constexpr DRIVEBY_SPEED_SLOW      = 8.4f;    // yd/s, the last 25 yd into a stop: 'I'll slow down when we get closer!' (43664)
float constexpr DRIVEBY_MAX_STEP        = 150.0f;
uint32 constexpr DRIVEBY_STOP_TIME      = 15 * IN_MILLISECONDS;

// The next node on the way out and round the loop
static uint8 const DriveByForward[DRIVEBY_NODE_COUNT] = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 7 };
// The next node on the way home (every leg checked like the loop's; from stop 10 by way of stop 9, as the straight line to stop 7
// runs under the (-14290,-190) platform)
static uint8 const DriveByHome[DRIVEBY_NODE_COUNT]    = { 0, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 7, 11, 14, 15, 16, 7 };

static Position DriveByNodePos(uint8 node)
{
    return Position(DriveByNodes[node].X, DriveByNodes[node].Y, DRIVEBY_Z);
}

// 43588 - Bloodsail Attack Boat (summoned for the player by 81537; the oarsman and the cannon are its accessories)
// What the player sees (sourced: 26649's text and comments 2010-11-25 [+189] and replies, 2011-01-29 [+19], 2011-09-14 [+12],
// 2011-01-02 [+2], 2013-03-03 [+5], 2010-11-28 [+3]; broadcast 43660-43677): he is put behind a portable Ol' Blasty in a rowboat
// with a Bloodsail oarsman ("Yarr, hold on tight..."), who rows fast out to the Venture Company's oil rigs, stops at each ("Here
// we are! Fire at will!" and the like), moves on ("On t' the next one!") and keeps circling them with no timer; when the 75
// goblins are down he says "Retreat, says I!" and rows back; button 5 (Return to Shore) gets "Aye-aye, sir..." and the same
// trip back; at the start everyone is put off and the player lands in the water.
// Ours: the route and speeds; the stop time; leaving the cannon ends the ride where the boat is (he swims); the quest abandoned
// on the water sends the boat home; at 600 s the boat turns home at the latest.
struct npc_bloodsail_attack_boat : public ScriptedAI
{
    npc_bloodsail_attack_boat(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (summoner->GetTypeId() != TYPEID_PLAYER)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _playerGUID = summoner->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetDisableGravity(true);
        me->SetWalk(false);
        me->setActive(true, ActiveFlags::Script);   // about 1 200 yd round the rigs: keep the grids loaded around the boat

        if (Creature* oarsman = GetOarsman())
        {
            oarsman->SetReactState(REACT_PASSIVE);
            oarsman->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        }

        _events.Reset();
        _events.ScheduleEvent(EVENT_DRIVEBY_BOARD_CHECK, 1s);
        _events.ScheduleEvent(EVENT_DRIVEBY_START, 2500ms);
        _events.ScheduleEvent(EVENT_DRIVEBY_TURN_HOME, 600s);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    Player* GetRider() const
    {
        return ObjectAccessor::GetPlayer(*me, _playerGUID);
    }

    Creature* GetSeated(int8 seat) const
    {
        if (Vehicle* kit = me->GetVehicleKit())
            if (Unit* passenger = kit->GetPassenger(seat))
                return passenger->ToCreature();
        return nullptr;
    }

    Creature* GetOarsman() const { return GetSeated(BOAT_SEAT_OARSMAN); }
    Creature* GetCannon() const { return GetSeated(BOAT_SEAT_CANNON); }

    bool IsRiding(Player* player) const
    {
        Creature* cannon = GetCannon();
        return player && cannon && player->GetVehicleBase() == cannon;
    }

    void OarsmanSays(uint8 group)
    {
        if (Creature* oarsman = GetOarsman())
            if (oarsman->IsAIEnabled)
                oarsman->AI()->Talk(group, GetRider());
    }

    // Drive to a node: in pieces of at most 150 yd, the last 25 yd into a stop slowly
    void MoveToNode(uint8 node)
    {
        _target = node;
        _steps.clear();
        _step = 0;
        _moving = true;

        Position const from = me->GetPosition();
        Position const to = DriveByNodePos(node);
        float const dist = from.GetExactDist2d(&to);
        float const slow = (DriveByNodes[node].Stop && !_returning && dist > 45.0f) ? 25.0f : 0.0f;
        float const fast = dist - slow;
        uint32 const pieces = std::max(1u, uint32(std::ceil(fast / DRIVEBY_MAX_STEP)));
        for (uint32 i = 1; i <= pieces; ++i)
        {
            float const f = (fast * i / pieces) / std::max(dist, 0.1f);
            _steps.emplace_back(Position(from.GetPositionX() + (to.GetPositionX() - from.GetPositionX()) * f,
                from.GetPositionY() + (to.GetPositionY() - from.GetPositionY()) * f, DRIVEBY_Z), DRIVEBY_SPEED);
        }
        if (slow > 0.0f)
            _steps.emplace_back(to, DRIVEBY_SPEED_SLOW);

        NextStep();
    }

    void NextStep()
    {
        if (_step >= _steps.size())
        {
            _moving = false;
            _events.CancelEvent(EVENT_DRIVEBY_STEP_OVERDUE);
            ArriveAt(_target);
            return;
        }

        Position const& pos = _steps[_step].first;
        float const speed = _steps[_step].second;
        // The spline takes the run, swim or flight speed by the boat's movement flags (it may count as swimming in the sea:
        // Creature::UpdateMovementFlags); each rate is set so that all three give the same yards per second
        me->SetSpeed(MOVE_RUN, speed / baseMoveSpeed[MOVE_RUN]);
        me->SetSpeed(MOVE_SWIM, speed / baseMoveSpeed[MOVE_SWIM]);
        me->SetSpeed(MOVE_FLIGHT, speed / baseMoveSpeed[MOVE_FLIGHT]);
        me->GetMotionMaster()->MovePoint(POINT_DRIVEBY_STEP, pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), false);

        // Should a piece never report its end, the ride ends 10 s after it should have
        float const seconds = me->GetExactDist2d(&pos) / speed;
        _events.RescheduleEvent(EVENT_DRIVEBY_STEP_OVERDUE, Milliseconds(uint32(seconds * IN_MILLISECONDS) + 10 * IN_MILLISECONDS));
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE || id != POINT_DRIVEBY_STEP || _ended || !_moving)
            return;

        ++_step;
        NextStep();
    }

    void ArriveAt(uint8 node)
    {
        _prev = node;

        if (_returning)
        {
            if (node == 0)
            {
                _events.ScheduleEvent(EVENT_DRIVEBY_ASHORE, 1s);
                return;
            }
            MoveToNode(DriveByHome[node]);
            return;
        }

        if (DriveByNodes[node].Stop)
        {
            if (QuestDone())
            {
                StartHome(TEXT_OARS_RETREAT);
                return;
            }
            OarsmanSays(TEXT_OARS_AT_STOP);
            _atStop = true;
            _events.ScheduleEvent(EVENT_DRIVEBY_LEAVE_STOP, Milliseconds(DRIVEBY_STOP_TIME));
            return;
        }

        MoveToNode(DriveByForward[node]);
    }

    bool QuestDone() const
    {
        Player* player = GetRider();
        return player && player->GetQuestStatus(QUEST_DRIVE_BY_PIRACY) == QUEST_STATUS_COMPLETE;
    }

    // Home: from a stop or a node along the home table; while moving on the way out back to where it came from; while moving
    // round the loop to the end of the current leg first (every node's way home is checked, not every point between)
    void StartHome(uint8 text)
    {
        if (_returning || _ended)
            return;
        _returning = true;
        _atStop = false;
        _events.CancelEvent(EVENT_DRIVEBY_LEAVE_STOP);
        _events.CancelEvent(EVENT_DRIVEBY_TEXT_1);
        _events.CancelEvent(EVENT_DRIVEBY_TEXT_2);

        if (!_started)
        {
            // Still at the summon point: put him off at once
            End(true);
            return;
        }

        OarsmanSays(text);

        if (_moving)
        {
            if (_target <= DRIVEBY_LAST_OUTBOUND && _prev < _target)
                MoveToNode(_prev);
            // round the loop: carry on, ArriveAt follows the home table
            return;
        }

        MoveToNode(DriveByHome[_prev]);
    }

    void DoAction(int32 action) override
    {
        switch (action)
        {
            case ACTION_DRIVEBY_RETURN:
                StartHome(TEXT_OARS_RETURN_TO_SHORE);
                break;
            case ACTION_DRIVEBY_PLAYER_LEFT:
                if (_boarded)
                    End(false);
                break;
            default:
                break;
        }
    }

    // Ashore (the rider is put off at the start and lands in the water, as sourced) or ended early (put off where the boat is).
    // The boat and its two accessories go at once either way.
    void End(bool /*ashore*/)
    {
        if (_ended)
            return;
        _ended = true;
        _events.Reset();

        if (Player* player = GetRider())
            if (IsRiding(player))
                player->ExitVehicle();

        if (Vehicle* kit = me->GetVehicleKit())
            for (int8 seat = BOAT_SEAT_OARSMAN; seat <= BOAT_SEAT_CANNON; ++seat)
                if (Unit* passenger = kit->GetPassenger(seat))
                    if (passenger->GetTypeId() == TYPEID_UNIT && passenger->IsSummon())
                        passenger->ToTempSummon()->UnSummon();

        me->DespawnOrUnsummon();
    }

    void Unsummoned() override
    {
        if (_ended)
            return;
        _ended = true;
        _events.Reset();
        if (Player* player = GetRider())
            if (IsRiding(player) && player->IsInWorld() && !player->GetSession()->PlayerLogout())
                player->ExitVehicle();
    }

    void UpdateAI(uint32 diff) override
    {
        if (_ended)
            return;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_DRIVEBY_BOARD_CHECK:
                    if (!IsRiding(GetRider()))
                    {
                        TC_LOG_ERROR("scripts", "npc_bloodsail_attack_boat: the rider did not board the cannon");
                        End(false);
                        return;
                    }
                    _boarded = true;
                    _events.ScheduleEvent(EVENT_DRIVEBY_CHECK, 1s);
                    break;
                case EVENT_DRIVEBY_START:
                    _started = true;
                    OarsmanSays(TEXT_OARS_START);
                    _events.ScheduleEvent(EVENT_DRIVEBY_TEXT_1, 7s);
                    _events.ScheduleEvent(EVENT_DRIVEBY_TEXT_2, 16s);
                    _prev = 0;
                    MoveToNode(DriveByForward[0]);
                    break;
                case EVENT_DRIVEBY_TEXT_1:
                    OarsmanSays(TEXT_OARS_UNDER_WAY_1);
                    break;
                case EVENT_DRIVEBY_TEXT_2:
                    OarsmanSays(TEXT_OARS_UNDER_WAY_2);
                    break;
                case EVENT_DRIVEBY_CHECK:
                {
                    Player* player = GetRider();
                    if (!player || !player->IsInWorld() || !player->IsAlive() || !IsRiding(player))
                    {
                        End(false);
                        return;
                    }
                    if (!_returning)
                    {
                        QuestStatus const status = player->GetQuestStatus(QUEST_DRIVE_BY_PIRACY);
                        if (status == QUEST_STATUS_COMPLETE && _atStop)
                            StartHome(TEXT_OARS_RETREAT);
                        else if (status != QUEST_STATUS_COMPLETE && status != QUEST_STATUS_INCOMPLETE)
                            StartHome(TEXT_OARS_RETURN_TO_SHORE);   // abandoned on the water (ours)
                    }
                    _events.ScheduleEvent(EVENT_DRIVEBY_CHECK, 1s);
                    break;
                }
                case EVENT_DRIVEBY_LEAVE_STOP:
                    _atStop = false;
                    if (QuestDone())
                    {
                        StartHome(TEXT_OARS_RETREAT);
                        break;
                    }
                    OarsmanSays(TEXT_OARS_MOVE_ON);
                    MoveToNode(DriveByForward[_prev]);
                    break;
                case EVENT_DRIVEBY_TURN_HOME:
                    StartHome(TEXT_OARS_RETURN_TO_SHORE);
                    break;
                case EVENT_DRIVEBY_STEP_OVERDUE:
                    TC_LOG_ERROR("scripts", "npc_bloodsail_attack_boat: a leg to node %u did not end in time at %.1f %.1f, ending the ride",
                        uint32(_target), me->GetPositionX(), me->GetPositionY());
                    End(false);
                    return;
                case EVENT_DRIVEBY_ASHORE:
                    End(true);
                    return;
                default:
                    break;
            }
            if (_ended)
                return;
        }
    }

private:
    ObjectGuid _playerGUID;
    EventMap _events;
    std::vector<std::pair<Position, float>> _steps;
    size_t _step = 0;
    uint8 _target = 0;
    uint8 _prev = 0;
    bool _boarded = false;
    bool _started = false;
    bool _moving = false;
    bool _atStop = false;
    bool _returning = false;
    bool _ended = false;
};

// 43595 - Portable Ol' Blasty (the boat's seat-1 accessory; the player controls it: spell1 Ready 81513, spell2 Aim 81514,
// spell3 Fire! 81541 -> 81540 with knock-back, spell5 Return to Shore 81570; the DBC aura chain enforces 1-2-3. The order is the
// dossier's (1 load, 2 lock, 3 fire: comment 2010-11-26 reply on the static Ol' Blasty, which S2's F1-47a gives the same bar);
// button 5 is sourced (2010-11-25 reply). Leaving it ends the ride.
struct npc_portable_ol_blasty : public VehicleAI
{
    npc_portable_ol_blasty(Creature* creature) : VehicleAI(creature) { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (apply || passenger->GetTypeId() != TYPEID_PLAYER)
            return;

        if (Unit* base = me->GetVehicleBase())
            if (Creature* boat = base->ToCreature())
                if (boat->GetEntry() == NPC_BLOODSAIL_ATTACK_BOAT && boat->IsAIEnabled)
                    boat->AI()->DoAction(ACTION_DRIVEBY_PLAYER_LEFT);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }
};

static Creature* FindAttackBoatOf(Player* player)
{
    std::list<Creature*> boats;
    player->GetCreatureListWithEntryInGrid(boats, NPC_BLOODSAIL_ATTACK_BOAT, 1500.0f);
    for (Creature* boat : boats)
        if (boat->IsAlive() && !boat->IsDestroyedObject() && boat->IsSummon() && boat->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
            return boat;
    return nullptr;
}

// 81537 - Bloodsail Attack Boat (cast by the player from the Bloodsail Oarsman's gossip, menu 11748 options 0 and 1: SmartAI)
// The summon effect would make the player ride the boat's first free seat, but both seats hold the accessories, and a third
// ride aura on a full vehicle removes the others (Aura::CanStackWith CONTROL_VEHICLE + Unit::_RemoveNoStackAurasDueToAura): the
// cannon would be thrown off. The boat is summoned here instead, as the spell would (SummonProperties 161, the DB spot), and the
// player is seated in the cannon (seat 0 of 43595).
class spell_drive_by_piracy_attack_boat : public SpellScript
{
    PrepareSpellScript(spell_drive_by_piracy_attack_boat);

    SpellCastResult CheckCast()
    {
        Player* player = GetCaster()->ToPlayer();
        if (!player || player->GetSession()->IsBot())
            return SPELL_FAILED_DONT_REPORT;
        if (!player->IsAlive() || player->GetQuestStatus(QUEST_DRIVE_BY_PIRACY) != QUEST_STATUS_INCOMPLETE)
            return SPELL_FAILED_DONT_REPORT;
        if (player->GetVehicle() || player->IsInFlight())
            return SPELL_FAILED_DONT_REPORT;
        if (player->IsInCombat())
            return SPELL_FAILED_AFFECTING_COMBAT;
        if (FindAttackBoatOf(player))
            return SPELL_FAILED_DONT_REPORT;
        return SPELL_CAST_OK;
    }

    void HandleSummon(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);

        Player* player = GetCaster()->ToPlayer();
        if (!player)
            return;

        Position pos = DriveByNodePos(0);
        if (WorldLocation const* dest = GetHitDest())
            pos.Relocate(dest->GetPositionX(), dest->GetPositionY(), dest->GetPositionZ());
        Position const next = DriveByNodePos(DriveByForward[0]);
        pos.SetOrientation(pos.GetAngle(&next));

        SummonPropertiesEntry const* properties = sSummonPropertiesStore.LookupEntry(SUMMON_PROPERTIES_ATTACK_BOAT);
        TempSummon* boat = player->GetMap()->SummonCreature(NPC_BLOODSAIL_ATTACK_BOAT, pos, properties, Seconds(BOAT_SUMMON_DURATION), player, GetSpellInfo()->Id);
        if (!boat || !boat->GetVehicleKit())
        {
            TC_LOG_ERROR("scripts", "spell_drive_by_piracy_attack_boat: could not summon the Bloodsail Attack Boat for %s", player->GetName().c_str());
            if (boat)
                boat->DespawnOrUnsummon();
            return;
        }

        // The accessories are installed from vehicle_template_accessory when the boat is added to the map; install any that
        // did not take
        Vehicle* kit = boat->GetVehicleKit();
        if (!kit->GetPassenger(BOAT_SEAT_OARSMAN))
            kit->InstallAccessory(NPC_BLOODSAIL_OARSMAN_RIDER, BOAT_SEAT_OARSMAN, true, TEMPSUMMON_MANUAL_DESPAWN, 0);
        if (!kit->GetPassenger(BOAT_SEAT_CANNON))
            kit->InstallAccessory(NPC_PORTABLE_OL_BLASTY, BOAT_SEAT_CANNON, true, TEMPSUMMON_MANUAL_DESPAWN, 0);

        Unit* cannon = kit->GetPassenger(BOAT_SEAT_CANNON);
        if (!cannon || cannon->GetEntry() != NPC_PORTABLE_OL_BLASTY)
        {
            TC_LOG_ERROR("scripts", "spell_drive_by_piracy_attack_boat: the boat of %s has no cannon", player->GetName().c_str());
            boat->DespawnOrUnsummon();
            return;
        }

        // The ride aura's amount is the seat + 1 (AuraEffect::HandleAuraControlVehicle); boarding dismounts him
        player->CastCustomSpell(SPELL_RIDE_VEHICLE_HARDCODED, SPELLVALUE_BASE_POINT0, CANNON_SEAT_PLAYER + 1, cannon, true);
        if (player->GetVehicleBase() != cannon)
        {
            TC_LOG_ERROR("scripts", "spell_drive_by_piracy_attack_boat: %s could not be seated in the cannon", player->GetName().c_str());
            boat->DespawnOrUnsummon();
        }
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_drive_by_piracy_attack_boat::CheckCast);
        OnEffectHit += SpellEffectFn(spell_drive_by_piracy_attack_boat::HandleSummon, EFFECT_0, SPELL_EFFECT_SUMMON);
    }
};

// 81540 - Fire! Effect (the portable cannon's shell: 4749 damage and a knock-back round its point of impact)
// The cannon is charmed by its rider, so a worker it kills is the rider's kill (Unit::Kill -> KillRewarder). Alone he is credited
// at any distance; in a group every member, the killer included, only within the group reward distance (KillRewarder::
// RewardGroup -> Player::IsAtGroupRewardDistance, 74 yd), and the rigs' upper decks are farther than that from any spot on the
// water. A worker this shell killed is credited here to the rider exactly when KillRewarder left him out: grouped and out of that
// distance. Never both, so nothing counts twice. (Players in a group with bots: the user's usual play.)
class spell_drive_by_piracy_fire_effect : public SpellScript
{
    PrepareSpellScript(spell_drive_by_piracy_fire_effect);

    void HandleAfterHit()
    {
        Unit* target = GetHitUnit();
        Unit* caster = GetCaster();
        if (!target || !caster || target->IsAlive() || target->GetEntry() != NPC_VENTURE_CO_OIL_WORKER)
            return;

        Player* rider = caster->GetCharmerOrOwnerPlayerOrPlayerItself();
        if (!rider || !rider->GetGroup() || rider->IsAtGroupRewardDistance(target))
            return;

        if (rider->GetQuestStatus(QUEST_DRIVE_BY_PIRACY) == QUEST_STATUS_INCOMPLETE)
            rider->KilledMonsterCredit(NPC_VENTURE_CO_OIL_WORKER, target->GetGUID());
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_drive_by_piracy_fire_effect::HandleAfterHit);
    }
};

// 81570 - Return to Shore (button 5 of the cannon; DUMMY with an unimplemented target type 105, so the cast itself is the cue)
class spell_drive_by_piracy_return_to_shore : public SpellScript
{
    PrepareSpellScript(spell_drive_by_piracy_return_to_shore);

    void HandleCast()
    {
        // The cannon casts it (the controlled vehicle); walk up to the boat whoever the caster is
        Unit* unit = GetCaster();
        for (uint8 i = 0; i < 3 && unit && unit->GetEntry() != NPC_BLOODSAIL_ATTACK_BOAT; ++i)
            unit = unit->GetVehicleBase();

        if (unit && unit->GetTypeId() == TYPEID_UNIT && unit->GetEntry() == NPC_BLOODSAIL_ATTACK_BOAT && unit->ToCreature()->IsAIEnabled)
            unit->ToCreature()->AI()->DoAction(ACTION_DRIVEBY_RETURN);
    }

    void Register() override
    {
        OnCast += SpellCastFn(spell_drive_by_piracy_return_to_shore::HandleCast);
    }
};

void AddSC_cape_of_stranglethorn()
{
    RegisterGameObjectAI(go_swabbies_mop);
    new spell_script<spell_swabbing_duty_mop>("spell_swabbing_duty_mop");
    new creature_script<npc_swabbing_duty_controller>("npc_swabbing_duty_controller");
    new creature_script<npc_swabbing_duty_stain>("npc_swabbing_duty_stain");
    new spell_script<spell_swabbing_duty_mop_stain>("spell_swabbing_duty_mop_stain");
    new creature_script<npc_dead_eye_mcgumm>("npc_dead_eye_mcgumm");
    new creature_script<npc_bloodsail_attack_boat>("npc_bloodsail_attack_boat");
    new creature_script<npc_portable_ol_blasty>("npc_portable_ol_blasty");
    new spell_script<spell_drive_by_piracy_attack_boat>("spell_drive_by_piracy_attack_boat");
    new spell_script<spell_drive_by_piracy_fire_effect>("spell_drive_by_piracy_fire_effect");
    new spell_script<spell_drive_by_piracy_return_to_shore>("spell_drive_by_piracy_return_to_shore");
}

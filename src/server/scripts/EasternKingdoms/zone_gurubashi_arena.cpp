/*
 * The Cape of Stranglethorn: the Gurubashi Arena challenger
 *  - Gurubashi Challenge: Free-For-All Arena Combat 26451 and its daily Gurubashi Challenge 26452: the Gurubashi Challenge Flag
 *    (items 58860 / 60387 -> 80598 / 82594) brings a Gurubashi Arena Challenger 43110 into the Battle Ring
 *
 * Research: internal notes G.md (M3, event brief EB1), plan.md section S9. What is sourced and what is
 * ours is said at the script.
 */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "Player.h"
#include "ObjectAccessor.h"
#include "ObjectMgr.h"
#include "TemporarySummon.h"
#include "GameObject.h"
#include "SpellMgr.h"
#include "World.h"

enum GurubashiArena
{
    NPC_GURUBASHI_ARENA_CHALLENGER      = 43110,
    NPC_GURUBASHI_ARENA_CREDIT          = 43120,   // objective of 26451 / 26452 "Defeat Your Gurubashi Arena Challenger"

    SPELL_SET_SPELL_TEMPLATE            = 80603,   // "Gurubashi Challenge: Set Spell Template" (a dummy on self: retail's class pick)
    SPELL_GURUBASHI_CHALLENGE_FLAG      = 80614,   // summons the flag GO 204328 (type 16) for 180 s

    AREA_THE_GREAT_ARENA                = 2177,    // 80598 / 82594 AreaGroup 2670

    EVENT_CHALLENGER_CHECK              = 100,     // kit events are 1..CHALLENGER_KIT_MAX
};

enum ChallengerTarget : uint8
{
    KIT_SELF_ON_START,      // a buff, once when the fight begins
    KIT_VICTIM,             // on the victim in the spell's range
    KIT_VICTIM_MELEE,       // only with the victim within melee reach (strikes, point-blank novas)
    KIT_VICTIM_FAR,         // only with the victim more than 8 yd away (Charge, Chains of Ice)
};

struct ChallengerSpell
{
    uint32 spellId;
    ChallengerTarget target;
    uint32 firstMin, firstMax;      // ms after the fight begins
    uint32 repeatMin, repeatMax;    // ms
};

struct ChallengerKit
{
    char const* name;
    bool ranged;                    // keeps 20 yd away and casts
    uint32 mainHand, offHand, ranged_;
    std::vector<ChallengerSpell> spells;
};

// Class kits: the spells of Wowhead's ability list for 43110, grouped by class by their id block (G.md EB1). Every damage spell
// either scales with the challenger's level (SPELL_ATTR0_LEVEL_DAMAGE_CALCULATION: SpellEffectInfo::CalcValue) or deals weapon
// damage (which follows the level through the base stats); no rogue spells are listed. Ours: which spells of each list, the
// timers, the weapons (virtual items), the 20 yd of the casters. Heals are left out: their DBC values do not scale with level;
// so are the area spells (Thunderclap, Divine Storm, Consecration, Psychic Scream, Chain Lightning, Frost Nova), which would hit
// whoever else stands near the owner in the ring.
static std::vector<ChallengerKit> const ChallengerKits =
{
    { "warrior", false, 12784, 0, 0, {
        { 32064, KIT_SELF_ON_START,  0,    0,    0,     0     },   // Battle Shout
        { 22120, KIT_VICTIM_FAR,     500,  1000, 15000, 15000 },   // Charge
        { 11977, KIT_VICTIM_MELEE,   2000, 3000, 15000, 18000 },   // Rend
        { 57846, KIT_VICTIM_MELEE,   3000, 4000, 5000,  7000  },   // Heroic Strike
        { 32736, KIT_VICTIM_MELEE,   5000, 6000, 6000,  9000  },   // Mortal Strike
        { 9080,  KIT_VICTIM_MELEE,   8000, 9000, 12000, 16000 },   // Hamstring
    } },
    { "paladin", false, 2243, 1201, 0, {
        { 79976, KIT_SELF_ON_START,  0,    0,    0,     0     },   // Retribution Aura
        { 79962, KIT_SELF_ON_START,  0,    0,    0,     0     },   // Seal of Righteousness
        { 79961, KIT_VICTIM,         3000, 4000, 8000,  11000 },   // Holy Shock
        { 79964, KIT_VICTIM,         6000, 8000, 10000, 14000 },   // Exorcism
        { 79971, KIT_VICTIM,         12000, 14000, 15000, 20000 }, // Hammer of Wrath
    } },
    { "hunter", true, 57020, 0, 58801, {
        { 80016, KIT_VICTIM,         0,    500,  30000, 30000 },   // Hunter's Mark
        { 80009, KIT_VICTIM,         1000, 1500, 15000, 18000 },   // Serpent Sting
        { 6660,  KIT_VICTIM,         2000, 2500, 2500,  3500  },   // Shoot
        { 80015, KIT_VICTIM,         3000, 4000, 5000,  7000  },   // Steady Shot
        { 79721, KIT_VICTIM,         6000, 7000, 9000,  12000 },   // Explosive Shot
    } },
    { "priest", true, 22801, 0, 0, {
        { 48168, KIT_SELF_ON_START,  0,    0,    0,     0     },   // Inner Fire
        { 16592, KIT_SELF_ON_START,  0,    0,    0,     0     },   // Shadowform
        { 11974, KIT_SELF_ON_START,  0,    0,    0,     0     },   // Power Word: Shield
        { 11639, KIT_VICTIM,         1000, 1500, 15000, 18000 },   // Shadow Word: Pain
        { 13860, KIT_VICTIM,         3000, 4000, 8000,  10000 },   // Mind Blast
        { 16568, KIT_VICTIM,         5000, 6000, 6000,  9000  },   // Mind Flay
    } },
    { "shaman", true, 2695, 1201, 0, {
        { 19514, KIT_SELF_ON_START,  0,    0,    0,     0     },   // Lightning Shield
        { 79890, KIT_VICTIM,         1000, 1500, 12000, 15000 },   // Flame Shock
        { 79884, KIT_VICTIM,         2000, 3000, 3500,  4500  },   // Lightning Bolt
        { 79886, KIT_VICTIM,         6000, 7000, 9000,  12000 },   // Lava Burst
        { 79925, KIT_VICTIM,         10000, 11000, 12000, 16000 }, // Frost Shock
    } },
    { "mage", true, 2132, 0, 0, {
        { 79849, KIT_SELF_ON_START,  0,    0,    0,     0     },   // Molten Armor
        { 79854, KIT_VICTIM,         1000, 1500, 3500,  4500  },   // Fireball
        { 79855, KIT_VICTIM,         4000, 5000, 8000,  10000 },   // Fire Blast
        { 79858, KIT_VICTIM,         7000, 8000, 9000,  12000 },   // Frostbolt
    } },
    { "warlock", true, 1405, 0, 0, {
        { 79934, KIT_SELF_ON_START,  0,    0,    0,     0     },   // Demon Armor
        { 79956, KIT_VICTIM,         500,  1000, 30000, 30000 },   // Curse of the Elements
        { 79930, KIT_VICTIM,         1500, 2000, 15000, 18000 },   // Corruption
        { 79937, KIT_VICTIM,         3000, 4000, 15000, 18000 },   // Immolate
        { 79932, KIT_VICTIM,         5000, 6000, 3500,  4500  },   // Shadow Bolt
        { 79938, KIT_VICTIM,         7000, 8000, 6000,  9000  },   // Incinerate
        { 79939, KIT_VICTIM,         12000, 14000, 15000, 20000 }, // Chaos Bolt
    } },
    { "druid", true, 5276, 0, 0, {
        { 79833, KIT_SELF_ON_START,  0,    0,    0,     0     },   // Mark of the Wild
        { 15798, KIT_VICTIM,         1000, 1500, 12000, 15000 },   // Moonfire
        { 9739,  KIT_VICTIM,         2000, 3000, 3000,  4000  },   // Wrath
        { 78907, KIT_VICTIM,         6000, 7000, 8000,  11000 },   // Starfire
        { 33844, KIT_VICTIM,         10000, 12000, 20000, 25000 }, // Entangling Roots
    } },
    { "death knight", false, 2025, 0, 0, {
        { 79891, KIT_SELF_ON_START,  0,    0,    0,     0     },   // Horn of Winter
        { 79897, KIT_VICTIM,         1000, 1500, 12000, 15000 },   // Icy Touch
        { 79902, KIT_VICTIM_MELEE,   2000, 3000, 12000, 15000 },   // Plague Strike
        { 79899, KIT_VICTIM_FAR,     3000, 4000, 12000, 15000 },   // Chains of Ice
        { 79885, KIT_VICTIM_MELEE,   4000, 5000, 5000,  7000  },   // Heart Strike
        { 79895, KIT_VICTIM_MELEE,   6000, 7000, 6000,  8000  },   // Frost Strike
        { 79903, KIT_VICTIM,         8000, 9000, 10000, 14000 },   // Death Coil
    } },
};

// The challengers' looks: the dressed player-race displays 23661-23678 (CreatureDisplayInfoExtra races 1-11, both sexes); 23672 is
// the sniffed static copy 43117, 23661 the other sniffed challenger entry 43118, the rest of the block unused - the set the retail
// script drew from [inferred from the id block]. "Random class, race and old gear" (comments 2011-04-13 [+17], 2011-09-15 [+11])
static uint32 const ChallengerDisplays[] =
{
    23661, 23662, 23663, 23664, 23665, 23666, 23667, 23668, 23669,
    23670, 23671, 23672, 23673, 23674, 23675, 23676, 23677, 23678,
};

static float  const ChallengerLeash = 60.0f;   // the owner's distance from where the challenger appeared (the ring and its stands)
static float  const ChallengerCasterRange = 20.0f;
static float  const ChallengerOldFlagSearch = 200.0f;

/*######
## 43110 Gurubashi Arena Challenger (summoned by 80598 / 82594 from the Gurubashi Challenge Flag, SummonProperties 64: wild, the
## summoner is the player, 300 s)
## What the player sees (sources: comments 2010-11-23 [+22], 2011-01-22 [+17], 2011-04-13 [+17] "random class, race and old gear",
## 2011-09-15 [+11], 2010-12-10 [+5] "same level", 2011-01-12 [+1] ~75K health at 85, 2010-12-31 [+32] "If the guy ganking you uses
## a multi-target attack that kills the NPC" the quest completes, 2011-05-22 [+21] the 3 min flag; DBC 80614): he plants his flag in
## the Battle Ring (80614, GO 204328) and a challenger of his own level appears in front of him, looking like a player of a random
## race, fighting with a random class's spells and weapons; whoever kills it, the flag's owner gets "Defeat Your Gurubashi Arena
## Challenger". The ring stays free-for-all: anyone may attack it, and it fights whoever holds its attention.
## Level and stats: the player's level, health / mana / damage / armor from creature_classlevelstats as Creature::SelectLevel
## computes them for 43110 (unit_class 2, expansion 3): 77490 health at 85 (the sourced ~75K).
## Ours: the kits (ChallengerKits), the 20 yd of the casters, the end when the owner dies, logs out, goes more than 60 yd from where
## it appeared or plants a new flag (that challenger and flag go); it waits out a feign death or stealth; no credit for his group.
######*/
struct npc_gurubashi_arena_challenger : public ScriptedAI
{
    npc_gurubashi_arena_challenger(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner ? summoner->ToPlayer() : nullptr;
        if (!player)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _ownerGUID = player->GetGUID();
        _arenaSpot = me->GetPosition();

        // A new flag replaces the owner's earlier challenger (the flag's cooldown, 3 min, is shorter than a challenger's 5 min)
        std::list<Creature*> others;
        me->GetCreatureListWithEntryInGrid(others, NPC_GURUBASHI_ARENA_CHALLENGER, ChallengerOldFlagSearch);
        for (Creature* other : others)
            if (other != me && other->IsSummon() && other->ToTempSummon()->GetSummonerGUID() == _ownerGUID)
                other->DespawnOrUnsummon();

        player->RemoveGameObject(SPELL_GURUBASHI_CHALLENGE_FLAG, true);
        player->CastSpell(player, SPELL_GURUBASHI_CHALLENGE_FLAG, true);

        ScaleToLevel(player->GetLevel());

        _kit = urand(0, ChallengerKits.size() - 1);
        ChallengerKit const& kit = ChallengerKits[_kit];
        me->SetDisplayId(ChallengerDisplays[urand(0, std::size(ChallengerDisplays) - 1)]);
        me->SetUInt32Value(UNIT_FIELD_VIRTUAL_ITEM_ID + 0, kit.mainHand);
        me->SetUInt32Value(UNIT_FIELD_VIRTUAL_ITEM_ID + 1, kit.offHand);
        me->SetUInt32Value(UNIT_FIELD_VIRTUAL_ITEM_ID + 2, kit.ranged_);
        me->SetSheath(kit.ranged_ ? SHEATH_STATE_RANGED : SHEATH_STATE_MELEE);
        me->CastSpell(me, SPELL_SET_SPELL_TEMPLATE, true);

        TC_LOG_DEBUG("scripts", "npc_gurubashi_arena_challenger: level %u %s for %s", uint32(me->GetLevel()), kit.name, player->GetName().c_str());

        _events.ScheduleEvent(EVENT_CHALLENGER_CHECK, 1s);
        AttackStart(player);
        if (!_engaged)
            EnterCombat(player);
    }

    void AttackStart(Unit* who) override
    {
        if (!who)
            return;

        if (ChallengerKits[_kit].ranged)
            AttackStartCaster(who, ChallengerCasterRange);
        else
            ScriptedAI::AttackStart(who);
    }

    // It fights its owner and whoever attacks it, and does not open on other players passing through the ring
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void EnterCombat(Unit* /*victim*/) override
    {
        if (_engaged)
            return;
        _engaged = true;

        ChallengerKit const& kit = ChallengerKits[_kit];
        for (size_t i = 0; i < kit.spells.size(); ++i)
        {
            ChallengerSpell const& spell = kit.spells[i];
            if (spell.target == KIT_SELF_ON_START)
                me->CastSpell(me, spell.spellId, TRIGGERED_FULL_MASK);
            else
                _events.ScheduleEvent(uint32(i + 1), Milliseconds(urand(spell.firstMin, std::max(spell.firstMin, spell.firstMax))));
        }
    }

    // Lost its target (the owner feigns death, vanishes, steps out of reach): it waits where it is, without going home or healing,
    // and goes for him again as soon as he can be attacked (Check); it leaves only when he does (comment 2011-01-12 reply: a feign
    // death did not end it)
    void EnterEvadeMode(EvadeReason /*why*/) override
    {
        Player* owner = GetOwner();
        if (!owner || !InReach(owner))
        {
            End();
            return;
        }

        me->GetThreatManager().ClearAllThreat();
        me->CombatStop(true);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
    }

    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset();

        // Whoever killed it, the flag's owner (in the world and on this map) is credited
        if (Player* owner = GetOwner())
        {
            owner->KilledMonsterCredit(NPC_GURUBASHI_ARENA_CREDIT);
            owner->RemoveGameObject(SPELL_GURUBASHI_CHALLENGE_FLAG, true);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (_ended)
            return;

        _events.Update(diff);

        bool const fighting = UpdateVictim();
        if (fighting && me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            if (eventId == EVENT_CHALLENGER_CHECK)
            {
                if (!Check())
                    return;
                continue;
            }

            // Out of combat for a moment (between an evade and the new attack): the kit waits
            if (!fighting)
            {
                _events.ScheduleEvent(eventId, 1s);
                continue;
            }

            ChallengerKit const& kit = ChallengerKits[_kit];
            if (eventId < 1 || eventId > kit.spells.size())
                continue;

            ChallengerSpell const& spell = kit.spells[eventId - 1];
            Unit* victim = me->GetVictim();
            uint32 retry = 1000;
            bool cast = false;
            if (victim)
            {
                float const dist = me->GetDistance(victim);
                switch (spell.target)
                {
                    case KIT_VICTIM:
                        cast = true;
                        break;
                    case KIT_VICTIM_MELEE:
                        cast = me->IsWithinMeleeRange(victim);
                        break;
                    case KIT_VICTIM_FAR:
                        cast = dist > 8.0f;
                        break;
                    default:
                        break;
                }
            }

            if (cast)
            {
                me->CastSpell(victim, spell.spellId, TRIGGERED_IGNORE_POWER_AND_REAGENT_COST);
                retry = urand(spell.repeatMin, std::max(spell.repeatMin, spell.repeatMax));
            }
            _events.ScheduleEvent(eventId, Milliseconds(retry));

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        if (fighting)
            DoMeleeAttackIfReady();
    }

private:
    Player* GetOwner() const
    {
        Player* owner = ObjectAccessor::GetPlayer(*me, _ownerGUID);
        if (!owner || !owner->IsInWorld() || owner->GetMapId() != me->GetMapId())
            return nullptr;
        return owner;
    }

    // Alive and near the ring: within 60 yd of where the challenger appeared, the stands included (comment 2010-11-26: "I fought on
    // the edge of the arena next to the quest giver"; Towhide stands in area 1741, not 2177)
    bool InReach(Player const* player) const
    {
        return player->IsAlive() && player->GetExactDist2d(_arenaSpot.GetPositionX(), _arenaSpot.GetPositionY()) <= ChallengerLeash;
    }

    // Once a second: the owner gone (logout, another map), dead or away from the ring ends the challenge; idle and he can be
    // attacked again (out of feign death or stealth): back at him
    bool Check()
    {
        Player* owner = GetOwner();
        if (!owner || !InReach(owner))
        {
            End();
            return false;
        }

        if (!me->GetVictim() && me->IsValidAttackTarget(owner) && me->CanSeeOrDetect(owner)
            && !owner->HasFlag(UNIT_FIELD_FLAGS_2, UNIT_FLAG2_FEIGN_DEATH))
            AttackStart(owner);

        _events.ScheduleEvent(EVENT_CHALLENGER_CHECK, 1s);
        return true;
    }

    void End()
    {
        if (_ended)
            return;
        _ended = true;
        _events.Reset();

        if (Player* owner = GetOwner())
            owner->RemoveGameObject(SPELL_GURUBASHI_CHALLENGE_FLAG, true);

        me->DespawnOrUnsummon();
    }

    // The health / damage column Creature::SelectLevel reads for 43110 at a level: cinfo->expansion (3), or the level's own column
    // where that one has no health (as AutoBalance::ExpansionColumnForLevel)
    static uint32 ColumnFor(CreatureTemplate const* cinfo, CreatureBaseStats const* stats, uint8 level)
    {
        uint32 column = cinfo->expansion;
        if (column >= MAX_CREATURE_BASE_HP || stats->BaseHealth[column] <= 1)
            column = level > 86 ? EXPANSION_MISTS_OF_PANDARIA : level > 81 ? EXPANSION_CATACLYSM : level > 71 ? EXPANSION_WRATH_OF_THE_LICH_KING : EXPANSION_CLASSIC;
        return column;
    }

    // Creature::SelectLevel for another level (43110's template is level 85): base stats, health rate, armor; mana for unit_class 2.
    // Two holes of the core's rule are smoothed (ours): at 80 the column jumps from the WotLK one (79: 12175 health) to the
    // Cataclysm one (30951), so 80-84 take health and damage on a straight line from level 79 to level 85; above 85 column 3 has
    // no damage and no attack power, so 86-90 hit as at 85 (their health is column 3's own). Creature::SelectLevel has the same
    // 86+ hole for every expansion-3 creature (core lead, not fixed here).
    void ScaleToLevel(uint8 level)
    {
        CreatureTemplate const* cinfo = me->GetCreatureTemplate();
        CreatureBaseStats const* stats = sObjectMgr->GetCreatureBaseStats(level, cinfo->unit_class);
        if (!stats)
            return;

        uint32 const column = ColumnFor(cinfo, stats, level);
        float healthBase = float(stats->BaseHealth[column]);
        float baseDamage = column < MAX_CREATURE_BASE_DAMAGE ? stats->BaseDamage[column] : 0.0f;
        float attackPower = stats->AttackPower;
        float rangedAttackPower = stats->RangedAttackPower;

        CreatureBaseStats const* at79 = sObjectMgr->GetCreatureBaseStats(79, cinfo->unit_class);
        CreatureBaseStats const* at85 = sObjectMgr->GetCreatureBaseStats(85, cinfo->unit_class);
        if (at79 && at85)
        {
            uint32 const c79 = ColumnFor(cinfo, at79, 79), c85 = ColumnFor(cinfo, at85, 85);
            if (level >= 80 && level <= 84)
            {
                float const f = float(level - 79) / 6.0f;
                healthBase = at79->BaseHealth[c79] + (float(at85->BaseHealth[c85]) - float(at79->BaseHealth[c79])) * f;
                baseDamage = at79->BaseDamage[c79] + (at85->BaseDamage[c85] - at79->BaseDamage[c79]) * f;
                attackPower = at79->AttackPower + (at85->AttackPower - at79->AttackPower) * f;
                rangedAttackPower = at79->RangedAttackPower + (at85->RangedAttackPower - at79->RangedAttackPower) * f;
            }
            else if (level > 85)
            {
                baseDamage = at85->BaseDamage[c85];
                attackPower = at85->AttackPower;
                rangedAttackPower = at85->RangedAttackPower;
            }
        }

        me->SetLevel(level);

        uint32 const health = std::max<uint32>(1, uint32(std::ceil(healthBase * cinfo->ModHealth * sWorld->getRate(RATE_CREATURE_NORMAL_HP))));
        me->SetCreateHealth(health);
        me->SetMaxHealth(health);
        me->SetHealth(health);
        me->SetModifierValue(UNIT_MOD_HEALTH, BASE_VALUE, float(health));

        uint32 const mana = stats->GenerateMana(cinfo);
        me->SetCreateMana(mana);
        me->SetMaxPower(POWER_MANA, mana);
        me->SetPower(POWER_MANA, mana);
        me->SetModifierValue(UNIT_MOD_MANA, BASE_VALUE, float(mana));

        for (WeaponAttackType attack : { BASE_ATTACK, OFF_ATTACK, RANGED_ATTACK })
        {
            me->SetBaseWeaponDamage(attack, MINDAMAGE, baseDamage);
            me->SetBaseWeaponDamage(attack, MAXDAMAGE, baseDamage * 1.5f);
        }
        me->SetModifierValue(UNIT_MOD_ATTACK_POWER, BASE_VALUE, attackPower);
        me->SetModifierValue(UNIT_MOD_ATTACK_POWER_RANGED, BASE_VALUE, rangedAttackPower);
        me->SetModifierValue(UNIT_MOD_ARMOR, BASE_VALUE, float(stats->GenerateArmor(cinfo)));

        me->UpdateAllStats();
        me->SetHealth(me->GetMaxHealth());
    }

    EventMap _events;
    ObjectGuid _ownerGUID;
    size_t _kit = 0;
    Position _arenaSpot;
    bool _engaged = false;
    bool _ended = false;
};

void AddSC_gurubashi_arena()
{
    new creature_script<npc_gurubashi_arena_challenger>("npc_gurubashi_arena_challenger");
}

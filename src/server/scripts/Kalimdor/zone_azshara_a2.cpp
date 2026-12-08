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

/* Azshara: Lake Mennar, the southern coast and the Northern Rocketway drakes
 *
 * Survey the Lakeshore (14202)   the Goblin Surveyor leaves when Escorting a Surveyor goes;
 *                                a marker credits the players whose surveyor surveyed it
 * Mortar the Point (14258)       the Artillery Signals of its reward call a mortar barrage down on the Storm Cliffs
 * Ice Cold (14261)               the Cryomatic 16 freezes a Sable Drake, which falls and shatters
 *
 * The rest of Azshara's scripts are in zone_azshara.cpp and the other zone_azshara_*.cpp files.
 */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "Player.h"
#include "ObjectAccessor.h"
#include "TemporarySummon.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "SmartAI.h"

namespace
{
    enum AzsharaA2
    {
        NPC_GOBLIN_SURVEYOR             = 35485,
        NPC_SABLE_DRAKE                 = 36640,

        QUEST_ICE_COLD                  = 14261,
        OBJECTIVE_ICE_COLD_DRAKES       = 266063,   // quest_objective.id: 8 Sable Drakes

        SPELL_MORTAR_MISSILE            = 67916,
        SPELL_CRYOMATIC_FROZEN          = 69202,
        SPELL_FROST_EXPLOSION           = 69252,

        MORTAR_BARRAGE_LENGTH           = 25 * IN_MILLISECONDS,
    };
}

// 67570 - Escorting a Surveyor (Survey the Lakeshore 14202)
// The beacon's Summon Goblin Surveyor 67569 makes a one hour guardian and the surveyor's SmartAI has the player put this aura
// on himself. Nothing tied the two together: the surveyor stayed with the player after the quest was handed in or abandoned.
// spell_area rows now strip the aura when 14202 leaves the log, its own AreaGroup strips it outside Lake Mennar and the
// Rocketway Exchange, and when it goes for any reason but the player's death (which unsummons guardians by itself) the
// surveyor goes with it. A dead surveyor is left to its own corpse timer: his death is what removed the aura (SmartAI).
class spell_azshara_escorting_a_surveyor : public AuraScript
{
    PrepareAuraScript(spell_azshara_escorting_a_surveyor);

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode() == AURA_REMOVE_BY_DEATH)
            return;

        // map-wide: the player's own list of minions, not a search around him
        std::list<Creature*> surveyors;
        GetTarget()->GetAllMinionsByEntry(surveyors, NPC_GOBLIN_SURVEYOR);
        for (Creature* surveyor : surveyors)
            if (surveyor->IsAlive() && !surveyor->IsDestroyedObject())
                surveyor->DespawnOrUnsummon();
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_escorting_a_surveyor::AfterRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

// 35761 - Mortar Barrage (Artillery Signal 49042, the reward of Mortar the Point 14258)
// Target Mortar Barrage 67923 lands Summon Mortar bunny 67914 on the chosen ground and marks it for 25 s. The bunny throws
// Mortar Missile 67916 (a shell at a random spot within 5 yd, whose impact is Mortar Damage 67928) for as long as the mark
// lasts. The shells are cast with the caller as their original caster: the damage, the threat and the kills are his
// (Spell::DoAllEffectOnTarget), where a bunny's own damage would have denied him the kill credit of every naga it wore down.
struct npc_azshara_mortar_barrage : public ScriptedAI
{
    npc_azshara_mortar_barrage(Creature* creature) : ScriptedAI(creature) { }

    void InitializeAI() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void IsSummonedBy(Unit* summoner) override
    {
        _callerGUID = summoner->GetGUID();
        _shellTimer = 500;
        _elapsed = 0;
        _firing = true;
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode(EvadeReason /*why*/) override { }

    void UpdateAI(uint32 diff) override
    {
        if (!_firing)
            return;

        _elapsed += diff;
        if (_elapsed >= MORTAR_BARRAGE_LENGTH)
        {
            _firing = false;
            me->DespawnOrUnsummon(3 * IN_MILLISECONDS); // the last shell is still in the air
            return;
        }

        if (_shellTimer > diff)
        {
            _shellTimer -= diff;
            return;
        }

        _shellTimer = urand(1500, 2500);
        me->CastSpell(me, SPELL_MORTAR_MISSILE, true, nullptr, nullptr, _callerGUID);
    }

private:
    ObjectGuid _callerGUID;
    uint32 _shellTimer = 0;
    uint32 _elapsed = 0;
    bool _firing = false;
};

// 69202 - Cryomatic 16 Freeze Lens (the 10 s freeze on the drake; its base points name Frost Explosion 69252)
// The frozen drake is stunned and drops out of the sky (the fall is an effect movement, so Creature::UpdateMovementFlags
// leaves its flags alone meanwhile). When the freeze runs out it shatters, if a player who froze it is still on the map;
// if none is, it thaws and flies home. A drake killed by hand while frozen just dies.
// A frozen drake does not evade. The Cryomatic reaches 80 yd, the leash (Creature::CanCreatureAttack) is 60 yd from where
// the drake was when the beam began, widened only while the player's 15 s combat timer runs, and nothing in a freeze
// renews that timer: a drake frozen from beyond 60 yd lost its only target 7 s into the freeze, and the evade stripped
// the aura. Its SmartAI's evade is switched off for as long as the aura lasts. The stun is the script's own (the aura is
// a dummy), so another stun running out on the drake (Unit::SetControlled looks for MOD_STUN auras only) would have set
// it free: the aura's update puts the stun back.
// The aura does not stack across casters (Aura::CanStackWith), so a drake is frozen once: a second player who finishes
// his own beam on a frozen drake is added to its list of freezers instead (spell_azshara_cryomatic_freeze_lens). The
// freeze taps an untapped drake for the first freezer. At the shatter the first freezer on the map deals the kill, and
// every freezer whose objective the core's kill reward did not raise (another group, beyond the group reward distance,
// dead in a group, or a passer-by had tapped the drake first) gets the objective credit; experience and loot stay with
// the core's tap and group rules.
class spell_azshara_cryomatic_frozen : public AuraScript
{
    PrepareAuraScript(spell_azshara_cryomatic_frozen);

public:
    void AddFreezer(ObjectGuid guid)
    {
        if (std::find(_freezers.begin(), _freezers.end(), guid) == _freezers.end())
            _freezers.push_back(guid);
    }

private:
    void OnApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Creature* drake = GetTarget()->ToCreature();
        if (!drake)
            return;

        AddFreezer(GetCasterGUID());

        if (Unit* caster = GetCaster())
        {
            if (!drake->HasLootRecipient())
            {
                drake->SetLootRecipient(caster);
                _tapped = true;
            }
        }

        HoldEvade(drake, true);
        drake->SetControlled(true, UNIT_STATE_STUNNED);
        drake->GetMotionMaster()->MoveFall();
    }

    void OnUpdate(uint32 /*diff*/)
    {
        Unit* drake = GetUnitOwner();
        if (drake && drake->IsAlive() && !drake->HasUnitState(UNIT_STATE_STUNNED))
            drake->SetControlled(true, UNIT_STATE_STUNNED);
    }

    void AfterRemove(AuraEffect const* aurEff, AuraEffectHandleModes /*mode*/)
    {
        Creature* drake = GetTarget()->ToCreature();
        if (!drake)
            return;

        HoldEvade(drake, false);
        drake->SetControlled(false, UNIT_STATE_STUNNED);

        if (!drake->IsAlive())
            return;

        // a dispel or the like: the drake fights on, or evades by itself now that it may again
        if (GetTargetApplication()->GetRemoveMode() != AURA_REMOVE_BY_EXPIRE)
        {
            ReleaseTap(drake);
            return;
        }

        std::vector<std::pair<Player*, uint32>> freezers;
        for (ObjectGuid const& guid : _freezers)
            if (Player* player = ObjectAccessor::GetPlayer(*drake, guid))
                freezers.emplace_back(player, player->GetQuestObjectiveCounter(OBJECTIVE_ICE_COLD_DRAKES));

        if (freezers.empty())
        {
            // nobody left to shatter it for: it thaws and returns to where it flew or sat (still in combat: its AI finds
            // nobody to fight on its next update and evades, which it may again)
            ReleaseTap(drake);
            if (!drake->GetVictim() && !drake->IsInCombat())
                drake->GetMotionMaster()->MoveTargetedHome();
            return;
        }

        drake->CastSpell(drake, SPELL_FROST_EXPLOSION, true, nullptr, aurEff, freezers.front().first->GetGUID());

        if (drake->IsAlive())
            return;

        for (auto const& freezer : freezers)
        {
            Player* player = freezer.first;
            if (player->GetQuestStatus(QUEST_ICE_COLD) == QUEST_STATUS_INCOMPLETE && player->GetQuestObjectiveCounter(OBJECTIVE_ICE_COLD_DRAKES) == freezer.second)
                player->KilledMonsterCredit(NPC_SABLE_DRAKE, drake->GetGUID());
        }
    }

    static void HoldEvade(Creature* drake, bool hold)
    {
        if (SmartAI* ai = dynamic_cast<SmartAI*>(drake->AI()))
            ai->SetEvadeDisabled(hold);
    }

    void ReleaseTap(Creature* drake)
    {
        if (_tapped && !drake->IsInCombat())
            drake->SetLootRecipient(nullptr);
        _tapped = false;
    }

    void Register() override
    {
        OnEffectApply += AuraEffectApplyFn(spell_azshara_cryomatic_frozen::OnApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        OnAuraUpdate += AuraUpdateFn(spell_azshara_cryomatic_frozen::OnUpdate);
        AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_cryomatic_frozen::AfterRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }

    std::vector<ObjectGuid> _freezers;
    bool _tapped = false;
};

// 69230 - Cryomatic 16 Freeze Lens (Ice Cold 14261; the 3 s channel of item 49596, the aura on the drake)
// Its one periodic tick comes at the end of the channel and triggers 69202 at TARGET_UNIT_CHANNEL_TARGET, cast by the
// player. By then Spell::SendChannelUpdate(0) has cleared his channel object (or he is no longer channelling at all), so the
// trigger found no target and the drake flew on. The freeze is applied directly instead. The tick is not relied on alone:
// a completed channel always ends in an expiry of this aura (an interrupted one removes it by cancel), so the expiry
// freezes the drake if the tick did not. A drake that is already frozen is not frozen again (that would replace the
// first player's freeze and restart its 10 s): the player joins its freezers.
class spell_azshara_cryomatic_freeze_lens : public AuraScript
{
    PrepareAuraScript(spell_azshara_cryomatic_freeze_lens);

    void Freeze()
    {
        Unit* caster = GetCaster();
        Unit* drake = GetTarget();
        if (!caster || !caster->IsAlive() || !drake->IsAlive() || !caster->IsInMap(drake))
            return;

        if (Aura* frozen = drake->GetAura(SPELL_CRYOMATIC_FROZEN))
        {
            if (spell_azshara_cryomatic_frozen* script = dynamic_cast<spell_azshara_cryomatic_frozen*>(frozen->GetScriptByName("spell_azshara_cryomatic_frozen")))
                script->AddFreezer(caster->GetGUID());
            return;
        }

        caster->AddAura(SPELL_CRYOMATIC_FROZEN, drake);
    }

    void HandlePeriodic(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();
        Freeze();
    }

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (GetTargetApplication()->GetRemoveMode() == AURA_REMOVE_BY_EXPIRE)
            Freeze();
    }

    void Register() override
    {
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_azshara_cryomatic_freeze_lens::HandlePeriodic, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_cryomatic_freeze_lens::AfterRemove, EFFECT_0, SPELL_AURA_PERIODIC_TRIGGER_SPELL, AURA_EFFECT_HANDLE_REAL);
    }
};

// 69252 - Frost Explosion (cast by the frozen drake on itself; original caster = a player who froze it)
// The drake shatters: it dies by the player's hand. Dealt as the player's damage rather than Unit::Kill, which rewards
// nobody for a creature no player has damaged (Creature::IsDamageEnoughForLootingAndReward) - a drake that was only frozen.
// Who gets the objective beyond the core's kill reward is settled by spell_azshara_cryomatic_frozen.
class spell_azshara_cryomatic_frost_explosion : public SpellScript
{
    PrepareSpellScript(spell_azshara_cryomatic_frost_explosion);

    void HandleDummy(SpellEffIndex /*effIndex*/)
    {
        Creature* drake = GetHitUnit() ? GetHitUnit()->ToCreature() : nullptr;
        Unit* originalCaster = GetOriginalCaster();
        Player* player = originalCaster ? originalCaster->ToPlayer() : nullptr;
        if (!drake || !player || !drake->IsAlive() || drake->GetEntry() != NPC_SABLE_DRAKE)
            return;

        player->DealDamage(drake, drake->GetHealth(), nullptr, DIRECT_DAMAGE, SPELL_SCHOOL_MASK_FROST, GetSpellInfo(), false);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_azshara_cryomatic_frost_explosion::HandleDummy, EFFECT_0, SPELL_EFFECT_DUMMY);
    }
};

// 67585 - North Survey Complete, 67586 - West Survey Complete, 67587 - East Survey Complete (Survey the Lakeshore 14202)
// Cast by a Survey Equipment marker on itself when a survey ends: kill credit and a marker aura for every unit within
// 100 yd (TARGET_UNIT_DEST_AREA_ENTRY without conditions), so one player's survey completed the objective of every
// player at the lake. Only the players whose Goblin Surveyor did the work are kept: one of their surveyors is at the
// marker and surveying (SmartAI phase 1, which she holds from the marker's signal until 10 s after "I got it!"), or lies
// dead there - a survey goes on over the body of its surveyor. The player may stand anywhere within the spell's 100 yd.
class spell_azshara_survey_complete : public SpellScript
{
    PrepareSpellScript(spell_azshara_survey_complete);

    static bool SurveyedBy(Unit* marker, Player* player)
    {
        std::list<Creature*> surveyors;
        player->GetAllMinionsByEntry(surveyors, NPC_GOBLIN_SURVEYOR);
        for (Creature* surveyor : surveyors)
        {
            if (!surveyor->IsInWorld() || !surveyor->IsWithinDist(marker, 15.0f))
                continue;

            if (!surveyor->IsAlive())
                return true;

            if (SmartAI* ai = dynamic_cast<SmartAI*>(surveyor->AI()))
                if (ai->GetPhase() == 1)
                    return true;
        }
        return false;
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit* marker = GetCaster();
        targets.remove_if([marker](WorldObject* target)
        {
            Player* player = target->ToPlayer();
            return !player || !SurveyedBy(marker, player);
        });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_azshara_survey_complete::FilterTargets, EFFECT_ALL, TARGET_UNIT_DEST_AREA_ENTRY);
    }
};

void AddSC_azshara_a2()
{
    new aura_script<spell_azshara_escorting_a_surveyor>("spell_azshara_escorting_a_surveyor");
    new spell_script<spell_azshara_survey_complete>("spell_azshara_survey_complete");
    new creature_script<npc_azshara_mortar_barrage>("npc_azshara_mortar_barrage");
    new aura_script<spell_azshara_cryomatic_freeze_lens>("spell_azshara_cryomatic_freeze_lens");
    new aura_script<spell_azshara_cryomatic_frozen>("spell_azshara_cryomatic_frozen");
    new spell_script<spell_azshara_cryomatic_frost_explosion>("spell_azshara_cryomatic_frost_explosion");
}

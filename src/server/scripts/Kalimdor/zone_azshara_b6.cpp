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

/* Azshara: Gormungan and the azsharite experiments (Southern Rocketway Terminus)
 *
 * Azsharite Experiment Number Two (14388)   Shrunkified shrinks the player to mouse size and lets him click a Rocketway Rat;
 *                                            the ride on the rat ends with the shrink and with its own buff
 *
 * The rest of the quest is data and SmartAI (sql/updates/world/2026_12_16_01). The rest of Azshara's scripts are in
 * zone_azshara.cpp and the other zone_azshara_*.cpp files.
 */

#include "ScriptMgr.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "Player.h"
#include "Vehicle.h"

enum AzsharaB6
{
    NPC_ROCKETWAY_RAT   = 36437,
    SPELL_RIDING_A_RAT  = 68726
};

// Sets a rider of a Rocketway Rat down. Leaving the seat removes the rat's half of 68726 Riding a Rat, and its handler
// (AuraEffect::HandleAuraControlVehicle) removes the rider's half.
static void LeaveRocketwayRat(Unit* rider)
{
    if (Vehicle* vehicle = rider->GetVehicle())
        if (vehicle->GetBase()->GetEntry() == NPC_ROCKETWAY_RAT)
            rider->ExitVehicle();
}

// 68710 - Shrunkified (Assistant Greely 36077, Azsharite Experiment Number Two 14388)
// What the player sees: "Shrunk to mouse size" (the aura's tooltip; warcraft.wiki.gg quest Notes), a tenth of his height.
// Effect 0 is MOD_SCALE with -140. AuraEffect::HandleAuraModScale multiplies the scale by (100 + amount) / 100, so the
// player's scale became -0.4: negative, and not small either. Later clients' servers add the percentages to 1 and floor a
// player at 0.1, which is what -140 means. SmartAI cannot change an aura's amount, so the amount is set here to the one
// that gives 0.1 with this core's multiplication; applying and removing stay symmetric.
//
// The Rocketway Rats 36437 can be clicked only by a Shrunkified player (npc_spellclick condition, file 2026_12_16_01). The
// client offers the click only on a creature whose NPC flags it was sent with UNIT_NPC_FLAG_SPELLCLICK, and
// Unit::BuildValuesUpdate works that out per viewer when the field is sent. A values update carries changed fields only
// and nothing marks the field when an aura lands (Player::UpdateForQuestWorldObjects runs on quest changes), so the rats
// already in view around Greely stayed unclickable after the shrink. Applying and removing the aura now runs that same
// refresh: the rats' flags are sent again and each viewer gets his own answer.
//
// Only a shrunken player rides a rat (Wowhead: rats can be mounted "as long as you are shrunken"). When the aura goes while
// he sits on one (the three minutes ran out, he clicked it off, he left Azshara) he is set down, and his half of Riding a
// Rat goes with it in any case: before, he rode on at full size and Gormungan had no SQUEAK for him.
class spell_azshara_shrunkified : public AuraScript
{
    PrepareAuraScript(spell_azshara_shrunkified);

    void CalcScale(AuraEffect const* /*aurEff*/, float& amount, bool& canBeRecalculated)
    {
        amount = -90.0f;
        canBeRecalculated = false;
    }

    void RefreshSpellClicks(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        // not while loading or leaving the world: the create blocks of a login are built with the aura already present
        if (Player* player = GetTarget()->ToPlayer())
            if (player->IsInWorld())
                player->UpdateForQuestWorldObjects();
    }

    void EndRide(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        LeaveRocketwayRat(target);
        target->RemoveAurasDueToSpell(SPELL_RIDING_A_RAT);
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_azshara_shrunkified::CalcScale, EFFECT_0, SPELL_AURA_MOD_SCALE);
        AfterEffectApply += AuraEffectApplyFn(spell_azshara_shrunkified::RefreshSpellClicks, EFFECT_0, SPELL_AURA_MOD_SCALE, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_shrunkified::RefreshSpellClicks, EFFECT_0, SPELL_AURA_MOD_SCALE, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_shrunkified::EndRide, EFFECT_0, SPELL_AURA_MOD_SCALE, AURA_EFFECT_HANDLE_REAL);
    }
};

// 68726 - Riding a Rat (spellclick of the Rocketway Rat 36437)
// Effect 0 is CONTROL_VEHICLE on the rat, effect 1 a dummy aura on the rider: two aura objects. Gormungan's "Hum - Wha?"
// page, his SQUEAK!! option and the squeak itself ask for the rider's half (files 2026_12_16_00 and _01), so that half must
// not exist without a rat under the player.
//  - The rat's half going (dismount, the stomp, death of either, the rat despawning, a teleport, logout) removes the
//    rider's half: AuraEffect::HandleAuraControlVehicle, also through Vehicle::RemoveAllPassengers.
//  - The rider's half is not a vehicle aura, so Aura::CanBeSaved let it into character_aura: a logout on a rat (the save
//    runs before the player leaves the seat) or a crash brought the player back on foot with a permanent "Riding a Rat".
//    spell_custom_attribute now marks 68726 SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB (file 2026_12_16_02): it is not saved,
//    and a row saved earlier is dropped on load (Player::_LoadAuras asks CanBeSaved too).
//  - The rider's half going alone (the buff is positive and can be clicked off) left the player seated without it. Here
//    that sets him down, as clicking off a mount's buff does.
//  - Shrunkified ending removes it as well (above).
class spell_azshara_riding_a_rat : public AuraScript
{
    PrepareAuraScript(spell_azshara_riding_a_rat);

    void DismountRider(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        // on the usual ways off the rat the seat is already left when this half goes
        LeaveRocketwayRat(GetTarget());
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_azshara_riding_a_rat::DismountRider, EFFECT_1, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

void AddSC_azshara_b6()
{
    new aura_script<spell_azshara_shrunkified>("spell_azshara_shrunkified");
    new aura_script<spell_azshara_riding_a_rat>("spell_azshara_riding_a_rat");
}

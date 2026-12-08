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

/* Azshara: Forlorn Ridge and the Ruins of Eldarath
 *
 * Hand-me-downs (14469)            go_azshara_land_mine: pets and guardians set the land mines off too
 * First Degree Mortar (14471)      spell_azshara_mortar_round, spell_azshara_mortar_impact: the shell lands where it is aimed
 * Still Beating Heart (14487)      spell_azshara_heart_of_arkkoroc, npc_azshara_heart_of_arkkoroc, player_azshara_heart_carry:
 * Shore Leave (24449)              the Heart of Arkkoroc is carried on the player's back
 *
 * The rest of these quests is data and SmartAI (sql/updates/world/2026_12_16_20 .. 2026_12_16_39). The rest of Azshara's
 * scripts are in zone_azshara.cpp and the other zone_azshara_*.cpp files.
 */

#include "ScriptMgr.h"
#include "GameObjectAI.h"
#include "Group.h"
#include "ObjectAccessor.h"
#include "PassiveAI.h"
#include "Player.h"
#include "SpellAuraEffects.h"
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "Vehicle.h"

enum LandMine
{
    SPELL_LAND_MINE_DETONATION  = 66789,    // 9-11 damage, Safe Fall, the explosion bunny; 69725 Land Mine Knockback is linked to it

    MINE_CHECK_INTERVAL         = 250
};

float const MineDefaultRadius = 5.0f;       // the trap's own radius (gameobject_template data2) when it has one
float const MineOwnerRange    = 60.0f;      // how far from the mine the owner of a pet may be

// 195360 - Land Mine (Forlorn Ridge minefield, Hand-me-downs 14469)
// What the player sees: a pet or guardian that runs within 5 yd of a mine sets it off as a player does - the explosion, and
// the pet with everyone else within 7 yd thrown away from the mine; the mine is gone until it respawns. Sourced: Wowhead
// 14469 2010-11-25 [+17] (voidwalker as minesweeper) and replies [+8] (a cat bouncing "from one mine to another like a
// pinball") / [+3], 2013-01-19 [+8], 2013-05-09 [+1] ("your pet ... can trigger mines that will also bounce you around").
//
// The core's search for an environmental trap takes players only (GameObject::Update, "affect only players"), and it stays
// in charge of them: the template keeps its radius, so the mines work for players with or without this script. This adds
// the units a player controls: pets, guardians and charmed creatures, without totems and companion pets. They are looked
// for through their owners (the player's control list), which is cheaper than a creature search around 175 mines.
// The cast is the core's (GameObject::CastSpell through a trigger at the mine), with the pet's owner as the original
// caster, as when he steps on the mine himself; then the same single-use despawn (GO_JUST_DEACTIVATED).
struct go_azshara_land_mine : public GameObjectAI
{
    go_azshara_land_mine(GameObject* go) : GameObjectAI(go), _checkTimer(urand(0, MINE_CHECK_INTERVAL)) { }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = MINE_CHECK_INTERVAL;

        if (!me->isSpawned() || me->getLootState() != GO_READY)
            return;

        std::list<Player*> players;
        me->GetPlayerListInGrid(players, MineOwnerRange);
        if (players.empty())
            return;

        float radius = me->GetGOInfo()->trap.radius ? float(me->GetGOInfo()->trap.radius) : MineDefaultRadius;
        float bestDistSq = radius * radius;
        Player* bestOwner = nullptr;

        for (Player* player : players)
        {
            if (player->IsGameMaster())
                continue;

            for (Unit* controlled : player->m_Controlled)
            {
                if (controlled->GetTypeId() != TYPEID_UNIT || !controlled->IsAlive() || !controlled->IsInWorld())
                    continue;
                if (controlled->IsTotem() || controlled->GetCreatureType() == CREATURE_TYPE_NON_COMBAT_PET)
                    continue;
                // effect bunnies and the like (the mine's own explosion bunny is summoned for the player), and whatever the
                // player rides: he is on the mine himself then
                if (controlled->HasFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE) || player->IsOnVehicle(controlled))
                    continue;
                if (!controlled->IsInMap(me) || !controlled->InSamePhase(me))
                    continue;

                float distSq = controlled->GetExactDistSq(me);
                if (distSq > bestDistSq)
                    continue;

                bestDistSq = distSq;
                bestOwner = player;
            }
        }

        if (!bestOwner)
            return;

        uint32 spellId = me->GetGOInfo()->trap.spellId ? me->GetGOInfo()->trap.spellId : uint32(SPELL_LAND_MINE_DETONATION);
        me->CastSpell(bestOwner, spellId);
        me->SetLootState(GO_JUST_DEACTIVATED);
    }

private:
    uint32 _checkTimer;
};

enum HeartOfArkkoroc
{
    SPELL_HEART_OF_ARKKOROC     = 69437,    // SET_VEHICLE_ID 557, cast on the player when item 49642 is stored (item spell trigger 7)
    NPC_HEART_OF_ARKKOROC       = 36854,
    ITEM_HEART_OF_ARKKOROC      = 49642,
    VEHICLE_HEART_CARRIER       = 557,      // one seat, 6527
    SEAT_HEART                  = 0,
    ZONE_AZSHARA                = 16,

    HEART_CARRY_INTERVAL        = 500
};

// Puts the Heart of Arkkoroc 36854 on the one seat of the vehicle kit that 69437 gave the player.
// Vehicle::InstallAccessory cannot do it for a player: it boards the accessory through the vehicle's npc_spellclick_spells
// row, looked up by the kit's creature entry, which is 0 for a player. So the Heart is summoned here and rides the player
// with 46598 Ride Vehicle Hardcoded, as the Orc Crates ride their Sea Pup (npc_silverpine_orc_crate).
static void SeatHeartOfArkkoroc(Player* player)
{
    if (!player->IsInWorld() || !player->IsAlive() || !player->HasAura(SPELL_HEART_OF_ARKKOROC))
        return;

    Vehicle* kit = player->GetVehicleKit();
    if (!kit || kit->GetVehicleInfo()->m_ID != VEHICLE_HEART_CARRIER)
        return;

    // Seat 6527 can be entered, so while it is empty the core marks the player as a vehicle others may click to board
    player->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_PLAYER_VEHICLE);

    if (kit->GetPassenger(SEAT_HEART))
        return;

    TempSummon* heart = player->SummonCreature(NPC_HEART_OF_ARKKOROC, *player, TEMPSUMMON_MANUAL_DESPAWN);
    if (!heart)
    {
        TC_LOG_ERROR("scripts", "spell_azshara_heart_of_arkkoroc: could not summon the Heart of Arkkoroc for %s", player->GetName().c_str());
        return;
    }

    heart->EnterVehicle(player, SEAT_HEART, true);
    if (heart->GetVehicle() != kit)
    {
        TC_LOG_ERROR("scripts", "spell_azshara_heart_of_arkkoroc: the Heart of Arkkoroc could not be seated on %s", player->GetName().c_str());
        heart->DespawnOrUnsummon();
        return;
    }

    // As Vehicle::InstallAllAccessories does: a client that learns of the Heart only after its boarding move leaves it
    // where it was summoned, so the seat is announced again
    for (uint32 delay : { 250u, 1500u })
        player->m_Events.AddLambdaEventAtOffset([player]()
        {
            if (Vehicle* vehicle = player->GetVehicleKit())
                vehicle->AnnouncePassengers();
        }, delay);
}

// Gives the carry aura (back) to a player who has the Heart in his bags in Azshara but not the aura: after a relog, on
// coming back into Azshara, after a resurrection, on taking it out of the bank. A player who is dead, or whose Heart is
// in the bank, is looked at again every second until he lives and holds it, leaves Azshara or no longer owns the Heart
// (ours: the sources only say the Heart is on the back while it is carried in Azshara).
static void GiveHeartCarry(Player* player)
{
    if (player->HasAura(SPELL_HEART_OF_ARKKOROC) || !player->HasItemCount(ITEM_HEART_OF_ARKKOROC, 1, true))
        return;

    if (player->IsInWorld())
    {
        if (player->GetZoneId() != ZONE_AZSHARA)
            return;

        if (player->IsAlive() && player->HasItemCount(ITEM_HEART_OF_ARKKOROC, 1))
        {
            player->CastSpell(player, SPELL_HEART_OF_ARKKOROC, true);
            return;
        }
    }

    player->m_Events.AddLambdaEventAtOffset([player]() { GiveHeartCarry(player); }, 1000);
}

// Runs on the carrier for as long as this application of 69437 lasts, twice a second. It is the player's own event and not
// the Heart's AI, because the Heart is gone exactly when something has to be put right:
//  - the Heart left the bags (quest abandoned, item destroyed or banked, a hand-in the enders' SmartAI missed): the carry
//    ends (and comes back when a banked Heart is taken out again)
//  - the vehicle kit is gone though the aura is not (Unit::Dismount and Player::CleanupAfterTaxiFlight drop a player's kit,
//    whatever made it): the aura is cast anew, which makes the kit and seats a new Heart
//  - the seat is empty (the Heart was ejected or died): a new Heart is seated
//  - somebody else sits there (another player clicked the carrier in the moment the seat was empty): he is put off
static void UpdateHeartCarry(Player* player, Aura const* aura)
{
    if (!player->IsInWorld() || player->GetAura(SPELL_HEART_OF_ARKKOROC) != aura)   // compared, never dereferenced
        return;

    if (!player->HasItemCount(ITEM_HEART_OF_ARKKOROC, 1))
    {
        player->RemoveAurasDueToSpell(SPELL_HEART_OF_ARKKOROC);
        GiveHeartCarry(player);                 // banked: watched until it is back in the bags
        return;
    }

    if (Vehicle* kit = player->GetVehicleKit())
    {
        // a kit of another kind is left alone. (Mounting a mount that is a vehicle while the Heart is carried ends the
        // carry: Unit::CreateVehicleKit removes the aura. It is given back on coming into Azshara again or a relog.)
        if (kit->GetVehicleInfo()->m_ID == VEHICLE_HEART_CARRIER)
        {
            Unit* passenger = kit->GetPassenger(SEAT_HEART);
            if (passenger && passenger->GetEntry() != NPC_HEART_OF_ARKKOROC)
            {
                passenger->ExitVehicle();
                passenger = nullptr;
            }

            if (!passenger)
                SeatHeartOfArkkoroc(player);
        }
    }
    else if (player->IsAlive() && !player->GetVehicle())
    {
        player->RemoveAurasDueToSpell(SPELL_HEART_OF_ARKKOROC);
        player->CastSpell(player, SPELL_HEART_OF_ARKKOROC, true);
        return;                                 // the new application runs its own
    }

    player->m_Events.AddLambdaEventAtOffset([player, aura]() { UpdateHeartCarry(player, aura); }, HEART_CARRY_INTERVAL);
}

// 69437 - Heart of Arkkoroc (Still Beating Heart 14487, Shore Leave 24449)
// What the player sees: from picking the Heart up at the statue in the Ruins of Eldarath until it is handed to Captain
// Tork, and again from accepting Shore Leave through the gyrocopter flight until it is handed to Uncle Bedlam, a large red
// gem rides on his back, for everyone to see, on foot, mounted, shapeshifted and in the gyrocopter alike; after a dismount
// or a taxi landing it is back within half a second. Sourced: Wowhead 14487 2011-08-23 [+6] ("You can't carry it around
// on your back wherever you go ... It'll disappear as soon as you leave the area"). The aura is the item's: it gives the
// player vehicle 557, whose one seat nothing ever filled. That the passenger is creature 36854 "Heart of Arkkoroc" (the
// Heart's model, not selectable, summoned by no spell) is inferred; where it sits is the seat's client data.
//
// The aura goes on leaving Azshara (its area requirement), on a map change, on death, and when the Heart leaves the bags
// (Tork's and Bedlam's SmartAI at the hand-in; UpdateHeartCarry for every other way). The Heart goes with it.
class spell_azshara_heart_of_arkkoroc : public AuraScript
{
    PrepareAuraScript(spell_azshara_heart_of_arkkoroc);

    void AfterApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsInWorld())    // loading: the kit is not made either (player_azshara_heart_carry)
            return;

        // nobody boards the carrier in the moment before the Heart does
        player->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_PLAYER_VEHICLE);

        // a moment later: the cast comes from inside the item store of a loot or a quest accept, and the client has to
        // know the player's vehicle before the Heart boards it
        player->m_Events.AddLambdaEventAtOffset([player]() { SeatHeartOfArkkoroc(player); }, 100);

        Aura const* aura = GetAura();
        player->m_Events.AddLambdaEventAtOffset([player, aura]() { UpdateHeartCarry(player, aura); }, HEART_CARRY_INTERVAL);
    }

    // Before the aura handler takes the vehicle kit away: left to it, the Heart would be put down at the player's feet
    void OnRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Vehicle* kit = GetTarget()->GetVehicleKit())
            if (Unit* passenger = kit->GetPassenger(SEAT_HEART))
                if (passenger->GetEntry() == NPC_HEART_OF_ARKKOROC && passenger->GetTypeId() == TYPEID_UNIT)
                    passenger->ToCreature()->DespawnOrUnsummon();

        // died with the Heart: it is on his back again once he lives
        if (GetTargetApplication()->GetRemoveMode() == AURA_REMOVE_BY_DEATH)
            if (Player* player = GetTarget()->ToPlayer())
                player->m_Events.AddLambdaEventAtOffset([player]() { GiveHeartCarry(player); }, 1000);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_azshara_heart_of_arkkoroc::AfterApply, EFFECT_0, SPELL_AURA_SET_VEHICLE_ID, AURA_EFFECT_HANDLE_REAL);
        OnEffectRemove += AuraEffectRemoveFn(spell_azshara_heart_of_arkkoroc::OnRemove, EFFECT_0, SPELL_AURA_SET_VEHICLE_ID, AURA_EFFECT_HANDLE_REAL);
    }
};

// 36854 - Heart of Arkkoroc (the carried one)
// It exists only on a player's back. Off it (the player's kit was dropped by a dismount, the seat was taken away) it is
// gone at its next update instead of standing at his feet; the carrier's own check (UpdateHeartCarry) seats a new one.
struct npc_azshara_heart_of_arkkoroc : public NullCreatureAI
{
    npc_azshara_heart_of_arkkoroc(Creature* creature) : NullCreatureAI(creature) { }

    void UpdateAI(uint32 /*diff*/) override
    {
        Unit* base = me->GetVehicleBase();
        if (!base || base->GetTypeId() != TYPEID_PLAYER)
            me->DespawnOrUnsummon();
    }
};

// The carry aura is saved at logout, but AuraEffect::HandleAuraSetVehicle does nothing while the player is loading: after
// a relog he had the aura with neither the vehicle kit nor the Heart. The leftover aura is dropped and cast again once he
// is in the world. The same is done when he comes back into Azshara with the Heart in his bags (the aura's area
// requirement took it at the border) (ours).
class player_azshara_heart_carry : public PlayerScript
{
public:
    player_azshara_heart_carry() : PlayerScript("player_azshara_heart_carry") { }

    void OnLogin(Player* player) override
    {
        if (!player->HasAura(SPELL_HEART_OF_ARKKOROC))
            return;

        player->RemoveAurasDueToSpell(SPELL_HEART_OF_ARKKOROC);
        player->m_Events.AddLambdaEventAtOffset([player]() { GiveHeartCarry(player); }, 2000);
    }

    void OnUpdateZone(Player* player, uint32 newZone, uint32 /*newArea*/) override
    {
        if (newZone != ZONE_AZSHARA || player->HasAura(SPELL_HEART_OF_ARKKOROC) || !player->HasItemCount(ITEM_HEART_OF_ARKKOROC, 1, true))
            return;

        // not from inside the zone update
        player->m_Events.AddLambdaEventAtOffset([player]() { GiveHeartCarry(player); }, 500);
    }
};

enum ForlornRidgeMortar
{
    NPC_SPITELASH_MYRMIDON      = 6196,
    QUEST_FIRST_DEGREE_MORTAR   = 14471,
    AREA_RUINS_OF_ELDARATH      = 1221,     // the valley under the mortars

    MORTAR_MAX_RANGE            = 150,      // yd: the range of 69281 Mortar Impact
    MORTAR_CREW_RANGE           = 60,       // yd: the nine mortars stand within 26 yd of each other
    MORTAR_NAGA_RESPAWN         = 5000      // ms
};

// 69280 - Mortar Round (Goblin Mortar 36768, First Degree Mortar 14471)
// What the player sees: the shell lands where the mortar is aimed, down in the valley among the Spitelash naga.
// Before: Spell::SelectImplicitTrajTargets cut every trajectory at the spell's own maximum range (70 yd, 10-70 in
// SpellRange 164) and at the first unit in its line. The nine mortars stand on the ridge 43 yd above the valley floor and
// 68-80 yd from the nearest naga, so nearly every shell fell short onto the slope.
// The destination is the one the client aimed: it sends source, destination, pitch and missile speed (40), and the flight
// time is taken from them (Spell::SelectSpellTargets). From this height a speed-40 shell carries about 120 yd, and the
// impact spell's own range is 150 yd. Inferred from that data; that the client's aim goes past 70 yd is not verified.
class spell_azshara_mortar_round : public SpellScript
{
    PrepareSpellScript(spell_azshara_mortar_round);

    void KeepAim(SpellDestination& dest)
    {
        WorldLocation const* aim = GetExplTargetDest();
        if (aim && GetCaster()->GetExactDist2d(aim) <= float(MORTAR_MAX_RANGE))
            dest.Relocate(*aim);
    }

    void Register() override
    {
        OnDestinationTargetSelect += SpellDestinationTargetSelectFn(spell_azshara_mortar_round::KeepAim, EFFECT_0, TARGET_DEST_TRAJ);
    }
};

// 69281 - Mortar Impact
// What the player sees: the valley fills up again as fast as he empties it, and every naga a mortar kills counts for the
// gunner and for the members of his group who stand at the mortars with the quest.
//
// Respawn. Sourced: the valley naga "respawn incredibly quickly" (Wowhead 6196 2011-11-18 [+5]). All nine mortars reach the
// same 25 spawn points, and the 8-16 farthest lie in map cells that are not updated for a player at the mortars: a naga
// killed there neither decayed nor respawned. A Myrmidon of the valley killed by a shell is respawned 5 s later by an
// event of the mortar that fired (Creature::Respawn does not need the naga's cell to be updated), so nothing is kept
// active and nothing outlives the gunner: a mortar nobody is near simply respawns its last victims when somebody is.
// Ours: the 5 s. Only while the gunner, or a group member at the mortars, still has the quest unfinished; a naga shelled
// after that returns on its own timer. A shell kill gives no experience to anyone: KillRewarder::InitXP gives none when
// the killer is on a vehicle, and the gunner sits on his mortar; and no loot (the valley naga have none).
//
// Credit. A kill by the mortar is the gunner's: Unit::Kill credits the player who controls the mortar, at any distance,
// while he is alone. In a group the kill is shared out by KillRewarder::RewardGroup, which skips every member farther
// than the group reward distance (74 yd) from the victim, the gunner included: he sat at his mortar and got nothing for
// nearly every naga. Those kills are credited here (the quest credit only; no experience, as for any far group kill) to
// the gunner and to each living group member within 60 yd of the mortar (ours: a party at the mortars, bots that cannot
// aim one included, does the quest together).
class spell_azshara_mortar_impact : public SpellScript
{
    PrepareSpellScript(spell_azshara_mortar_impact);

    void HandleKill()
    {
        Creature* victim = GetHitCreature();
        Unit* mortar = GetCaster();
        if (!victim || victim->IsAlive())
            return;

        Player* gunner = mortar->GetCharmerOrOwnerPlayerOrPlayerItself();
        Group* group = gunner ? gunner->GetGroup() : nullptr;

        // the quick respawn is for the quest: once nobody at the mortars needs kills the naga keep their own timer
        bool questKill = gunner && gunner->GetQuestStatus(QUEST_FIRST_DEGREE_MORTAR) == QUEST_STATUS_INCOMPLETE;
        if (!questKill && group)
            for (GroupReference* itr = group->GetFirstMember(); itr != nullptr && !questKill; itr = itr->next())
                if (Player* member = itr->GetSource())
                    questKill = member->IsAlive() && member->IsInMap(mortar) && member->IsWithinDist(mortar, float(MORTAR_CREW_RANGE))
                        && member->GetQuestStatus(QUEST_FIRST_DEGREE_MORTAR) == QUEST_STATUS_INCOMPLETE;

        if (questKill && victim->GetEntry() == NPC_SPITELASH_MYRMIDON && victim->GetAreaId() == AREA_RUINS_OF_ELDARATH)
        {
            ObjectGuid victimGuid = victim->GetGUID();
            mortar->m_Events.AddLambdaEventAtOffset([mortar, victimGuid]()
            {
                if (Creature* naga = ObjectAccessor::GetCreature(*mortar, victimGuid))
                    if (!naga->IsAlive())
                        naga->Respawn(true);
            }, MORTAR_NAGA_RESPAWN);
        }

        if (!group || !victim->IsTappedBy(gunner))
            return;

        for (GroupReference* itr = group->GetFirstMember(); itr != nullptr; itr = itr->next())
        {
            Player* member = itr->GetSource();
            if (!member || !member->IsInMap(mortar) || member->IsAtGroupRewardDistance(victim))    // the core's share
                continue;

            if (member != gunner && (!member->IsAlive() || !member->IsWithinDist(mortar, float(MORTAR_CREW_RANGE))
                || member->GetQuestStatus(QUEST_FIRST_DEGREE_MORTAR) != QUEST_STATUS_INCOMPLETE))
                continue;

            member->KilledMonster(victim->GetCreatureTemplate(), victim->GetGUID());
        }
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_azshara_mortar_impact::HandleKill);
    }
};

void AddSC_azshara_c1()
{
    RegisterGameObjectAI(go_azshara_land_mine);
    new aura_script<spell_azshara_heart_of_arkkoroc>("spell_azshara_heart_of_arkkoroc");
    RegisterCreatureAI(npc_azshara_heart_of_arkkoroc);
    new player_azshara_heart_carry();
    new spell_script<spell_azshara_mortar_round>("spell_azshara_mortar_round");
    new spell_script<spell_azshara_mortar_impact>("spell_azshara_mortar_impact");
}

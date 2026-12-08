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
#include "Log.h"
#include "ScriptedEscortAI.h"
#include "SmartAI.h"
#include "ObjectAccessor.h"
#include "TaskScheduler.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "CombatAI.h"
#include "Group.h"
#include "Chat.h"
#include <list>
#include <map>

// Lost Isles (map 648), second half: Oomlot -> volcano -> Gallywix (#438, dev B2).
//
// Ported from the MoPCore script lineage (mopcore lost_isles.cpp:1495-2420) and its cleaned-up
// AshamaneCore copy (lost_isles.cpp:1409-2358), adapted to this core:
//   * ScriptNames bound by the matching SQL (2026_10_04_16_world_goblin_lost_isles_volcano.sql)
//     are the MoP ones: npc_canon_gob, npc_oom_isle_gob, spell_boot_damage,
//     npc_izzy_airplane, npc_avion_gob, npc_killag_2, npc_Chariot, npc_Chariot2, npc_Prince.
//     npc_ceint is a MoP-only class of the same lineage (bound by the SQL to Coach Crosscheck).
//   * Every vehicle AI overrides OnCharmed with an empty body (CreatureAI::OnCharmed disables the AI
//     when a driver boards, #207).
//   * Seat numbers are 0-based seat indexes, as Unit::EnterVehicle(base, seatId) takes them (the
//     old CastCustomSpell(46598, BASE_POINT0, n) used 1-based n).
//   * Quests that ride or fly with a spell/SAI only (Pride of Kezan 25066, Final Confrontation
//     25251, Rocket Boot Boost 24952, Volcanoth 24958, Big Red Button 25207) need no C++ here.
//
// Everything file-local lives in an anonymous namespace, struct names are prefixed "lovolc_".

namespace
{
    enum LovolcQuests
    {
        QUEST_OLD_FRIENDS                   = 25023,
        QUEST_ZOMBIES_VS_ROCKET_BOOTS       = 24942,
        QUEST_VOLCANOTH                     = 24958,
        QUEST_LETS_RIDE                     = 25100,
        QUEST_WILD_MINE_CART_RIDE           = 25184,
        QUEST_THE_SLAVE_PITS                = 25213,
        QUEST_FINAL_CONFRONTATION           = 25251
    };

    enum LovolcCreatures
    {
        NPC_OOMLOT_WARRIOR                  = 38531,
        NPC_GOBLIN_ZOMBIE                   = 38753,
        NPC_GOBLIN_ZOMBIE_2                 = 38816,    // second "Goblin Zombie" entry of the same field; also credits 38807 (SAI id0)
        NPC_GOBLIN_ZOMBIE_NORD              = 38813,    // the Nord zombies of Rockin' Powder (24946); burn too (L4 EB2)
        NPC_SUPER_BOOSTER_ROCKET_BOOTS      = 38802,
        NPC_FLYING_BOMBER                   = 38929,
        NPC_SASSY_BOMBER_PASSENGER          = 38928,    // Sassy Hardwrench, seat 0 of the Flying Bomber (#457)
        NPC_BASTIA                          = 39152,
        NPC_MINE_CART_VEHICLE               = 39329,
        NPC_CAULDRON_TRIGGER                = 41505,
        NPC_THRALL_GALLYWIX_DOCKS           = 39594,
        NPC_ULTIMATE_FOOTBOMB_UNIFORM_VEH   = 39598,
        NPC_SASSY_HARDWRENCH                = 38387,
        NPC_GIGANTIC_BUNNY                  = 39375,    // ELM General Purpose Bunny Gigantic, 14 on the KTC oil platform (32768)

        // The personal followers of the labor mine that ride along in the Mine Cart (L5 B1/B2, DBC summon spells): the
        // Kaja'Cola Greely 39199 (73603 / resummon 73648) and the freed homies of Morale Boost, each with its first-summon
        // and its resummon entry - Ace 39198 / 39203 (73601 / 73608), Izzy 39200 / 39204 (73609 / 73610), Gobber 39201 /
        // 39205 (73611 / 73612). The old list held the Kezan homies 34957 / 34959 and called Greely and Gobber "Ace" and
        // "Izzy" (L5 hand-off H-L6).
        NPC_FOLLOWER_GREELY                 = 39199,
        NPC_FOLLOWER_ACE                    = 39198,
        NPC_FOLLOWER_ACE_RESUMMONED         = 39203,
        NPC_FOLLOWER_IZZY                   = 39200,
        NPC_FOLLOWER_IZZY_RESUMMONED        = 39204,
        NPC_FOLLOWER_GOBBER                 = 39201,
        NPC_FOLLOWER_GOBBER_RESUMMONED      = 39205
    };

    enum LovolcSpells
    {
        SPELL_CANNON_BLAST                  = 72207,    // B.C. Eliminator "Fire Cannon" (72206) trigger
        SPELL_BOOTS_DAMAGE_TRIGGER          = 72885,
        SPELL_BOOTS_VEHICLE_AURA            = 72887,
        SPELL_BOOTS_QUEST_AURA              = 72889,
        SPELL_PARACHUTE                     = 73429,    // "Parachute" (The Pride of Kezan: feather fall)
        SPELL_VOLCANOTH_ROPE_LADDER         = 73116,    // "Volcanoth!: Flying Bomber's Rope Ladder" (38929 template addon aura)
        SPELL_OLD_FRIENDS_ROPE_LADDER       = 73149,    // "Old Friends: Flying Bomber's Rope Ladder" (retail's 38918 bomber)
        SPELL_OLD_FRIENDS_BIND              = 73135,    // "Quest Accept & Bind" (spell_target_position row exists)
        SPELL_CAULDRON_EFFECT_1             = 93569,
        SPELL_CAULDRON_EFFECT_2             = 71094,

        // Trade Prince Gallywix abilities (creature_template spell1..4 = 81000,74003,74005,74000; 74004
        // is the fifth one MoPCore/Ashamane cast)
        SPELL_PRINCE_CALL_A_MEETING         = 81000,
        SPELL_PRINCE_DOWNSIZING             = 74003,
        SPELL_PRINCE_YOURE_FIRED            = 74004,
        SPELL_PRINCE_REVENUE_STREAM         = 74005,
        SPELL_PRINCE_UNLOAD_TOXIC_ASSETS    = 74000
    };

    enum LovolcPlaces
    {
        MAP_LOST_ISLES                      = 648,
        ZONE_LOST_ISLES                     = 4720
    };

    enum LovolcCredits
    {
        CREDIT_MINE_CART_RIDDEN             = 39335,
        CREDIT_TRADE_PRINCE_DEALT_WITH      = 39582
    };

    // Sassy Hardwrench 38928 (the passenger in seat 0 of the Flying Bomber) - creature_text groups
    // added by the SQL file, wording from Wowpedia "Old Friends" (25023).
    enum LovolcSassyTexts
    {
        SASSY_TEXT_GET_OVER_HERE            = 0,    // "$n, come on! Get over here!!!" (BT 38908, TDB), TextRange 5 by the SQL
        SASSY_TEXT_HANG_ON                  = 1,
        SASSY_TEXT_BEHIND_YOU               = 2,
        SASSY_TEXT_ON_FIRE                  = 3,
        SASSY_TEXT_YEE_HAW                  = 4,
        SASSY_TEXT_TOWN_IN_A_BOX            = 5,
        SASSY_TEXT_BACK_SEAT                = 6,
        SASSY_TEXT_TOAST                    = 7
    };

    // Trade Prince Gallywix 39582 / Thrall 39594 creature_text groups (already in the DB)
    enum LovolcPrinceTexts
    {
        PRINCE_TEXT_SO_MONEY                = 0,    // "I'm so money!" (wiki: Revenue Stream)
        PRINCE_TEXT_ARRIVAL                 = 3,    // "I SEE THE TRAITOR IS HERE TO RESCUE YOU, WARCHIEF..."
        PRINCE_TEXT_MOOLAH_BACK             = 2,
        PRINCE_TEXT_TRIM_FAT                = 5,
        PRINCE_TEXT_TOXIC_SUCKER            = 4,
        PRINCE_TEXT_TOXIC_UNLOAD            = 6,
        PRINCE_TEXT_DOWNSIZING_CARTEL       = 7,
        PRINCE_TEXT_UNCLE                   = 8,
        PRINCE_TEXT_BEATEN                  = 9,
        PRINCE_TEXT_IM_YOUR_GOBLIN          = 10,
        PRINCE_TEXT_LONG_LIVE_CARTEL        = 11,

        THRALL_TEXT_THINKS                  = 0,
        THRALL_TEXT_REMAIN_TRADE_PRINCE     = 1,
        THRALL_TEXT_SEND_REPRESENTATIVE     = 2,
        THRALL_TEXT_NEW_HOME                = 3
    };

    // B.C. Eliminator 38526 (quest 24901). The cannon is only a seat with a spell bar; the kill credit
    // comes from the Oomlot Warrior (KillCredit1 38536 set by the SQL file).
    struct lovolc_npc_canon_gob : public ScriptedAI
    {
        lovolc_npc_canon_gob(Creature* creature) : ScriptedAI(creature) { }

        void OnCharmed(bool /*apply*/) override { }
        void AttackStart(Unit* /*who*/) override { }
        void EnterCombat(Unit* /*who*/) override { }
        void EnterEvadeMode(EvadeReason /*why*/) override { }
        void DamageTaken(Unit* /*attacker*/, uint32& damage) override { damage = 0; }
        void UpdateAI(uint32 /*diff*/) override { }
    };

    // Oomlot Warrior 38531: the cannon's "Cannon Blast" (72207) kills it outright, the quest credit
    // (38536) is the creature_template KillCredit1, which Unit::Kill gives to the vehicle's driver.
    struct lovolc_npc_oom_isle_gob : public ScriptedAI
    {
        lovolc_npc_oom_isle_gob(Creature* creature) : ScriptedAI(creature) { }

        void SpellHit(Unit* caster, SpellInfo const* spell) override
        {
            if (spell->Id == SPELL_CANNON_BLAST && caster && me->IsAlive())
                caster->Kill(me);
        }

        void UpdateAI(uint32 /*diff*/) override
        {
            if (!UpdateVictim())
                return;

            DoMeleeAttackIfReady();
        }
    };

    // Coach Crosscheck 38738: turning in "Zombies vs. Super Booster Rocket Boots" takes the boots away.
    // No AI is supplied (GetAI is not overridden), so his SmartAI/gossip keep working.
    class lovolc_npc_ceint : public CreatureScript
    {
    public:
        lovolc_npc_ceint() : CreatureScript("npc_ceint") { }

        // 72889 "Summon Spell" is a vehicle-category summon of 38802 whose effect value is the ride aura
        // 72887, so one cast spawns the boots and boards the player (which also starts the damage ticks
        // 72885 through spell_linked_spell). The spell is restricted by its area group to the Oostan
        // areas, where Crosscheck stands for this quest; nothing in the quest data cast it before.
        bool OnQuestAccept(Player* player, Creature* /*creature*/, Quest const* quest) override
        {
            if (quest->GetQuestId() == QUEST_ZOMBIES_VS_ROCKET_BOOTS && !player->HasAura(SPELL_BOOTS_VEHICLE_AURA))
                player->CastSpell(player, SPELL_BOOTS_QUEST_AURA, true);

            return false;
        }

        bool OnQuestReward(Player* player, Creature* /*creature*/, Quest const* quest, uint32 /*opt*/) override
        {
            if (quest->GetQuestId() == QUEST_ZOMBIES_VS_ROCKET_BOOTS)
            {
                player->RemoveAurasDueToSpell(SPELL_BOOTS_VEHICLE_AURA);
                player->RemoveAurasDueToSpell(SPELL_BOOTS_DAMAGE_TRIGGER);
                // Only his own pair (walk LW5): another player's boots standing within reach stay.
                std::list<Creature*> boots;
                player->GetCreatureListWithEntryInGrid(boots, NPC_SUPER_BOOSTER_ROCKET_BOOTS, 10.0f);
                for (Creature* pair : boots)
                    if (TempSummon* summon = pair->ToTempSummon())
                        if (summon->GetSummonerGUID() == player->GetGUID())
                            summon->DespawnOrUnsummon();
            }

            return false;
        }
    };

    // 72886 "Zombies vs. Super Booster Rocket Boots: Damage - Effect": the boots only hurt the
    // Goblin Zombies 38753, 38816 and the Nord zombies 38813 (Wowhead npc 38813 comment 2011-03-24 [+2]: "one-shotted with
    // the boots"; 72886's conditions list all three) - not the headhunters or the named pygmies, Wowpedia 24942;
    // #461 lane Y2: both entries share the zombie field and both credit 38807 on death in the
    // world data - t461 B01 build 87: 25 boot hits, all on 38753, 77 of the 162 zombies there are 38816) and stop
    // ticking once the caster no longer carries the boots' vehicle aura.
    class lovolc_spell_boot_damage : public SpellScript
    {
        PrepareSpellScript(lovolc_spell_boot_damage);

        void FilterTargets(std::list<WorldObject*>& targets)
        {
            targets.remove_if([](WorldObject* object)
            {
                Creature* creature = object ? object->ToCreature() : nullptr;
                return !creature || !creature->IsAlive() ||
                    (creature->GetEntry() != NPC_GOBLIN_ZOMBIE && creature->GetEntry() != NPC_GOBLIN_ZOMBIE_2 &&
                     creature->GetEntry() != NPC_GOBLIN_ZOMBIE_NORD);
            });

            if (Unit* caster = GetCaster())
            {
                if (!caster->HasAura(SPELL_BOOTS_VEHICLE_AURA))
                {
                    caster->RemoveAurasDueToSpell(SPELL_BOOTS_DAMAGE_TRIGGER);
                    targets.clear();
                }
            }
        }

        void Register() override
        {
            OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(lovolc_spell_boot_damage::FilterTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
        }
    };

    // 72891 "Super Booster Rocket Boots", the spell of the quest item 52013 (StartItem of 24942; Coach's "Coach, can I get
    // some rocket boots?" hands out a new one): puts the player back into the boots after he left them, died or relogged
    // (Wowhead 24942 comments 2011-02-20 "use these boots at the questgiver", 2013-01-28 "take off the boots... put them
    // back on"). 72891 is a bare SCRIPT_EFFECT on the caster, limited by its area group 2463 (Lost Peak and the Oostan
    // villages) like 72889; the script casts 72889, the same summon-and-ride Coach's accept uses (boots 38802 + ride 72887,
    // whose spell_linked_spell starts the 72885 burn ticks). A pair the player just left is still standing in its 5 s
    // VehicleAI dismiss; it goes first so there is only ever one (ours).
    class lovolc_spell_super_booster_rocket_boots : public SpellScript
    {
        PrepareSpellScript(lovolc_spell_super_booster_rocket_boots);

        bool Validate(SpellInfo const* /*spellInfo*/) override
        {
            return sSpellMgr->GetSpellInfo(SPELL_BOOTS_QUEST_AURA) != nullptr;
        }

        void HandleScript(SpellEffIndex /*effIndex*/)
        {
            Player* player = GetHitUnit() ? GetHitUnit()->ToPlayer() : nullptr;
            if (!player || player->GetVehicle() || player->HasAura(SPELL_BOOTS_VEHICLE_AURA))
                return;

            std::list<Creature*> oldBoots;
            player->GetCreatureListWithEntryInGrid(oldBoots, NPC_SUPER_BOOSTER_ROCKET_BOOTS, 50.0f);
            for (Creature* boots : oldBoots)
                if (TempSummon* summon = boots->ToTempSummon())
                    if (summon->GetSummonerGUID() == player->GetGUID())
                        summon->DespawnOrUnsummon();

            player->CastSpell(player, SPELL_BOOTS_QUEST_AURA, true);
        }

        void Register() override
        {
            OnEffectHitTarget += SpellEffectFn(lovolc_spell_super_booster_rocket_boots::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
        }
    };

    // 72971 "Rockin' Powder Infused Rocket Boots" (item 52032, quest 24952 Rocket Boot Boost: the jump into the caldera to
    // Hobart). Used while still riding a pair of Super Booster Rocket Boots, the jump ran on a vehicle passenger (walk LW5):
    // the player steps out of the boots first (ours; VehicleAI dismisses them 5 s later).
    class lovolc_spell_rockin_powder_rocket_boots : public SpellScript
    {
        PrepareSpellScript(lovolc_spell_rockin_powder_rocket_boots);

        void LeaveBoots()
        {
            if (Unit* caster = GetCaster())
                if (Unit* base = caster->GetVehicleBase())
                    if (base->GetEntry() == NPC_SUPER_BOOSTER_ROCKET_BOOTS)
                        caster->ExitVehicle();
        }

        void Register() override
        {
            BeforeCast += SpellCastFn(lovolc_spell_rockin_powder_rocket_boots::LeaveBoots);
        }
    };

    // Flying Bomber 38929 (quest 25023 "Old Friends"). VehicleId 657: seat 0 Sassy (accessory 38928),
    // seat 1 the player, seat 2 the rear seat the player is moved to after the first pass.
    // Waypoints: script_waypoint 38929 (26 rows).
    struct lovolc_npc_avion_gob : public npc_escortAI
    {
        lovolc_npc_avion_gob(Creature* creature) : npc_escortAI(creature)
        {
            SetDespawnAtFar(false);
        }

        void OnCharmed(bool /*apply*/) override { }
        void AttackStart(Unit* /*who*/) override { }
        void EnterCombat(Unit* /*who*/) override { }
        void EnterEvadeMode(EvadeReason /*why*/) override { }

        void Reset() override
        {
            me->SetCanFly(true);
            me->SetSpeed(MOVE_FLIGHT, 6.0f);
        }

        void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
        {
            Player* player = who->ToPlayer();
            if (!player)
                return;

            // Seats 1 (VehicleSeat 7567, the ladder) and 2 (7575, the back seat) carry CAN_CONTROL, so Vehicle::AddPassenger
            // charmed the bomber to its rider and made his client the bomber's mover (Unit::SetCharmedBy, Unit.cpp:16865;
            // 38929 is not in IsServerDrivenControlVehicle). The client's own movement then overwrites the escort's path
            // (f97c60585, _core-issues C158). Take the control back, as zone_ashenvale_vehicles.cpp:285-314 does; plan R5
            // keeps this in the zone script. The seat change at waypoint 19 passes here twice (off seat 1, onto seat 2).
            if (!apply)
            {
                player->SetClientControl(player, true);
                return;
            }

            if (me->GetCharmerGUID() == player->GetGUID())
                player->SetClientControl(me, false);

            if (HasEscortState(STATE_ESCORT_ESCORTING))
                return;

            // The static bomber can be clicked by anyone; only fly players that took the quest.
            if (player->GetQuestStatus(QUEST_OLD_FRIENDS) != QUEST_STATUS_INCOMPLETE)
                return;

            // #438 lead: do not Start() here. The player boards synchronously inside the summon, before
            // the bomber's first Creature::Update, and that update runs npc_escortAI::JustAppeared()
            // (ScriptedEscortAI.cpp:159-173), which resets the escort state. Start from
            // UpdateEscortAI instead, which always runs after JustAppeared.
            _pendingStart = player->GetGUID();
        }

        void UpdateEscortAI(uint32 /*diff*/) override
        {
            if (!_pendingStart.IsEmpty() && !HasEscortState(STATE_ESCORT_ESCORTING))
            {
                ObjectGuid const playerGuid = _pendingStart;
                _pendingStart.Clear();
                Start(false, true, playerGuid);
            }
        }

        void WaypointReached(uint32 pointId) override
        {
            me->SetCanFly(true);
            me->SetSpeed(MOVE_FLIGHT, 6.0f);

            switch (pointId)
            {
                case 1:
                    EnsureSassy();
                    SassyTalk(SASSY_TEXT_HANG_ON);
                    break;
                case 4:
                    SassyTalk(SASSY_TEXT_BEHIND_YOU);
                    break;
                case 8:
                    SassyTalk(SASSY_TEXT_ON_FIRE);
                    break;
                case 11:
                    SassyTalk(SASSY_TEXT_YEE_HAW);
                    break;
                case 15:
                    SassyTalk(SASSY_TEXT_TOWN_IN_A_BOX);
                    break;
                case 19:
                {
                    SassyTalk(SASSY_TEXT_BACK_SEAT);
                    if (Vehicle* kit = me->GetVehicleKit())
                        if (Unit* passenger = kit->GetPassenger(1))
                            if (passenger->GetTypeId() == TYPEID_PLAYER)
                                passenger->ChangeSeat(2, false);
                    // The player climbs from the ladder into the back seat: the ladder goes (L5 C1). Our bomber is 38929,
                    // which wears the Volcanoth ladder 73116 from its template addon; 73149 is the one retail's 38918 wore.
                    me->RemoveAurasDueToSpell(SPELL_VOLCANOTH_ROPE_LADDER);
                    me->RemoveAurasDueToSpell(SPELL_OLD_FRIENDS_ROPE_LADDER);
                    break;
                }
                case 23:
                    SassyTalk(SASSY_TEXT_TOAST);
                    break;
                case 25:
                    // End of the path: drop the passengers at the Warchief's Lookout and vanish.
                    if (Vehicle* kit = me->GetVehicleKit())
                        kit->RemoveAllPassengers();
                    if (Creature* sassy = ObjectAccessor::GetCreature(*me, _sassyGuid))
                        if (sassy->IsSummon())
                            sassy->DespawnOrUnsummon(1000);
                    me->DespawnOrUnsummon();
                    break;
                default:
                    break;
            }
        }

    private:
        ObjectGuid _pendingStart;
        ObjectGuid _sassyGuid;

        // #457: no Sassy line ever reached the client on the L17 flights (w16b/w17: the seat change at waypoint 19 ran, so
        // the waypoint handler fires, but there was no MONSTER_YELL from her), i.e. seat 0 held no Sassy for SassyTalk.
        // The 38928 seat-0 accessory (vehicle_template_accessory) is installed while this personal bomber is still being
        // added to the map by the player's SummonCreature; the port source does not rely on it for this flight: MoPCore
        // npc_izzy_airplane summons its own Sassy (38869) and seats her (mopcore lost_isles.cpp:1687-1692; AshamaneCore
        // keeps the same code commented out, ashamane lost_isles.cpp:1611-1617). Same here, once, at the first waypoint (every join has run by then): keep
        // whatever sits in seat 0, otherwise seat a fresh 38928 (her creature_text groups 1-7). The log line records
        // which case it was, so the next L17 run shows whether the accessory ever arrived (ERROR level: the test server
        // logs Logger.root at 5 unless verbose-loggers is on; one line per flight).
        void EnsureSassy()
        {
            if (!_sassyGuid.IsEmpty())
                return;

            Vehicle* kit = me->GetVehicleKit();
            if (!kit)
                return;

            Unit* seat0 = kit->GetPassenger(0);
            TC_LOG_ERROR("scripts", "lost_isles #457: Flying Bomber %u seat0=%u at waypoint 1%s", me->GetGUID().GetCounter(),
                seat0 ? seat0->GetEntry() : 0, seat0 ? "" : " - seating a summoned Sassy 38928");
            if (seat0)
            {
                _sassyGuid = seat0->GetGUID();
                return;
            }

            if (TempSummon* sassy = me->SummonCreature(NPC_SASSY_BOMBER_PASSENGER, me->GetPositionX(), me->GetPositionY(), me->GetPositionZ(), me->GetOrientation(), TEMPSUMMON_TIMED_DESPAWN, Milliseconds(300000), me->GetPrivateObjectOwner()))
            {
                _sassyGuid = sassy->GetGUID();
                sassy->EnterVehicle(me, 0);
            }
        }

        void SassyTalk(uint8 group)
        {
            Player* player = GetPlayerForEscort();
            Creature* sassy = ObjectAccessor::GetCreature(*me, _sassyGuid);
            if (!sassy)
                if (Vehicle* kit = me->GetVehicleKit())
                    if (Unit* seat0 = kit->GetPassenger(0))
                        sassy = seat0->ToCreature();

            if (sassy && sassy->AI())
                sassy->AI()->Talk(group, player);
        }
    };

    // Sassy Hardwrench 38928 on the rope ladder of the static Flying Bomber at the Lost Caldera (accessory of 371833, mask
    // 16384): when Volcanoth dies she yells "$n, come on! Get over here!!!" to the player who killed him (wiki Volcanoth!
    // "On victory"; text 38928/0, BT 38908, TDB; TextRange 5 by LI-Q2). Volcanoth stands in 8192 and Sassy in 16384, so
    // neither can find the other, and by the time a death action runs the credited players have already flipped to 16384
    // (L4 EB3). So she calls them herself: once a second she looks over the map's players and calls each one within 250 yd
    // (the cave; Volcanoth lies ~76 yd from her) who has 24958 complete and was not called in the last 5 minutes - within a
    // second of the kill (walk LW5: a line-of-sight trigger only fired once the player came within ~100 yd). A personal
    // text reaches the player whatever his phase. The Sassy who rides a personal 25023 bomber never calls: her bomber is a
    // summon, and its rider has 24958 rewarded anyway. Ours: the trigger.
    struct lovolc_npc_sassy_bomber : public ScriptedAI
    {
        lovolc_npc_sassy_bomber(Creature* creature) : ScriptedAI(creature), _scanTimer(1000) { }

        void MoveInLineOfSight(Unit* /*who*/) override { }

        void UpdateAI(uint32 diff) override
        {
            if (_scanTimer > diff)
            {
                _scanTimer -= diff;
                return;
            }
            _scanTimer = 1000;

            Unit* bomber = me->GetVehicleBase();
            if (!bomber || bomber->IsSummon())
                return;

            time_t const now = time(nullptr);
            Map::PlayerList const& players = me->GetMap()->GetPlayers();
            for (Map::PlayerList::const_iterator itr = players.begin(); itr != players.end(); ++itr)
            {
                Player* player = itr->GetSource();
                if (!player || !player->IsAlive() || player->GetQuestStatus(QUEST_VOLCANOTH) != QUEST_STATUS_COMPLETE ||
                    player->GetExactDist2d(me) > 250.0f)
                    continue;

                auto called = _called.find(player->GetGUID());
                if (called != _called.end() && now < called->second + 5 * MINUTE)
                    continue;

                _called[player->GetGUID()] = now;
                Talk(SASSY_TEXT_GET_OVER_HERE, player);
            }
        }

    private:
        uint32 _scanTimer;
        std::map<ObjectGuid, time_t> _called;
    };

    // Sassy Hardwrench 38928 (quest 25023 "Old Friends" giver, also the bomber's seat-0 passenger).
    // On accept the player gets the hearthstone bind (73135) and a personal Flying Bomber.
    class lovolc_npc_izzy_airplane : public CreatureScript
    {
    public:
        lovolc_npc_izzy_airplane() : CreatureScript("npc_izzy_airplane") { }

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new lovolc_npc_sassy_bomber(creature);
        }

        bool OnQuestAccept(Player* player, Creature* creature, Quest const* quest) override
        {
            if (quest->GetQuestId() != QUEST_OLD_FRIENDS)
                return false;

            player->CastSpell(player, SPELL_OLD_FRIENDS_BIND, true);

            // Summoned by the player so that it shares the player's phase; the 38928 accessory
            // (vehicle_template_accessory) joins seat 0 by itself. Private to him (L5 F17, coverage): other players neither
            // see his bomber nor its Sassy, so nobody else can take 25023 from a Sassy flying away; the accessory and a Sassy
            // seated by EnsureSassy are private to the same player (core 84609bcfb; EnsureSassy passes the owner on).
            if (TempSummon* bomber = player->SummonCreature(NPC_FLYING_BOMBER, creature->GetPositionX(), creature->GetPositionY(), creature->GetPositionZ(), creature->GetOrientation(), TEMPSUMMON_MANUAL_DESPAWN, 0ms, player->GetGUID()))
                player->EnterVehicle(bomber, 1);

            return false;
        }
    };

    // Kilag Gorefang 39066 (quest 25100 "Let's Ride"): the player rides Bastia 39152; Bastia's SmartAI
    // (passenger boarded -> waypoint path 39152, 37 points, despawn at the end) runs the trip.
    class lovolc_npc_killag_2 : public CreatureScript
    {
    public:
        lovolc_npc_killag_2() : CreatureScript("npc_killag_2") { }

        bool OnQuestAccept(Player* player, Creature* creature, Quest const* quest) override
        {
            if (quest->GetQuestId() != QUEST_LETS_RIDE)
                return false;

            if (TempSummon* bastia = player->SummonCreature(NPC_BASTIA, player->GetPositionX(), player->GetPositionY(), player->GetPositionZ(), player->GetOrientation(), TEMPSUMMON_MANUAL_DESPAWN))
            {
                player->EnterVehicle(bastia, 0);
                if (creature->AI())
                    creature->AI()->Talk(0, player);

                // #438 run 1 (build 4, leg L19): boarding inside the summon call fires Bastia's SmartAI
                // "passenger boarded -> start path 39152" BEFORE her first Creature::Update, and that update runs
                // SmartAI::JustAppeared() (SmartAI.cpp:589-603), which resets mEscortState - she stopped at
                // waypoint 1 with the player on her back. Re-start the path once that first update has happened.
                EnsureBastiaPath(player, bastia->GetGUID(), 0);
            }

            return false;
        }

    private:
        // Polls every 500 ms for up to 6 s: once Bastia carries the player but is no longer escorting, the
        // JustAppeared reset has happened - start the path again (same path/run flag as her SAI row 0).
        static void EnsureBastiaPath(Player* player, ObjectGuid bastiaGuid, uint32 tries)
        {
            player->m_Events.Schedule(500, [player, bastiaGuid, tries]()
            {
                Creature* bastia = ObjectAccessor::GetCreature(*player, bastiaGuid);
                if (!bastia || player->GetVehicleBase() != bastia)
                    return;

                if (SmartAI* ai = dynamic_cast<SmartAI*>(bastia->AI()))
                {
                    if (!ai->HasEscortState(SMART_ESCORT_ESCORTING))
                    {
                        ai->StartPath(true, NPC_BASTIA, false, player);
                        return;
                    }
                }

                if (tries < 12)
                    EnsureBastiaPath(player, bastiaGuid, tries + 1);
            });
        }
    };

    // Mine Cart 39341 (quest 25184 "Wild Mine Cart Ride" giver): the player (and his labor-mine followers Greely, Ace,
    // Izzy and Gobber, if any) ride the Mine Cart vehicle 39329 down its 13-point path.
    class lovolc_npc_chariot : public CreatureScript
    {
    public:
        lovolc_npc_chariot() : CreatureScript("npc_Chariot") { }

        bool OnQuestAccept(Player* player, Creature* creature, Quest const* quest) override
        {
            if (quest->GetQuestId() == QUEST_WILD_MINE_CART_RIDE)
                StartRide(player, creature);

            return false;
        }

        // L6 F15: a player who lost the ride (logout, death or a teleport on the track) has the quest in his log and the
        // cart offered him nothing (menu 11195 has no option; no '!' with the quest taken), so only abandoning brought the
        // cart back. Talking to the cart with 25184 incomplete puts him in a new one (ours: retail's 73766 "Abandon Quest
        // Check" is an orphan and no option text was sniffed).
        bool OnGossipHello(Player* player, Creature* creature) override
        {
            if (player->GetQuestStatus(QUEST_WILD_MINE_CART_RIDE) != QUEST_STATUS_INCOMPLETE || player->GetVehicle() ||
                !player->IsAlive())
                return false;

            player->PlayerTalkClass->SendCloseGossip();
            StartRide(player, creature);
            return true;
        }

    private:
        static void StartRide(Player* player, Creature* creature)
        {
            // A cart left behind by an earlier ride of this player (still rolling to the end) goes first.
            std::list<Creature*> oldCarts;
            creature->GetCreatureListWithEntryInGrid(oldCarts, NPC_MINE_CART_VEHICLE, 400.0f);
            for (Creature* old : oldCarts)
                if (TempSummon* summon = old->ToTempSummon())
                    if (summon->GetSummonerGUID() == player->GetGUID())
                        summon->DespawnOrUnsummon();

            TempSummon* cart = player->SummonCreature(NPC_MINE_CART_VEHICLE, creature->GetPositionX(), creature->GetPositionY(), creature->GetPositionZ(), creature->GetOrientation(), TEMPSUMMON_MANUAL_DESPAWN);
            if (!cart)
                return;

            cart->AddUnitState(UNIT_STATE_IGNORE_PATHFINDING);
            player->EnterVehicle(cart, 0);

            std::list<Unit*> followers;
            for (Unit* controlled : player->m_Controlled)
                if (controlled->GetTypeId() == TYPEID_UNIT)
                    switch (controlled->GetEntry())
                    {
                        case NPC_FOLLOWER_GREELY:
                        case NPC_FOLLOWER_ACE:
                        case NPC_FOLLOWER_ACE_RESUMMONED:
                        case NPC_FOLLOWER_IZZY:
                        case NPC_FOLLOWER_IZZY_RESUMMONED:
                        case NPC_FOLLOWER_GOBBER:
                        case NPC_FOLLOWER_GOBBER_RESUMMONED:
                            followers.push_back(controlled);
                            break;
                        default:
                            break;
                    }

            // Seats 1-4 (VehicleSeat 7626-7629) are the back seats.
            int8 seat = 1;
            for (Unit* follower : followers)
            {
                if (seat > 4)
                    break;
                follower->EnterVehicle(cart, seat++);
            }

            // #438 lead: queue the escort start; a Start() here is wiped by the cart's first-update
            // npc_escortAI::JustAppeared() (ScriptedEscortAI.cpp:159-173). See lovolc_npc_chariot2::SetGUID.
            if (cart->AI())
                cart->AI()->SetGUID(player->GetGUID(), 1);
        }
    };

    // Mine Cart vehicle 39329, script_waypoint 39329 (13 rows).
    struct lovolc_npc_chariot2 : public npc_escortAI
    {
        lovolc_npc_chariot2(Creature* creature) : npc_escortAI(creature)
        {
            SetDespawnAtFar(false);
        }

        void OnCharmed(bool /*apply*/) override { }
        void AttackStart(Unit* /*who*/) override { }
        void EnterCombat(Unit* /*who*/) override { }
        void EnterEvadeMode(EvadeReason /*why*/) override { }

        // id 1: start the ride for this player (queued by lovolc_npc_chariot::OnQuestAccept).
        void SetGUID(ObjectGuid guid, int32 id) override
        {
            if (id == 1)
                _pendingStart = guid;
        }

        void UpdateEscortAI(uint32 /*diff*/) override
        {
            if (!_pendingStart.IsEmpty() && !HasEscortState(STATE_ESCORT_ESCORTING))
            {
                ObjectGuid const playerGuid = _pendingStart;
                _pendingStart.Clear();
                Start(false, true, playerGuid);
            }
        }

        void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
        {
            // Seat 0 (VehicleSeat 7625) carries CAN_CONTROL: boarding charmed the cart to the rider and made his client the
            // cart's mover (Unit::SetCharmedBy, Unit.cpp:16865), and the client's movement overwrites the escort's points, so
            // the cart never rolled (L6 F14; the fault of f97c60585 / _core-issues C158). Take the control back, as
            // zone_ashenvale_vehicles.cpp:285-314 does (plan R5: in the zone script).
            if (Player* player = who->ToPlayer())
            {
                if (!apply)
                    player->SetClientControl(player, true);
                else if (me->GetCharmerGUID() == player->GetGUID())
                    player->SetClientControl(me, false);
                return;
            }

            // Follower copies leaving the cart are not needed any more.
            if (!apply && who->GetTypeId() == TYPEID_UNIT && who->ToCreature()->IsSummon())
                who->ToCreature()->DespawnOrUnsummon();
        }

        void WaypointReached(uint32 pointId) override
        {
            if (pointId != 12)
                return;

            // Only a summoner still sitting in this cart rode it to the end: one who logged out, died or teleported away (and
            // may stand anywhere now, or ride a newer cart) is neither thrown nor credited by this one.
            Player* player = nullptr;
            if (TempSummon* summon = me->ToTempSummon())
                if (Unit* summoner = summon->GetSummoner())
                    if (summoner->GetVehicleBase() == me)
                        player = summoner->ToPlayer();

            if (Vehicle* kit = me->GetVehicleKit())
                kit->RemoveAllPassengers();

            if (Creature* fx = me->SummonCreature(NPC_CAULDRON_TRIGGER, me->GetPositionX(), me->GetPositionY(), me->GetPositionZ(), me->GetOrientation(), TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, Milliseconds(10000)))
            {
                fx->CastSpell(fx, SPELL_CAULDRON_EFFECT_1, true);
                fx->CastSpell(fx, SPELL_CAULDRON_EFFECT_2, true);
            }

            if (player)
            {
                player->GetMotionMaster()->MoveJump(2354.36f, 1943.21f, 24.0f, 20.0f, 20.0f);
                player->KilledMonsterCredit(CREDIT_MINE_CART_RIDDEN);
            }

            me->DespawnOrUnsummon();
        }

    private:
        ObjectGuid _pendingStart;
    };

    // Footbomb Uniform 47956 (quest 25213 "The Slave Pits": "Deliver the footbomb uniform to the Slave Pits", Greely's
    // "Deliver the footbomb uniform to the Slave Pits. Hurry, $n!"; Sassy's reward text "Hobart will get that footbomb
    // uniform converted"). Summoned by 89164 "The Slave Pits: Summon Footbomb Uniform", which the player casts when Greely
    // gives the quest (SAI 38124 id 260): its TARGET_DEST_NEARBY_ENTRY has range "self only" and finds nothing, so the
    // destination stays the caster's own spot (Spell::InitExplicitTargets; SelectImplicitDestDestTargets falls back to it
    // too), then SummonProperties 827 seats him with the ride 89174. Vehicle 1293, seat 9017: the player drives it (CAN_CONTROL), hidden inside, and may leave it with
    // the exit button (VehicleAI dismisses it 5 s later). Delivered (ours): within 15 yd of Sassy at the Slave Pits overlook
    // the player steps out and the uniform goes, next to the converted Ultimate Footbomb Uniform; the same when 25213 is no
    // longer in his log (handed in or abandoned while riding).
    struct lovolc_npc_slave_pits_footbomb_uniform : public VehicleAI
    {
        lovolc_npc_slave_pits_footbomb_uniform(Creature* creature) : VehicleAI(creature), _checkTimer(1000), _ridden(0) { }

        void UpdateAI(uint32 diff) override
        {
            VehicleAI::UpdateAI(diff);

            if (_checkTimer > diff)
            {
                _checkTimer -= diff;
                return;
            }
            _checkTimer = 1000;

            Vehicle* kit = me->GetVehicleKit();
            Unit* passenger = kit ? kit->GetPassenger(0) : nullptr;
            Player* player = passenger ? passenger->ToPlayer() : nullptr;
            if (!player)
                return;

            // A leash for a uniform that is only being delivered (walk LW7 M6, ours): the drive from Greely at the lumber yard
            // (2371,1928) to Sassy's overlook (2119,2413), ~550 yd apart, takes about a minute. After 3 minutes in it, or
            // once the distances to those two ends add up to more than 750 yd (up to ~250 yd off the road), the player is
            // set out and VehicleAI dismisses the uniform.
            _ridden += 1000;
            float const fromPits = me->GetDistance2d(2119.13f, 2413.57f);
            float const fromYard = me->GetDistance2d(2371.0f, 1928.0f);

            QuestStatus const status = player->GetQuestStatus(QUEST_THE_SLAVE_PITS);
            if (status == QUEST_STATUS_NONE || status == QUEST_STATUS_REWARDED || me->FindNearestCreature(NPC_SASSY_HARDWRENCH, 15.0f) ||
                _ridden >= 3 * MINUTE * IN_MILLISECONDS || fromPits + fromYard > 750.0f)
                player->ExitVehicle();
        }

    private:
        uint32 _checkTimer;
        uint32 _ridden;
    };

    // Good-bye, Sweet Oil Explosion Controller Bunny 39383 (quest 25207): summoned at the player by 73888 when he presses
    // the Big Red Button (GO 205061 SAI id 1). It sets the KTC oil platform off: the three sourced explosion spells 73904,
    // 73890, 73891 ("Good-bye, Sweet Oil: Explosions 01-03", orphans until now; DBC) go off over about 8 s at the gigantic
    // bunnies on the platform (L6 E7; the timing and the spots are ours). 73888 lasts 10 s.
    enum LovolcSweetOil
    {
        SPELL_SWEET_OIL_EXPLOSIONS_01       = 73904,
        SPELL_SWEET_OIL_EXPLOSIONS_02       = 73890,
        SPELL_SWEET_OIL_EXPLOSIONS_03       = 73891
    };

    struct lovolc_npc_sweet_oil_explosion_controller : public ScriptedAI
    {
        lovolc_npc_sweet_oil_explosion_controller(Creature* creature) : ScriptedAI(creature) { }

        void IsSummonedBy(Unit* /*summoner*/) override
        {
            static uint32 const sequence[] = { SPELL_SWEET_OIL_EXPLOSIONS_01, SPELL_SWEET_OIL_EXPLOSIONS_02, SPELL_SWEET_OIL_EXPLOSIONS_03,
                SPELL_SWEET_OIL_EXPLOSIONS_01, SPELL_SWEET_OIL_EXPLOSIONS_02, SPELL_SWEET_OIL_EXPLOSIONS_03 };

            uint32 delay = 500;
            for (uint32 spellId : sequence)
            {
                _scheduler.Schedule(Milliseconds(delay), [this, spellId](TaskContext /*context*/)
                {
                    DoCast(me, spellId, true);
                });
                delay += 1500;
            }
        }

        void AttackStart(Unit* /*who*/) override { }
        void MoveInLineOfSight(Unit* /*who*/) override { }

        void UpdateAI(uint32 diff) override
        {
            _scheduler.Update(diff);
        }

    private:
        TaskScheduler _scheduler;
    };

    // 73904 / 73890 / 73891: TARGET_DEST_NEARBY_ENTRY, whose conditions (SQL) name the gigantic bunnies 39375. The nearby
    // search only ever returns the closest one, so every blast would land on one spot: pick one of the platform's bunnies
    // at random instead (ours). 250 yd from the button reach all 14 (the farthest, 375315, is ~219 yd away).
    class lovolc_spell_sweet_oil_explosion : public SpellScript
    {
        PrepareSpellScript(lovolc_spell_sweet_oil_explosion);

        void PickBunny(WorldObject*& target)
        {
            Unit* caster = GetCaster();
            if (!caster)
                return;

            std::list<Creature*> bunnies;
            caster->GetCreatureListWithEntryInGrid(bunnies, NPC_GIGANTIC_BUNNY, 250.0f);
            if (!bunnies.empty())
                target = Trinity::Containers::SelectRandomContainerElement(bunnies);
        }

        void Register() override
        {
            OnObjectTargetSelect += SpellObjectTargetSelectFn(lovolc_spell_sweet_oil_explosion::PickBunny, EFFECT_0, TARGET_DEST_NEARBY_ENTRY);
        }
    };

    // Ultimate Footbomb Uniform 39598 (quest 25251, summoned by the 39592 spellclick 73991 at the Slave Pits): straying
    // from the fight warns the rider and takes the suit after about 15 s (comment 2013-12-25 [+6]: "a message that you need
    // to return to the Slave Pits if you stray too far, and you get about 15-20 seconds before you lose the suit"; the DBC
    // has 69513 "Out of Bounds Exit Controller" for it, orphan). Allowed: the Slave Pits 4956 and the Gallywix Docks 4954,
    // the two areas the quest is played in (adjacent). The rider also steps out once 25251 has left his log (handed in -
    // the reward 74916 removes only his own 73989 - or abandoned). Ours: the warning's wording and the plain exit (the
    // involuntary-exit spells 74016 / 74017 are not used); VehicleAI dismisses the suit 5 s later as before.
    enum LovolcUniformLeash
    {
        AREA_GALLYWIX_DOCKS                 = 4954,
        AREA_SLAVE_PITS                     = 4956,
        UNIFORM_TEXT_OUT_OF_BOUNDS          = 0,
        UNIFORM_LEASH_MS                    = 15000
    };

    struct lovolc_npc_ultimate_footbomb_uniform : public VehicleAI
    {
        lovolc_npc_ultimate_footbomb_uniform(Creature* creature) : VehicleAI(creature), _checkTimer(1000), _outside(0) { }

        void UpdateAI(uint32 diff) override
        {
            VehicleAI::UpdateAI(diff);

            if (_checkTimer > diff)
            {
                _checkTimer -= diff;
                return;
            }
            uint32 const elapsed = 1000 + (diff - _checkTimer);
            _checkTimer = 1000;

            Vehicle* kit = me->GetVehicleKit();
            Unit* passenger = kit ? kit->GetPassenger(0) : nullptr;
            Player* player = passenger ? passenger->ToPlayer() : nullptr;
            if (!player)
            {
                _outside = 0;
                return;
            }

            QuestStatus const status = player->GetQuestStatus(QUEST_FINAL_CONFRONTATION);
            if (status == QUEST_STATUS_NONE || status == QUEST_STATUS_REWARDED)
            {
                player->ExitVehicle();
                return;
            }

            uint32 const area = player->GetAreaId();
            if (area == AREA_GALLYWIX_DOCKS || area == AREA_SLAVE_PITS)
            {
                _outside = 0;
                return;
            }

            if (!_outside)
                Talk(UNIFORM_TEXT_OUT_OF_BOUNDS, player);

            _outside += elapsed;
            if (_outside >= UNIFORM_LEASH_MS)
            {
                _outside = 0;
                player->ExitVehicle();
            }
        }

    private:
        uint32 _checkTimer;
        uint32 _outside;
    };

    // 73429 "Parachute" (feather fall, no duration): given on leaving the Pride of Kezan (25066, LI-Q2's spell_linked_spell
    // -73427) and by the login below. Nothing took it off: after an exit on the ground or in the water the player kept
    // floating (walk LW6). It now goes once he stands on the ground or swims (checked every 0.5 s for up to 3 minutes; ours).
    class lovolc_aura_parachute : public AuraScript
    {
        PrepareAuraScript(lovolc_aura_parachute);

        static void WatchLanding(Player* player, uint32 tries)
        {
            player->m_Events.Schedule(500, [player, tries]()
            {
                if (!player->HasAura(SPELL_PARACHUTE))
                    return;

                // Seated again (a login re-seat such as LI-C1's 14243 cyclone): keep watching and test the landing once he is
                // off the seat; the 3-minute cap still takes it off (delta review W2).
                if (player->GetVehicle())
                {
                    if (tries >= 360)
                        player->RemoveAurasDueToSpell(SPELL_PARACHUTE);
                    else
                        WatchLanding(player, tries + 1);
                    return;
                }

                float const ground = player->GetMap()->GetHeight(player->GetPhaseMask(), player->GetPositionX(), player->GetPositionY(),
                    player->GetPositionZ() + 2.0f, true, 500.0f);
                if (player->IsInWater() || (ground > INVALID_HEIGHT && player->GetPositionZ() - ground < 1.5f) || tries >= 360)
                {
                    player->RemoveAurasDueToSpell(SPELL_PARACHUTE);
                    return;
                }

                WatchLanding(player, tries + 1);
            });
        }

        void AfterApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
        {
            if (Player* player = GetTarget()->ToPlayer())
                WatchLanding(player, 0);
        }

        void Register() override
        {
            AfterEffectApply += AuraEffectApplyFn(lovolc_aura_parachute::AfterApply, EFFECT_0, SPELL_AURA_FEATHER_FALL, AURA_EFFECT_HANDLE_REAL);
        }
    };

    // Logging in on map 648 (Kezan / the Lost Isles; walk LW6, LW7):
    //  - in the air (a relog or disconnect while flying the Pride of Kezan 25066 or the Old Friends bomber: the position is
    //    saved where the vehicle was, and the parachute of the exit is never saved): he gets the Parachute 73429 and floats
    //    down instead of falling to his death, as LI-C1 does for the cyclone (ours: more than 10 yd above the ground);
    //  - with Wild Mine Cart Ride 25184 still open (the ride was lost): a system message sends him back to the Mine Cart at
    //    the top of the track, where talking to it starts a new ride (ours: wording; no sourced line).
    class lovolc_player_lost_isles_login : public PlayerScript
    {
    public:
        lovolc_player_lost_isles_login() : PlayerScript("lovolc_player_lost_isles_login") { }

        void OnLogin(Player* player) override
        {
            if (player->GetMapId() != MAP_LOST_ISLES)
                return;

            if (!player->GetVehicle() && !player->IsInWater())
            {
                float const ground = player->GetMap()->GetHeight(player->GetPhaseMask(), player->GetPositionX(), player->GetPositionY(),
                    player->GetPositionZ(), true, 500.0f);
                if (ground > INVALID_HEIGHT && player->GetPositionZ() - ground > 10.0f)
                    player->CastSpell(player, SPELL_PARACHUTE, true);
            }

            if (player->GetZoneId() == ZONE_LOST_ISLES && player->GetQuestStatus(QUEST_WILD_MINE_CART_RIDE) == QUEST_STATUS_INCOMPLETE)
                ChatHandler(player->GetSession()).SendSysMessage("Your mine cart is gone. Talk to the Mine Cart at the top of the track to ride again.");
        }
    };

    // Trade Prince Gallywix 39582 (quest 25251 "Final Confrontation"). The fight starts when a player
    // in the Ultimate Footbomb Uniform (vehicle 39598) comes close; a lethal blow does not kill him,
    // it ends the fight, gives the credit and plays the surrender dialogue with Thrall.
    struct lovolc_npc_prince : public ScriptedAI
    {
        lovolc_npc_prince(Creature* creature) : ScriptedAI(creature), _started(false), _ended(false), _holding(false), _holdTime(0), _spellTimer(5000) { }

        void Reset() override
        {
            scheduler.CancelAll();
            _started = false;
            _ended = false;
            _holding = false;
            _holdTime = 0;
            _spellTimer = 5000;
            // The surrender sets faction 35, and this core's respawn reuses the creature without UpdateEntry (Creature.cpp
            // Respawn; the faction is set only in UpdateEntry, :524): give him his template faction back on every reset and
            // respawn, or the next player finds a friendly Prince nobody can fight (walk LW7 B1).
            me->SetFaction(me->GetCreatureTemplate()->faction);
            StopThrall();
            SchedulePreFight();
        }

        void MoveInLineOfSight(Unit* who) override
        {
            if ((_started && !_holding) || _ended || !who || !me->IsWithinDistInMap(who, 40.0f))
                return;

            Player* player = who->GetCharmerOrOwnerPlayerOrPlayerItself();
            if (!player)
                return;

            Unit* base = who->GetTypeId() == TYPEID_PLAYER ? who->GetVehicleBase() : who;
            if (!base || base->GetEntry() != NPC_ULTIMATE_FOOTBOMB_UNIFORM_VEH)
                return;

            // The fight is on hold (its players are out of their uniforms or away, user ruling): a uniform coming back picks
            // it up where it stopped, health and all.
            if (_holding)
            {
                _holding = false;
                _holdTime = 0;
                me->GetThreatManager().AddThreat(base, 1.0f);
                AttackStart(base);
                return;
            }

            _started = true;
            Talk(PRINCE_TEXT_ARRIVAL, player);
            // Out of the sparring with Thrall: what Thrall dealt before must not keep the Prince on him. The fight target
            // is the uniform: its rider sits in seat 7638 (PASSENGER_NOT_SELECTABLE), so his own threat entry is offline
            // (walk LW7 W1).
            me->GetThreatManager().ResetAllThreat();
            me->GetThreatManager().AddThreat(base, 1.0f);
            AttackStart(base);

            // Thrall (39594) stands next to the Prince and is "locked in combat" with him (Wowpedia, Final Confrontation).
            // Both are static spawns, so no line-of-sight move ever made Thrall engage: he only stood and watched.
            if (Creature* thrall = me->FindNearestCreature(NPC_THRALL_GALLYWIX_DOCKS, 60.0f))
                if (thrall->IsAIEnabled && !thrall->IsInCombat())
                    thrall->AI()->AttackStart(me);
        }

        void DamageTaken(Unit* attacker, uint32& damage) override
        {
            if (_ended)
            {
                damage = 0;
                return;
            }

            // Thrall's blows (and any other NPC's) never take the Prince below 10%: the player in the uniform finishes
            // him and gets the credit. While they only spar (no uniformed player yet) Thrall keeps him above 90%, so the
            // player still meets him nearly whole.
            if (attacker && !attacker->GetCharmerOrOwnerPlayerOrPlayerItself())
            {
                // On hold (no player to fight) Thrall's blows do nothing: the players find him as they left him.
                if (_holding)
                {
                    damage = 0;
                    return;
                }

                uint32 const floorHp = me->CountPctFromMaxHealth(_started ? 10 : 90);
                damage = me->GetHealth() > floorHp ? std::min<uint32>(damage, me->GetHealth() - floorHp) : 0;
                return;
            }

            if (damage < me->GetHealth())
                return;

            damage = 0;
            _ended = true;
            me->SetFaction(35);
            me->CombatStop(true);
            me->GetThreatManager().ClearAllThreat();
            StopThrall();

            if (attacker)
                if (Player* killer = attacker->GetCharmerOrOwnerPlayerOrPlayerItself())
                {
                    killer->KilledMonsterCredit(CREDIT_TRADE_PRINCE_DEALT_WITH);

                    // His group shares the credit as for a kill (walk LW7 M5): members on the map within 80 yd, in a
                    // uniform or not.
                    if (Group* group = killer->GetGroup())
                        for (GroupReference* ref = group->GetFirstMember(); ref; ref = ref->next())
                            if (Player* member = ref->GetSource())
                                if (member != killer && member->IsInMap(me) && member->IsAlive() && me->IsWithinDistInMap(member, 80.0f))
                                    member->KilledMonsterCredit(CREDIT_TRADE_PRINCE_DEALT_WITH);
                }

            // Anyone else still in a uniform close by gets the credit too.
            Map::PlayerList const& players = me->GetMap()->GetPlayers();
            for (Map::PlayerList::const_iterator itr = players.begin(); itr != players.end(); ++itr)
                if (Player* player = itr->GetSource())
                    if (player->IsAlive() && me->IsWithinDistInMap(player, 80.0f))
                        if (Unit* base = player->GetVehicleBase())
                            if (base->GetEntry() == NPC_ULTIMATE_FOOTBOMB_UNIFORM_VEH)
                                player->KilledMonsterCredit(CREDIT_TRADE_PRINCE_DEALT_WITH);

            ScheduleSurrender();
        }

        void UpdateAI(uint32 diff) override
        {
            scheduler.Update(diff);

            if (_ended)
                return;

            if (!UpdateVictim())
                return;

            // Sparring with Thrall before anyone comes: blows only, no abilities or yells.
            if (!_started)
            {
                DoMeleeAttackIfReady();
                return;
            }

            // Once the fight is on, the Prince fights the players: Thrall's blows add threat (up to a hit worth 90 % of
            // the Prince's health), so his threat is zeroed every update and, if he still holds the victim, the Prince
            // turns back to a player on his list (review round 1, W1). Only Thrall left (the player died or left): the
            // fight resets instead of going on between the two NPCs, and the next player in a uniform starts it again.
            // The target is always a uniform (LW7 W1: its hidden rider's own entry is offline). A player out of his suit is
            // never the Prince's target (smoke triage 5, user ruling: the fight pauses when a player loses the uniform):
            // his threat entry and Thrall's are zeroed every update, and with no uniform left the fight holds below.
            std::vector<Unit*> npcs;
            std::vector<Unit*> unsuited;
            Unit* playerTarget = nullptr;
            for (ThreatReference const* ref : me->GetThreatManager().GetUnsortedThreatList())
                if (Unit* victim = ref->GetVictim())
                {
                    if (victim->GetEntry() == NPC_ULTIMATE_FOOTBOMB_UNIFORM_VEH && victim->IsAlive())
                    {
                        if (!playerTarget)
                            playerTarget = victim;
                    }
                    else if (Unit* base = victim->GetVehicleBase())
                    {
                        // A rider's own (offline) entry: his uniform is the target.
                        if (!playerTarget && base->GetEntry() == NPC_ULTIMATE_FOOTBOMB_UNIFORM_VEH && base->IsAlive())
                            playerTarget = base;
                    }
                    else if (victim->GetCharmerOrOwnerPlayerOrPlayerItself())
                        unsuited.push_back(victim);
                    else
                        npcs.push_back(victim);
                }

            for (Unit* player : unsuited)
                me->GetThreatManager().ResetThreat(player);

            // User ruling (2026-12-01): the Prince goes back to full health only when the encounter resets, i.e. no engaged
            // player is left. A player thrown out of the uniform (leash, exit, a destroyed suit) or dead while another
            // fights on, or one walking back to the Slave Pits for a new uniform, keeps him as he is: with no target he
            // holds - he goes on trading blows with Thrall, Thrall's damage does nothing, no abilities - until a uniform
            // comes within 40 yd again. Engaged: alive, 25251 incomplete, within 250 yd (the docks and the Slave Pits).
            // Nobody engaged, or 2 minutes on hold: the full reset (evade) as before. Ours: the 250 yd, the 2 minutes.
            if (!playerTarget)
            {
                if (!_holding)
                {
                    _holding = true;
                    _holdTime = 0;
                }
                _holdTime += diff;

                if (_holdTime >= 2 * MINUTE * IN_MILLISECONDS || !AnyEngagedPlayer())
                {
                    EnterEvadeMode();
                    return;
                }

                // On hold he trades blows with Thrall, not with a player out of his suit.
                if (me->GetVictim() && me->GetVictim()->GetCharmerOrOwnerPlayerOrPlayerItself())
                    if (Creature* thrall = me->FindNearestCreature(NPC_THRALL_GALLYWIX_DOCKS, 60.0f))
                    {
                        me->GetThreatManager().AddThreat(thrall, 1.0f);
                        AttackStart(thrall);
                    }

                DoMeleeAttackIfReady();
                return;
            }

            _holding = false;
            _holdTime = 0;

            for (Unit* npc : npcs)
                me->GetThreatManager().ResetThreat(npc);

            if (me->GetVictim() != playerTarget && (!me->GetVictim() || me->GetVictim()->GetEntry() != NPC_ULTIMATE_FOOTBOMB_UNIFORM_VEH))
            {
                me->GetThreatManager().AddThreat(playerTarget, 1.0f);
                AttackStart(playerTarget);
            }

            if (_spellTimer <= diff)
            {
                // Each ability with its own lines (wiki Final Confrontation; walk LW7 M2): Revenue Stream the moolah /
                // so-money lines, Unload Toxic Assets the toxic lines, Downsizing the downsizing lines. You're Fired and
                // Call A Meeting have no text rows here, so they are cast without a yell.
                switch (urand(0, 4))
                {
                    case 0:
                        me->CastSpell(me->GetVictim(), SPELL_PRINCE_REVENUE_STREAM, true);
                        Talk(urand(0, 1) ? PRINCE_TEXT_MOOLAH_BACK : PRINCE_TEXT_SO_MONEY);
                        break;
                    case 1:
                        me->CastSpell(me->GetVictim(), SPELL_PRINCE_UNLOAD_TOXIC_ASSETS, true);
                        Talk(urand(0, 1) ? PRINCE_TEXT_TOXIC_UNLOAD : PRINCE_TEXT_TOXIC_SUCKER);
                        break;
                    case 2:
                        me->CastSpell(me->GetVictim(), SPELL_PRINCE_YOURE_FIRED, true);
                        break;
                    case 3:
                        me->CastSpell(me->GetVictim(), SPELL_PRINCE_CALL_A_MEETING, true);
                        break;
                    default:
                        me->CastSpell(me->GetVictim(), SPELL_PRINCE_DOWNSIZING, true);
                        Talk(urand(0, 1) ? PRINCE_TEXT_DOWNSIZING_CARTEL : PRINCE_TEXT_TRIM_FAT);
                        break;
                }
                _spellTimer = 5000;
            }
            else
                _spellTimer -= diff;

            DoMeleeAttackIfReady();
        }

    private:
        void ScheduleSurrender()
        {
            scheduler.Schedule(Milliseconds(2000), [this](TaskContext /*context*/) { Talk(PRINCE_TEXT_UNCLE); });
            scheduler.Schedule(Milliseconds(7000), [this](TaskContext /*context*/) { Talk(PRINCE_TEXT_BEATEN); });
            scheduler.Schedule(Milliseconds(12000), [this](TaskContext /*context*/) { Talk(PRINCE_TEXT_IM_YOUR_GOBLIN); });
            scheduler.Schedule(Milliseconds(15000), [this](TaskContext /*context*/) { ThrallTalk(THRALL_TEXT_THINKS); });
            scheduler.Schedule(Milliseconds(19000), [this](TaskContext /*context*/) { ThrallTalk(THRALL_TEXT_REMAIN_TRADE_PRINCE); });
            scheduler.Schedule(Milliseconds(26000), [this](TaskContext /*context*/) { ThrallTalk(THRALL_TEXT_SEND_REPRESENTATIVE); });
            scheduler.Schedule(Milliseconds(33000), [this](TaskContext /*context*/) { ThrallTalk(THRALL_TEXT_NEW_HOME); });
            scheduler.Schedule(Milliseconds(40000), [this](TaskContext /*context*/) { Talk(PRINCE_TEXT_LONG_LIVE_CARTEL); });
            scheduler.Schedule(Milliseconds(46000), [this](TaskContext /*context*/)
            {
                // Both leave (wiki Final Confrontation: "they both disappear"). They are static spawns: bring them back soon
                // so the next player can do the quest.
                if (Creature* thrall = me->FindNearestCreature(NPC_THRALL_GALLYWIX_DOCKS, 60.0f))
                {
                    thrall->SetRespawnDelay(5);
                    thrall->DespawnOrUnsummon();
                }
                // 5 s (ours; was 30): a late arrival waits for the surrender dialogue only (walk LW7 M5).
                me->SetRespawnDelay(5);
                me->DespawnOrUnsummon();
            });
        }

        // L6 E6b: Thrall is "locked in combat" with the Prince when the player comes down to the docks (quest text; wiki;
        // comment 2014-08-05 "Thrall there, fighting him"). While nobody fights him, the Prince and Thrall trade blows: the
        // Prince stays above 90% (DamageTaken) and Thrall above 80% (creature_sparring_template, SQL), so neither ever
        // falls. A uniformed player coming within 40 yd turns it into the real fight (MoveInLineOfSight). Ours: the
        // health floors and the 5 s restart after a reset or respawn.
        void SchedulePreFight()
        {
            scheduler.Schedule(Seconds(5), [this](TaskContext context)
            {
                if (_started || _ended)
                    return;

                if (me->IsAlive() && !me->IsInCombat() && !me->IsInEvadeMode())
                    if (Creature* thrall = me->FindNearestCreature(NPC_THRALL_GALLYWIX_DOCKS, 30.0f))
                        if (thrall->IsAIEnabled && !thrall->IsInCombat() && !thrall->IsInEvadeMode())
                        {
                            AttackStart(thrall);
                            thrall->AI()->AttackStart(me);
                        }

                context.Repeat(Seconds(5));
            });
        }

        // Thrall leaves the fight when it ends (surrender) or when the Prince resets (the player left or died).
        void StopThrall()
        {
            if (!me->IsInWorld())
                return;

            if (Creature* thrall = me->FindNearestCreature(NPC_THRALL_GALLYWIX_DOCKS, 60.0f))
                if (thrall->IsAIEnabled && thrall->IsInCombat() && thrall->GetVictim() == me)
                    thrall->AI()->EnterEvadeMode();
        }

        void ThrallTalk(uint8 group)
        {
            if (Creature* thrall = me->FindNearestCreature(NPC_THRALL_GALLYWIX_DOCKS, 60.0f))
                if (thrall->AI())
                    thrall->AI()->Talk(group);
        }

        TaskScheduler scheduler;
        bool _started;
        bool _ended;
        bool _holding;
        uint32 _holdTime;
        uint32 _spellTimer;

        bool AnyEngagedPlayer() const
        {
            Map::PlayerList const& players = me->GetMap()->GetPlayers();
            for (Map::PlayerList::const_iterator itr = players.begin(); itr != players.end(); ++itr)
                if (Player* player = itr->GetSource())
                    if (player->IsAlive() && player->GetQuestStatus(QUEST_FINAL_CONFRONTATION) == QUEST_STATUS_INCOMPLETE &&
                        me->IsWithinDistInMap(player, 250.0f))
                        return true;
            return false;
        }
    };
}

void AddSC_lost_isles_volcano()
{
    new creature_script<lovolc_npc_canon_gob>("npc_canon_gob");
    new creature_script<lovolc_npc_oom_isle_gob>("npc_oom_isle_gob");
    new lovolc_npc_ceint();
    new spell_script<lovolc_spell_boot_damage>("spell_boot_damage");
    new spell_script<lovolc_spell_super_booster_rocket_boots>("spell_super_booster_rocket_boots");
    new spell_script<lovolc_spell_rockin_powder_rocket_boots>("spell_lovolc_rockin_powder_rocket_boots");
    new creature_script<lovolc_npc_avion_gob>("npc_avion_gob");
    new lovolc_npc_izzy_airplane();
    new lovolc_npc_killag_2();
    new lovolc_npc_chariot();
    new creature_script<lovolc_npc_chariot2>("npc_Chariot2");
    new creature_script<lovolc_npc_prince>("npc_Prince");
    new creature_script<lovolc_npc_slave_pits_footbomb_uniform>("npc_lovolc_slave_pits_footbomb_uniform");
    new creature_script<lovolc_npc_sweet_oil_explosion_controller>("npc_lovolc_sweet_oil_explosion_controller");
    new creature_script<lovolc_npc_ultimate_footbomb_uniform>("npc_lovolc_ultimate_footbomb_uniform");
    new aura_script<lovolc_aura_parachute>("spell_lovolc_parachute");
    new lovolc_player_lost_isles_login();
    new spell_script<lovolc_spell_sweet_oil_explosion>("spell_lovolc_sweet_oil_explosion");
}

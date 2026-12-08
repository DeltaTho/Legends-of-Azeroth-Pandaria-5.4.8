-- Azshara: Twilight Skies (26388) - the flight of the Spear of Durotar, and the end of its frozen copies.
--
-- With src/server/scripts/Kalimdor/zone_azshara_d2.cpp (transport_azshara_spear_of_durotar and the rest).
--
-- Sourced: the Spear's crew are the creature rows of map 741 "Twilight Highlands Horde Transport" (the passenger map
-- of GO 203626) in phase 236, as in both TDBs (4.4.2 and 12.1.0 agree row for row; they hold three sniffs of the same
-- deck, deduplicated here). Deck parachute click 79418 (both TDBs).
-- Weight 0 for display 328 on the ten bunnies (both TDBs).
-- Ours: which rider the script puts on which vehicle seat and when (see the .cpp); no vehicle_template_accessory row
-- is used, because this core unsummons an accessory whose vehicle has no usable npc_spellclick_spells row and the
-- TDB click rows (cast_flags 0) seat nobody (the cannons' gunners 48535, an accessory in both TDBs, are boarded by
-- the script as well). Left out although both TDBs have it: 42603's second click spell 90102.

-- 1. Script names. 85287 / 85297 are the two phase-236 auras of the flight; 79418 / 94154 the two Parachute Flings.
UPDATE `gameobject_template` SET `ScriptName` = 'transport_azshara_spear_of_durotar' WHERE `entry` = 203626;
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_rampless_debarkation_device' WHERE `entry` = 50368;
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_deck_parachute' WHERE `entry` = 42603;
DELETE FROM `spell_script_names` WHERE `spell_id` IN (79418,94154,85287,85297);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(79418,'spell_azshara_parachute_fling'),
(94154,'spell_azshara_parachute_fling'),
(85287,'spell_azshara_transport_phase_aura'),
(85287,'spell_azshara_transport_phase_aura_aboard'),
(85297,'spell_azshara_transport_phase_aura');

-- A phase aura that outlives a logout would leave the player in phase 236 away from the ship (ours).
DELETE FROM `spell_custom_attribute` WHERE `spell` IN (85287,85297) AND `attribute` = 'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB';
INSERT INTO `spell_custom_attribute` (`spell`,`attribute`,`comment`) VALUES
(85287,'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB','Transport Phase Aura (Spear of Durotar, phase 236)'),
(85297,'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB','Load Screen Phase Aura (Spear of Durotar, phase 236)');

-- 2. The crew: static passengers of the Spear (positions are deck offsets). Guids from section D2's range.
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 4103500 AND 4103517;
DELETE FROM `creature` WHERE `guid` BETWEEN 4103500 AND 4103517;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`modelid`,`equipment_id`,
  `position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(4103500,42195,741,0,0,1,1,236,0,0,1, -13.1321, -8.03381,-16.4631,6.19592, 120,0,0),  -- Captain Krazz
(4103501,42243,741,0,0,1,1,236,0,0,0, -17.4878, -4.66261,-15.8017,2.33874, 120,0,0),  -- Fergus Gearchum
(4103502,42300,741,0,0,1,1,236,0,0,0,  11.7952, -5.00109,-16.6006,3.735,   120,0,0),  -- Kor'kron Air Marine (fore)
(4103503,42300,741,0,0,1,1,236,0,0,0, -13.9199, -9.79252,-16.3422,0.767945,120,0,0),  -- Kor'kron Air Marine (aft)
(4103504,42314,741,0,0,1,1,236,0,0,0, -16.1747, -2.35016,-14.9169,2.26893, 120,0,0),  -- Air Defense Cannon (aft)
(4103505,42314,741,0,0,1,1,236,0,0,0,  11.8796, -0.492997,-16.2609,0.837758,120,0,0), -- Air Defense Cannon (fore)
(4103506,42245,741,0,0,1,1,236,0,0,0, -17.8297,-10.5894, -15.7706,3.00197, 120,0,0),  -- Zeppelin Formation Bunny 02
(4103507,42246,741,0,0,1,1,236,0,0,0, -17.8816,-10.278,  -15.7247,3.03687, 120,0,0),  -- Zeppelin Formation Bunny 03
(4103508,42247,741,0,0,1,1,236,0,0,0, -17.7612, -9.97555,-15.6936,2.98451, 120,0,0),  -- Zeppelin Formation Bunny 04
(4103509,42255,741,0,0,1,1,236,0,0,0, -17.8506, -9.56128,-15.7458,3.00197, 120,0,0),  -- Air Support Formation Bunny
(4103510,42267,741,0,0,1,1,236,0,0,0, -17.8958, -8.12408,-15.7388,3.12414, 120,0,0),  -- Garrosh Formation Bunny
(4103511,42576,741,0,0,1,1,236,0,0,0,   3.78204,-1.01867,-17.7696,4.7822,  120,0,0),  -- Drake Rigging Bunny
(4103512,43869,741,0,0,1,1,236,0,0,0,  -2.96676,-3.70849,-17.668, 3.7001,  120,0,0),  -- Zeppelin Explosion Bunny (Large)
(4103513,43868,741,0,0,1,1,236,0,0,0,   9.27824,-12.2987,-16.6006,2.46091, 120,0,0),  -- Zeppelin Explosion Bunny
(4103514,51137,741,0,0,1,1,236,0,0,0,  -2.59354,-7.09101,-17.7034,0,       120,0,0),  -- Horde Zeppelin Sound Bunny (deck)
(4103515,51137,741,0,0,1,1,236,0,0,0,  15.7431, -7.89209, -9.89781,0,      120,0,0),  -- Horde Zeppelin Sound Bunny (bow)
(4103516,45749,741,0,0,1,1,236,0,0,0,   4.40083,-7.27264,-17.765, 3.08923, 120,0,0),  -- Aura Generator Bunny
(4103517,51033,741,0,0,1,1,236,0,0,0,  -9.42649,-1.02529,-15.9907,3.29867, 120,0,0);  -- Deathwing Zeppelin Ride Vehicle

-- 3. These bunnies have two displays of equal weight, 328 and an invisible stalker, and no trigger flag: every second
--    one showed display 328. The trigger flag is not the cure for the vehicles among them: it would swap formation
--    display 27896 (scale 7, which spreads the seats) for the default invisible model. Weight 0 for 328 instead, as
--    both TDBs have it for exactly these ten entries.
UPDATE `creature_template_model` SET `Probability` = 0 WHERE `CreatureDisplayID` = 328
  AND `CreatureID` IN (42245,42246,42247,42255,42267,42576,43868,43869,45749,51033);

-- 4. The deck parachute's click. Both TDBs: 79418 Parachute Fling and 90102 "Squirrel Scrubber Vehicle Aura", the
--    clicker casts both. mop had only 90102. 79418 added; 90102 left out (ours, against both TDBs): it is aura 296
--    SET_VEHICLE_ID 1328 plus a 3 s stun on the clicker, in the tick he boards the Debarkation Device. What retail
--    used it for here is unknown; for the test sheet.
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 42603;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES (42603,79418,1,0);

-- 5. The frozen copies of this flight: 45 world spawns in phase 0, each an actor of the event standing at flight
--    height on the Spear's path with a random-movement flag (z 140 .. 392), sniffed as the ship passed and stored as
--    world rows. Now that the ship carries its own, they go (orchestrator ruling 2026-12-07; the zones' passes are not
--    running). Checked per guid: no path, formation, pool, linked respawn, game event, SmartAI (guid script or
--    target), condition, vehicle accessory or visibility row names any of them; only the ten creature_addon rows.
--    Twilight Highlands (zone 4922, area 5136): 29 rows
DELETE FROM `creature_addon` WHERE `guid` IN (194688,194689,195990,195991,195992,195993,195994,195996,195997,195998,195999,
  196003,196004,196005,196006,196008,196009,196010,196011,196013,196019,196020,196026,196039,196040,196041,196042,196043,196044);
DELETE FROM `creature` WHERE `guid` IN (194688,194689,195990,195991,195992,195993,195994,195996,195997,195998,195999,
  196003,196004,196005,196006,196008,196009,196010,196011,196013,196019,196020,196026,196039,196040,196041,196042,196043,196044)
  AND `id` IN (42205,42207,42241,42243,42245,42246,42247,42254,42255,42257,42258,42267,42314,42320,42576,42603,43868,43869,45749,51033,51137);
--    Wetlands (zone 11, area 2365): 11 rows, and the three Krazzworks Sky Marshalls 48535 of the same frame (review
--    round 1): the gunners of the deck cannons (both TDBs: accessory 42314 -> 48535 seat 0), two of them on the exact
--    points of cannons 196024 / 196028. The entry's other spawns are passengers of maps 762 / 763 and stay.
DELETE FROM `creature_addon` WHERE `guid` IN (195995,196002,196007,196014,196015,196016,196017,196018,196021,196024,196028,196025,196027,196029);
DELETE FROM `creature` WHERE `guid` IN (195995,196002,196007,196014,196015,196016,196017,196018,196021,196024,196028)
  AND `id` IN (42204,42206,42314,42519,42561,42566,42567,42568,42577,50369);
DELETE FROM `creature` WHERE `guid` IN (196025,196027,196029) AND `id` = 48535 AND `map` = 0;
--    Hillsbrad Foothills (zone 267, area 2397): Garrosh's Airship and Garrosh Hellscream
DELETE FROM `creature_addon` WHERE `guid` IN (196000,196001);
DELETE FROM `creature` WHERE `guid` IN (196000,196001) AND `id` IN (42268,42277);

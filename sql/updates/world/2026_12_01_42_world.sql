-- Stonetalon Mountains (Horde), S4 / E-1: 26074 Beginning of the End and 26077 Final Delivery - the balloon rides.
-- Zone: stonetalon-mountains
-- Sourced: boarding by right-clicking the Rope Ladder under the parked balloon (comments 2010-11-30, 2011-04-18,
-- 2012-07-21; wiki notes); the DBC summon spells 78347 / 78352 (personal vehicle 42030 / 42037, ride 76646 / 95187);
-- the summon spot = the parked balloon's spot, as the Alliance twin 76645 in both TDBs (1007.7,-422.6,24.1: 6 yd beside
-- and 19.8 yd above its ladder, the same offset as both parked Horde balloons above their ladders).
-- Ours: the spellclick rows and their conditions (no TDB has any), VehicleId 856 / 857 (no source has one: the two
-- unassigned balloon vehicles next to 849 / 854 / 858 / 860, each with a basket seat usable by override for the rider and
-- a seat 8 yd under it, where every parked balloon carries its bomb), the bomb as an accessory, the script.

-- Rope Ladders: right-click summons the personal balloon while the quest is in progress
UPDATE `creature_template` SET `npcflag` = 16777216 WHERE `entry` IN (42029, 41019);   -- was 0

DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 42029 AND `spell_id` = 78347;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 41019 AND `spell_id` = 78352;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(42029, 78347, 3, 0),
(41019, 78352, 3, 0);

-- 41019 is also the ladder of the Alliance quest 25652 at Windshear Crag (spawn 271226); 78352 summons at Mirkfallon Lake,
-- so its click works only beside the lake balloon 41418. The Alliance row (76645) is left to the Alliance pass.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` IN (42029, 41019) AND `SourceEntry` IN (78347, 78352);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 42029, 78347, 0, 0, 9, 0, 26074, 0, 0, 0, 0, 0, '', 'Rope Ladder (fortress) - 78347 only with 26074 Beginning of the End in progress'),
(18, 41019, 78352, 0, 0, 9, 0, 26077, 0, 0, 0, 0, 0, '', 'Rope Ladder - 78352 only with 26077 Final Delivery in progress'),
(18, 41019, 78352, 0, 0, 29, 0, 41418, 30, 0, 0, 0, 0, '', 'Rope Ladder - 78352 only at the Mirkfallon Lake balloon');

-- Where the personal balloon appears: the parked balloon's spot (41987 spawn 271202 / 41418 spawn 272501)
DELETE FROM `spell_target_position` WHERE `id` IN (78347, 78352);
INSERT INTO `spell_target_position` (`id`, `effIndex`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(78347, 0, 1,  902.3, -32.7, 114.5, 0.86),
(78352, 0, 1, 1608.6, 889.5, 148.2, 0.87);

-- The personal balloons: vehicles, flying, scripted
UPDATE `creature_template` SET `VehicleId` = 856, `ScriptName` = 'npc_stonetalon_personal_balloon' WHERE `entry` = 42030;
UPDATE `creature_template` SET `VehicleId` = 857, `ScriptName` = 'npc_stonetalon_personal_balloon' WHERE `entry` = 42037;
DELETE FROM `creature_template_movement` WHERE `CreatureId` IN (42030, 42037);
INSERT INTO `creature_template_movement` (`CreatureId`, `Ground`, `Swim`, `Flight`, `Rooted`, `Chase`, `Random`, `InteractionPauseTimer`) VALUES
(42030, 0, 0, 1, 0, 0, 0, 0),
(42037, 0, 0, 1, 0, 0, 0, 0);

-- The bomb under the basket (seat 1 = 7956 / 7961, 8 yd down, as the parked balloons' bombs); despawns with the balloon
DELETE FROM `vehicle_template_accessory` WHERE `entry` IN (42030, 42037);
INSERT INTO `vehicle_template_accessory` (`entry`, `accessory_entry`, `seat_id`, `minion`, `description`, `summontype`, `summontimer`) VALUES
(42030, 41988, 1, 1, 'Krom''gar Hot Air Balloon (26074) - The Bomb', 8, 0),
(42037, 41988, 1, 1, 'Krom''gar Hot Air Balloon (26077) - The Bomb', 8, 0);

-- The ride auras make the rider invisible (type 7), and in this core an invisible unit sees only what detects its
-- invisibility: the rider would see no creature on the way. The existing camera-ride script hides him server-side instead.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (76646, 95187);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(76646, 'spell_hillsbrad_scene_camera_ride'),
(95187, 'spell_hillsbrad_scene_camera_ride');

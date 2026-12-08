-- Kezan spawns KP-10 / KP-11: the Stable Master at KTC HQ and the villa's decorative Ultimate Bomb.
--
-- KP-10 (position sourced, presence OURS): Beastblast Babblesnaff 68989 (Stable Master; template npcflag 4194433) stands at KTC HQ in every chapter:
-- TDB 12.1 guid 251604 at (-8385.02,1363.22,102.114,3.00471), area 4765, PhaseGroup 558 = 378-384 -> mask 255. Respawn 120 s
-- as TDB. Ours: that a MoP-era NPC stood in 5.4.8 Kezan (the TDB row is a 9.x sniff, VerifiedBuild 45338, 4.4.2 has none; no 5.4.8 source seen; the Lost Isles copies belong to section LS).
-- KP-11 (sourced): the decorative (type 5) Maldy's Falcon 195522 / The Goblin Lisa 195523 / The Ultimate Bomb 195524 stand in
-- retail 378 (TDB 12.1 guid 222544 for the bomb at (-8007.02,1858.76,54.2176)); the lootable copies (195515/195516/195518)
-- are 383. Ours had the falcon decor in 383 only (on top of the loot copy), Lisa decor in 378 only, the bomb missing.
-- The bomb respawns after 7200 s here (TDB 120 s). Decor -> 378-382 (mask 31; 379-382 villa unsniffed, inferred = ours).
DELETE FROM `creature` WHERE `guid`=3151000;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawntimesecs_max`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`npcflag2`,`unit_flags`,`unit_flags2`,`dynamicflags`,`ScriptName`,`walk_mode`,`VerifiedBuild`) VALUES
(3151000,68989,648,4737,4765,1,255,0,0,0,0,-8385.02,1363.22,102.114,3.00471,120,0,0,0,0,0,0,0,0,0,0,0,'',0,45338);
UPDATE `gameobject` SET `phaseMask`=31 WHERE `guid`=168325 AND `id`=195522;
UPDATE `gameobject` SET `phaseMask`=31 WHERE `guid`=216957 AND `id`=195523;
DELETE FROM `gameobject` WHERE `guid`=3151001;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`,`ScriptName`,`VerifiedBuild`) VALUES
(3151001,195524,648,4737,4768,1,31,0,0,-8007.02,1858.76,54.2176,0.104719,0,0,0.0523357,0.99863,7200,255,1,'',15595);

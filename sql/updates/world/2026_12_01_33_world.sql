-- Stonetalon Mountains (Horde), 26063 The Queen and Her Court: Webwinder Hollow spiders (scope D draft, S1)
-- Deepmoss Creeper 4005 carries UNIT_FLAG_STUNNED (0x40000) in mop only (both TDBs 0): 40 creepers shown stunned, Poison fails.
UPDATE `creature_template` SET `unit_flags` = `unit_flags` & ~0x40000 WHERE `entry` = 4005;
-- Deepmoss Webspinner 4006 hangs in the trees (TDB 12.1 and 4.4.2: 13 spawns 20-35 yd up, MovementType 0, one orientation).
-- mop has 4 of them wandering 3 yd in mid-air; the other 9 sniffed ones are added at the TDB 12.1 positions and orientations
-- (respawn 60 s as mop's four; TDB 120). Kept attackable (TDB IMMUNE_TO_PC; ours: the quest's named target, pulled ones drop) (guids 3149003-3149011, S1 range).
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `id` = 4006 AND `guid` IN (272146, 272148, 272177, 273347);
DELETE FROM `creature` WHERE `guid` BETWEEN 3149003 AND 3149011;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `phaseId`, `phaseGroup`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `unit_flags`, `dynamicflags`, `VerifiedBuild`) VALUES
(3149003, 4006, 1, 406, 4930, 1, 1, 0, 0, 0, 0, 527.219, 678.346, 97.5771, 5.61996, 60, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(3149004, 4006, 1, 406, 4930, 1, 1, 0, 0, 0, 0, 482.191, 674.328, 102.065, 5.75038, 60, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(3149005, 4006, 1, 406, 4930, 1, 1, 0, 0, 0, 0, 600.054, 595.58, 110.363, 5.61996, 60, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(3149006, 4006, 1, 406, 4930, 1, 1, 0, 0, 0, 0, 720.302, 501.302, 113.203, 5.61996, 60, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(3149007, 4006, 1, 406, 4930, 1, 1, 0, 0, 0, 0, 730.462, 567.854, 94.5851, 5.61996, 60, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(3149008, 4006, 1, 406, 4930, 1, 1, 0, 0, 0, 0, 516.528, 592.332, 113.485, 5.61996, 60, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(3149009, 4006, 1, 406, 4930, 1, 1, 0, 0, 0, 0, 642.705, 465.943, 106.811, 5.61996, 60, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(3149010, 4006, 1, 406, 4930, 1, 1, 0, 0, 0, 0, 558.811, 443.701, 98.5541, 5.61996, 60, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(3149011, 4006, 1, 406, 4930, 1, 1, 0, 0, 0, 0, 556.596, 373.981, 96.0764, 5.61996, 60, 0, 0, 0, 0, 0, 0, 0, 0, 0);

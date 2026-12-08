-- Ashenvale, Splintertree Post, fix round 1 (review S1 W1, W2, walk W4-W5, M6): the rest of the attack state.
-- 1. Fourteen gameobjects of the import batch of the "Phase 1" gate (guids 183502-183517; the gate is 183507) were left in
--    the normal camp: Debris Pile 001-007 (194813-194819), Fire 001 (194811), Smoke 001 (194812) in the post and five
--    Falling Rocks (194633) in the mine on the x/y of the Falling Rock Bunnies 33948. Neither TDB spawns any of them.
--    Inferred from the batch and the bunny spots: they are the attack state's ("rubble falls from the roof", comment
--    2010-07-09; wiki "the ceiling shows signs of collapse"). 194632 "... Normal Phase Smoke Emitter" (169611) stays.
UPDATE `gameobject` SET `phaseMask` = 2, `phaseId` = 170 WHERE `guid` BETWEEN 183502 AND 183517
   AND `id` IN (194811, 194812, 194813, 194814, 194815, 194816, 194817, 194818, 194819, 194633);

-- 2. The attack state's three overseers 33979 stand still like the rest of the layer (ours; they wandered 3 yd).
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `map` = 1 AND `zoneId` = 331 AND `id` = 33979;

-- 3. Ours: a fifth Raging Ancient 33912. The objective is "Raging Ancients Slain (5)" and the layer had four (respawn
--    300 s); the normal state's two 33688 are in another phaseMask. No source has their spots (no TDB spawns the entry).
--    It stands before the gate on the outer post of the normal state's guard 237684, 45 yd from either tower.
--    Guid 3146013 (S1's range). Choice point: this row.
DELETE FROM `creature` WHERE `guid` = 3146013;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `phaseId`, `phaseGroup`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawntimesecs_max`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `npcflag2`, `unit_flags`, `unit_flags2`, `dynamicflags`, `ScriptName`, `walk_mode`, `VerifiedBuild`) VALUES
(3146013, 33912, 1, 331, 431, 1, 2, 170, 0, 0, 0, 2214.6, -2540.5, 84.4, 0, 300, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, '', 0, 0);

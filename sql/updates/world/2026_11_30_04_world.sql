-- Ashenvale, Splintertree Post, normal state: the living guards can be targeted and fight again; the bodies on the road
-- are the sniffed corpse entry; posed NPCs and triggers stand still (dossier A F-A2, F-A9; dossier G G_03; plan.md S1).
--
-- Sourced (both TDBs, TCPP 4.3.4 sniff): Splintertree Guard 12903 unit_flags 0, 24 spawns, all in the post; 10 Splintertree
--   Guard 56894 (template aura 29266 Permanent Feign Death, unit_flags 0x22040000 in TDB 12.1.0) on the road west of the
--   post; the three Splintertree Overseers 33825 standing on the spots below; everything in the list of block 3 idle.
-- mop: 12903's TEMPLATE carried a body's flags (0x22040010 STUNNED | NOT_SELECTABLE | PREVENT_EMOTES), so all 24 living
--   guards of the post were stunned and could not be selected (their Shoot SmartAI never ran). The road bodies were seven
--   12903 with a per-spawn 29266 addon on seven of the sniffed spots - one (237363) on the very spot of the one 56894 mop has
--   (307695) - and three sniffed spots were empty.
-- After this: guards alive (hostile both ways to the Ashenvale Bowmen 33195 and Raging Ancients 33688 of the normal state:
--   the nearest of those stands 64 yd from a guard, so nothing starts on its own); ten bodies as sniffed.
-- Guids 3146000-3146008 (S1's range). Nothing here is ours except leaving the two patrolling guards (mop paths) alone.

-- 1. Living guards.
UPDATE `creature_template` SET `unit_flags` = 0 WHERE `entry` = 12903;

-- 2. Road bodies: the 12903 copies go, 56894 on the nine missing sniffed spots; the body does not wander.
DELETE FROM `creature_addon` WHERE `guid` IN (237105, 237254, 237257, 237330, 237363, 237365, 237397);
DELETE FROM `creature` WHERE `id` = 12903 AND `guid` IN (237105, 237254, 237257, 237330, 237363, 237365, 237397);
UPDATE `creature_template` SET `unit_flags` = 570687488 WHERE `entry` = 56894;
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `guid` = 307695 AND `id` = 56894;
DELETE FROM `creature` WHERE `guid` BETWEEN 3146000 AND 3146008;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `phaseId`, `phaseGroup`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawntimesecs_max`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `npcflag2`, `unit_flags`, `unit_flags2`, `dynamicflags`, `ScriptName`, `walk_mode`, `VerifiedBuild`) VALUES
(3146000, 56894, 1, 331, 431,  1, 1, 0, 0, 0, 0, 2070.51, -2418.34, 87.1367, 1.50098, 300, 0, 0, 0, 1910, 0, 0, 0, 0, 0, 0, 0, '', 0, 0), -- TDB guid 267020
(3146001, 56894, 1, 331, 431,  1, 1, 0, 0, 0, 0, 2053.12, -2435.54, 88.7933, 1.50098, 300, 0, 0, 0, 1910, 0, 0, 0, 0, 0, 0, 0, '', 0, 0), -- 267022
(3146002, 56894, 1, 331, 431,  1, 1, 0, 0, 0, 0, 2051.46, -2394.59, 87.8249, 1.50098, 300, 0, 0, 0, 1910, 0, 0, 0, 0, 0, 0, 0, '', 0, 0), -- 267023
(3146003, 56894, 1, 331, 431,  1, 1, 0, 0, 0, 0, 2043.17, -2423.3,  88.6391, 1.50098, 300, 0, 0, 0, 1910, 0, 0, 0, 0, 0, 0, 0, '', 0, 0), -- 267024
(3146004, 56894, 1, 331, 431,  1, 1, 0, 0, 0, 0, 2025.42, -2419.55, 89.4583, 1.50098, 300, 0, 0, 0, 1910, 0, 0, 0, 0, 0, 0, 0, '', 0, 0), -- 267025
(3146005, 56894, 1, 331, 431,  1, 1, 0, 0, 0, 0, 2023.91, -2399.12, 88.4063, 1.50098, 300, 0, 0, 0, 1910, 0, 0, 0, 0, 0, 0, 0, '', 0, 0), -- 267026
(3146006, 56894, 1, 331, 2457, 1, 1, 0, 0, 0, 0, 1934.52, -2323.65, 92.6773, 3.38594, 300, 0, 0, 0, 1910, 0, 0, 0, 0, 0, 0, 0, '', 0, 0), -- 267027
(3146007, 56894, 1, 331, 2457, 1, 1, 0, 0, 0, 0, 1925.14, -2337.06, 92.4772, 3.00197, 300, 0, 0, 0, 1910, 0, 0, 0, 0, 0, 0, 0, '', 0, 0), -- 267028
(3146008, 56894, 1, 331, 2457, 1, 1, 0, 0, 0, 0, 1920.76, -2319.92, 92.6945, 1.50098, 300, 0, 0, 0, 1910, 0, 0, 0, 0, 0, 0, 0, '', 0, 0); -- 267029

-- 3. Standing as sniffed (mop: MovementType 1, wander 3, the import default): the 20 Raging Ancient Targets 33697, Draaka
--    33728 (she stands ON the demolisher, z 104.9 over 98.4: wandering walks her off it), the working peons 33766
--    (emote 233), the two Raging Ancients 33688, the Splintertree copy of the Phase 01 bunny 42229.
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0
 WHERE `map` = 1 AND `zoneId` = 331 AND `MovementType` = 1 AND `id` IN (33697, 33728, 33766, 33688);
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `guid` = 354041 AND `id` = 42229;

--    The three overseers stood 21-25 yd from their sniffed spots, wandering.
UPDATE `creature` SET `position_x` = 2485.69, `position_y` = -2485.67, `position_z` = 114.122, `orientation` = 2.16527, `MovementType` = 0, `wander_distance` = 0 WHERE `guid` = 237169 AND `id` = 33825;
UPDATE `creature` SET `position_x` = 2470.32, `position_y` = -2522.6,  `position_z` = 109.536, `orientation` = 3.35526, `MovementType` = 0, `wander_distance` = 0 WHERE `guid` = 237168 AND `id` = 33825;
UPDATE `creature` SET `position_x` = 2424.03, `position_y` = -2486.96, `position_z` = 109.512, `orientation` = 3.40297, `MovementType` = 0, `wander_distance` = 0 WHERE `guid` = 237165 AND `id` = 33825;

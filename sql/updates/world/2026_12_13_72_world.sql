-- The Lost Isles: the remaining same-entry spawns standing on one point, and four single rows. Coverage audit list 6.
-- Rule: of two or three rows of one entry within 1.5 yd that share a phase, the one nearest a TDB 12.1.0 spot stays.
-- Sourced: TDB positions. Ours: the tie-break.
-- Kept on purpose (justified, no SQL): Strand Crabs stay 238 in every phase (TDB 318 rows on 280 spots over all phases; the
--   per-phase TDB counts only show where the sniffer walked); Goblin Zombie and Volcanoth Champion pairs (retail has two
--   spots at those points); the two Bomb-Throwing Monkey patrols starting on one point (L1); Orc Battlesworn 234458 234463
--   234488 and the others of the Lookout camp (each on its own TDB spot, 0.0 yd: retail stands them in pairs); Oomlot Shaman
--   232625 (1.8 yd from a TDB spot); B.C. Eliminators and Oomlot Tribesmen on their TDB spots.
-- Idempotent: every DELETE names guid AND id.

-- Strand Crab 6827: 10 rows of 8 clusters (0.35-1.4 yd)
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 6827 AND `guid` IN (232117,232155,232312,232322,232339,232346,232981,233016,233020,233053));
DELETE FROM `waypoint_data` WHERE `id` IN (232117,232155,232312,232322,232339,232346,232981,233016,233020,233053) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 6827 AND `guid` IN (232117,232155,232312,232322,232339,232346,232981,233016,233020,233053);
-- Jungle Cat 35904: 1.0 and 1.25 yd pairs
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 35904 AND `guid` IN (231387,231389));
DELETE FROM `waypoint_data` WHERE `id` IN (231387,231389) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 35904 AND `guid` IN (231387,231389);
-- Frog 36591: 1.4 yd pair
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 36591 AND `guid` IN (231990));
DELETE FROM `waypoint_data` WHERE `id` IN (231990) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 36591 AND `guid` IN (231990);
-- Rat 4075: 0.9 yd pair
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 4075 AND `guid` IN (231576));
DELETE FROM `waypoint_data` WHERE `id` IN (231576) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 4075 AND `guid` IN (231576);
-- Jungle Panther 40064: 1.4 yd pair
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 40064 AND `guid` IN (233019));
DELETE FROM `waypoint_data` WHERE `id` IN (233019) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 40064 AND `guid` IN (233019);
-- Orc Battlesworn 39044 (Warchief's Lookout, 183): 234490 and 234491 both stand at TDB spot 392476 (5.0 and 2.5 yd); the farther one goes
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 39044 AND `guid` IN (234490));
DELETE FROM `waypoint_data` WHERE `id` IN (234490) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 39044 AND `guid` IN (234490);
-- Oostan Headhunter 38811: 234976 stands exactly on the TDB spot (idle in both TDB rows); 234134 is a waypoint copy starting 2.9 yd
-- beside it (2026_12_12_17 had kept it as a patrol without judging the static: corrected)
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 38811 AND `guid` IN (234134));
DELETE FROM `waypoint_data` WHERE `id` IN (234134) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 38811 AND `guid` IN (234134);
-- Forge 205524 at the Warchief's Lookout: 217365 (mask 65535) and 217390 (mask 16384) at 0.00 yd = two forges in 183. One TDB row.
DELETE FROM `gameobject_addon` WHERE `guid` = 217390;
DELETE FROM `gameobject` WHERE `id` = 205524 AND `guid` = 217390;
-- Kaja'Cola Zero-One 202553 (25110's cans, phase 183): two pairs on one point (0.65 and 1.39 yd); 16 -> 14 (TDB 11).
DELETE FROM `gameobject_addon` WHERE `guid` IN (217077, 217089);
DELETE FROM `gameobject` WHERE `id` = 202553 AND `guid` IN (217077, 217089);

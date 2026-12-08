-- The Lost Isles: wildlife and ambient mobs standing on one point. LI-P / dossier LS 2.1 + 6 (LS-doubles.sql + LS-overlap.sql).
-- Part 1, same entry: doubles.md re-judged phase-aware after the mask file. A row goes when it shares a phase with a kept row
--   of its entry within 5 yd (a stack), or - farther apart - only while the entry is still above its count of retail spots.
--   Pack mobs that retail stands in pairs (SI:7 Assassins / Infiltrators, plants, Orc Battlesworn 39044) are not touched.
--   One Oomlot Shaman 38644 (233832, 1.0 yd from 233386 on the same captive) and four Volcanoth Champions 38850 stacked inside
--   the volcano camp are among them.
-- Part 2, two entries on one point (<= 1.5 yd, shared phase): Poison Spitter / Freezya and Rat / Frog. Where only one of the
--   two has a TDB row within 3 yd the other goes; where both or neither, the higher guid (ours).
-- Sourced: TDB 12.1.0 spots and counts. Ours: the 5 yd / spot-count rule and the tie-break.
-- Idempotent: every DELETE names guid AND id.

-- 4075 Rat: 17 confirmed deletes (stack <=5 yd, or thinning while above the TDB spot count)
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 4075 AND `guid` IN (231006,231066,231159,231432,231933,231942,231944,231948,231986,232008,232286,232426,232569,232572,232574,232575,232594));
DELETE FROM `creature` WHERE `id` = 4075 AND `guid` IN (231006,231066,231159,231432,231933,231942,231944,231948,231986,232008,232286,232426,232569,232572,232574,232575,232594);
-- 6827 Strand Crab: 4 confirmed deletes (stack <=5 yd, or thinning while above the TDB spot count)
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 6827 AND `guid` IN (230944,230991,231016,231435));
DELETE FROM `creature` WHERE `id` = 6827 AND `guid` IN (230944,230991,231016,231435);
-- 35904 Jungle Cat: 10 confirmed deletes (stack <=5 yd, or thinning while above the TDB spot count)
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 35904 AND `guid` IN (230962,231344,231388,232143,232165,232369,232372,232374,232431,232733));
DELETE FROM `waypoint_data` WHERE `id` IN (232733) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 35904 AND `guid` IN (230962,231344,231388,232143,232165,232369,232372,232374,232431,232733);
-- 36591 Frog: 9 confirmed deletes (stack <=5 yd, or thinning while above the TDB spot count)
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 36591 AND `guid` IN (231931,231946,231952,231980,231988,231991,231992,232573,232576));
DELETE FROM `creature` WHERE `id` = 36591 AND `guid` IN (231931,231946,231952,231980,231988,231991,231992,232573,232576);
-- 36719 Pterrordax Scavenger: 2 confirmed deletes (stack <=5 yd, or thinning while above the TDB spot count)
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 36719 AND `guid` IN (231307,234562));
DELETE FROM `waypoint_data` WHERE `id` IN (231307,234562) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 36719 AND `guid` IN (231307,234562);
-- 36721 Island Turtle: 10 confirmed deletes (stack <=5 yd, or thinning while above the TDB spot count)
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 36721 AND `guid` IN (230917,230918,230920,231103,231104,231302,231304,231559,231561,231562));
DELETE FROM `waypoint_data` WHERE `id` IN (230917,230918,230920,231103,231104) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 36721 AND `guid` IN (230917,230918,230920,231103,231104,231302,231304,231559,231561,231562);
-- 38644 Oomlot Shaman: 1 confirmed deletes (stack <=5 yd, or thinning while above the TDB spot count)
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 38644 AND `guid` IN (233832));
DELETE FROM `waypoint_data` WHERE `id` IN (233832) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 38644 AND `guid` IN (233832);
-- 38850 Volcanoth Champion: 4 confirmed deletes (stack <=5 yd, or thinning while above the TDB spot count)
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 38850 AND `guid` IN (234850,234965,234968,235148));
DELETE FROM `creature` WHERE `id` = 38850 AND `guid` IN (234850,234965,234968,235148);
-- 39169 Lost Isles Mail Bird: 9 confirmed deletes (stack <=5 yd, or thinning while above the TDB spot count)
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 39169 AND `guid` IN (233414,233415,233418,233421,233435,233451,233602,233855,235089));
DELETE FROM `waypoint_data` WHERE `id` IN (233414,233415,233418,233421,233435,233451,233602,233855,235089) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 39169 AND `guid` IN (233414,233415,233418,233421,233435,233451,233602,233855,235089);
-- 40064 Jungle Panther: 5 confirmed deletes (stack <=5 yd, or thinning while above the TDB spot count)
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 40064 AND `guid` IN (232970,233001,233047,234676,235315));
DELETE FROM `creature` WHERE `id` = 40064 AND `guid` IN (232970,233001,233047,234676,235315);

-- ===== Part 2: two entries on one point =====
-- 4075: 4
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 4075 AND `guid` IN (231791,232570,232588,233412));
DELETE FROM `waypoint_data` WHERE `id` IN (233412) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 4075 AND `guid` IN (231791,232570,232588,233412);
-- 35896: 10
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 35896 AND `guid` IN (231226,231233,231240,231725,231735,231857,231887,231897,231906,231912));
DELETE FROM `creature` WHERE `id` = 35896 AND `guid` IN (231226,231233,231240,231725,231735,231857,231887,231897,231906,231912);
-- 35897: 22
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 35897 AND `guid` IN (231082,231107,231150,231220,231269,231270,231277,231652,231727,231741,231829,231837,231844,231856,231860,231861,231884,231902,231907,231916,231929,231930));
DELETE FROM `creature` WHERE `id` = 35897 AND `guid` IN (231082,231107,231150,231220,231269,231270,231277,231652,231727,231741,231829,231837,231844,231856,231860,231861,231884,231902,231907,231916,231929,231930);
-- 35929: 1
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 35929 AND `guid` IN (231486));
DELETE FROM `creature` WHERE `id` = 35929 AND `guid` IN (231486);
-- 36591: 5
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 36591 AND `guid` IN (231810,231819,231820,232587,232874));
DELETE FROM `creature` WHERE `id` = 36591 AND `guid` IN (231810,231819,231820,232587,232874);

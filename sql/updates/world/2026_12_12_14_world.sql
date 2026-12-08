-- The Lost Isles, Gallywix Labor Mine entrance (phase 183): one Blastshadow the Brutemaster and one Delicia Whipsnaps.
-- L5 hand-off H-LS2 (25123 Throw It On the Ground!). mop had 4 Blastshadows on 3 spots and 6 Delicias spread over the mine
-- floor, all idle; both TDBs have ONE pair at 1929 1884, sniffed four times (two of the sniffs with a 10 yd random walk).
-- Wowhead comments: "Blastshadow patrols in front of the cave", "walks around the bottom floor, north side".
-- Kept: Blastshadow 371966 (= TDB 394501, 0.0 yd) and Delicia 371884, moved from 1886.2 1892.3 (43 yd away, beside a deleted
-- Blastshadow) to her TDB spot beside him (TDB 394500): L5's dismissal of Delicia looks for her within 40 yd of him.
-- What the player sees: the warlock and his succubus together in front of the cave, strolling within 10 yd.
-- Sourced: the spot, the pair, the 10 yd random walk (TDB 12.1.0). Ours: which mop rows stay. The respawn times are left
-- alone (L5 F4 sets Blastshadow's).
-- Idempotent: DELETEs name guid AND id; absolute UPDATEs.

-- Blastshadow the Brutemaster 39194: three extra copies
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 39194 AND `guid` IN (371967,371968,371969));
DELETE FROM `waypoint_data` WHERE `id` IN (371967,371968,371969) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 39194 AND `guid` IN (371967,371968,371969);
-- Delicia Whipsnaps 39195: five extra copies
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 39195 AND `guid` IN (371847,371848,371849,371852,371853));
DELETE FROM `waypoint_data` WHERE `id` IN (371847,371848,371849,371852,371853) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 39195 AND `guid` IN (371847,371848,371849,371852,371853);
UPDATE `creature` SET `MovementType` = 1, `wander_distance` = 10 WHERE `guid` = 371966 AND `id` = 39194; -- = TDB 394501
UPDATE `creature` SET `position_x` = 1929.39, `position_y` = 1881.67, `position_z` = 173.973, `orientation` = 5.84685, `MovementType` = 1, `wander_distance` = 10 WHERE `guid` = 371884 AND `id` = 39195; -- TDB 394500

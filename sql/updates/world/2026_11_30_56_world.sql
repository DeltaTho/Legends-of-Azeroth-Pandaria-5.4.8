-- Ashenvale (Horde), S6: one of each Ashenvale rare at a time (dossier G P5, draft G_06).
-- Sourced: both TDBs have one spawn of Terrowulf 3792, Rorgish Jowl 10639, Branch Snapper 10641, Mist Howler 10644, Ursol'lok 12037
--   and Su'ura 19908; Oakpaw 10640, Eck'alom 10642, Prince Raze 10647 and Apothecary Falthis 3735 have none in either TDB.
-- Ours: the rule - keep the Cataclysm-era spawn (phaseMask 1) of every rare; where a TDB spot exists and it stands off it, move
--   it there (Rorgish Jowl 99 yd, Branch Snapper 170 yd, Mist Howler 757 yd); the four without a TDB spawn stay where they stand.
--   Respawn 28800 s kept.
-- mop has a classic spawn (phaseMask 65535, some pooled, some on long paths) PLUS an unpooled Cataclysm-era spawn (2xxxxx,
-- phaseMask 1) for most rares, so two can be up at once. Both TDBs have exactly one spawn each where they have one.
-- Keep the Cataclysm-era spawn (ours); delete the rest with addon, path, pool.
-- Respawn stays 28800 s (local, ours: rares are optional; TDB 120 is the sniff default).
-- Deleted: 3792 Terrowulf Packlord 124138 (kept 307860, on the TDB spot); 10639 Rorgish Jowl 41596; 10641 Branch Snapper
-- 123909; 10644 Mist Howler 54485, 54486 (pool 317); 12037 Ursol'lok 40225, 131476, 131477 (pool 1314, mother 1045057;
-- kept 237725, 4.8 yd from the TDB spot); 10640 Oakpaw 124144, 131463 (pool 1306); 10642 Eck'alom 40179; 10647 Prince Raze
-- 41303; 3735 Apothecary Falthis 41889. 19908 Su'ura Swiftarrow (battlemaster, event 19) doubled: 126789 goes, 238107 is
-- on the TDB spot. Lady Vespia 10559 (5 spawns, pool 1305) is named by an Alliance quest: left for the Alliance pass.
DELETE FROM `waypoint_data` WHERE `id` IN (124138,41596,123909,54485,54486,41303);
DELETE FROM `creature_addon` WHERE `guid` IN (124138,41596,123909,54485,54486,41303);
DELETE FROM `pool_creature` WHERE `guid` IN (54485,54486,40225,131476,131477,124144,131463);
DELETE FROM `pool_pool` WHERE `pool_id` IN (317,1314,1306);
DELETE FROM `pool_template` WHERE `entry` IN (317,1314,1306);
-- 1045057 held only pool 1314
DELETE FROM `pool_template` WHERE `entry`=1045057 AND NOT EXISTS (SELECT 1 FROM `pool_pool` WHERE `mother_pool`=1045057);
DELETE FROM `game_event_creature` WHERE `guid`=126789;
DELETE FROM `creature` WHERE `guid` IN (124138,41596,123909,54485,54486,40225,131476,131477,124144,131463,40179,41303,41889,126789)
  AND `id` IN (3792,10639,10641,10644,12037,10640,10642,10647,3735,19908);
-- The kept Cataclysm-era spawns of three rares stand 99 / 170 / 757 yd from the only sniffed spot: move them there (keep their wander).
UPDATE `creature` SET `position_x`=3378.11,`position_y`=-439.738,`position_z`=152.249,`orientation`=4.89198 WHERE `guid`=241066 AND `id`=10639;
UPDATE `creature` SET `position_x`=3050.2,`position_y`=-853.528,`position_z`=194.026,`orientation`=1.23798 WHERE `guid`=241400 AND `id`=10641;
UPDATE `creature` SET `position_x`=3352.04,`position_y`=385.155,`position_z`=3.34203,`orientation`=3.83892 WHERE `guid`=240443 AND `id`=10644;

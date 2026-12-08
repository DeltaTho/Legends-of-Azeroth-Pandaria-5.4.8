-- Run ONCE against the world database (mop_world) after the worldserver has stopped and before it starts on a tree that
-- contains the merge of the fork's playerbot branch (bc7c4bcd4). NOT picked up by the updater; apply it by hand:
--   mysql --host=127.0.0.1 --user=mop --password=mop mop_world < contrib/sync/2026_12_07_rename_applied_updates.sql
--
-- 37 local updates were renamed NAME_world.sql -> NAME_world_local.sql because the fork now ships files with the old names.
-- A database that applied them still lists the old names. Without this, the updater takes the fork's file for a changed
-- copy of ours and our renamed file for a new one (UpdateFetcher: "renamed, but the old file is still there"), and runs
-- both; ours would then run a second time, late, over everything applied since.
-- After it, our files match by name and hash and are skipped, and the fork's files are applied as the new files they are.
--
-- `name` is the primary key, so a second run after the fork's files were applied fails on the first row and changes nothing.

START TRANSACTION;
UPDATE `updates` SET `name`='2026_11_22_00_world_local.sql' WHERE `name`='2026_11_22_00_world.sql';
UPDATE `updates` SET `name`='2026_11_22_01_world_local.sql' WHERE `name`='2026_11_22_01_world.sql';
UPDATE `updates` SET `name`='2026_11_22_02_world_local.sql' WHERE `name`='2026_11_22_02_world.sql';
UPDATE `updates` SET `name`='2026_11_22_03_world_local.sql' WHERE `name`='2026_11_22_03_world.sql';
UPDATE `updates` SET `name`='2026_11_22_04_world_local.sql' WHERE `name`='2026_11_22_04_world.sql';
UPDATE `updates` SET `name`='2026_11_22_05_world_local.sql' WHERE `name`='2026_11_22_05_world.sql';
UPDATE `updates` SET `name`='2026_11_22_06_world_local.sql' WHERE `name`='2026_11_22_06_world.sql';
UPDATE `updates` SET `name`='2026_11_22_10_world_local.sql' WHERE `name`='2026_11_22_10_world.sql';
UPDATE `updates` SET `name`='2026_11_22_11_world_local.sql' WHERE `name`='2026_11_22_11_world.sql';
UPDATE `updates` SET `name`='2026_11_22_12_world_local.sql' WHERE `name`='2026_11_22_12_world.sql';
UPDATE `updates` SET `name`='2026_11_22_13_world_local.sql' WHERE `name`='2026_11_22_13_world.sql';
UPDATE `updates` SET `name`='2026_11_22_14_world_local.sql' WHERE `name`='2026_11_22_14_world.sql';
UPDATE `updates` SET `name`='2026_11_23_00_world_local.sql' WHERE `name`='2026_11_23_00_world.sql';
UPDATE `updates` SET `name`='2026_11_23_01_world_local.sql' WHERE `name`='2026_11_23_01_world.sql';
UPDATE `updates` SET `name`='2026_11_24_00_world_local.sql' WHERE `name`='2026_11_24_00_world.sql';
UPDATE `updates` SET `name`='2026_11_24_01_world_local.sql' WHERE `name`='2026_11_24_01_world.sql';
UPDATE `updates` SET `name`='2026_11_24_02_world_local.sql' WHERE `name`='2026_11_24_02_world.sql';
UPDATE `updates` SET `name`='2026_11_24_03_world_local.sql' WHERE `name`='2026_11_24_03_world.sql';
UPDATE `updates` SET `name`='2026_11_25_00_world_local.sql' WHERE `name`='2026_11_25_00_world.sql';
UPDATE `updates` SET `name`='2026_11_26_00_world_local.sql' WHERE `name`='2026_11_26_00_world.sql';
UPDATE `updates` SET `name`='2026_11_27_00_world_local.sql' WHERE `name`='2026_11_27_00_world.sql';
UPDATE `updates` SET `name`='2026_11_28_00_world_local.sql' WHERE `name`='2026_11_28_00_world.sql';
UPDATE `updates` SET `name`='2026_11_29_00_world_local.sql' WHERE `name`='2026_11_29_00_world.sql';
UPDATE `updates` SET `name`='2026_11_29_01_world_local.sql' WHERE `name`='2026_11_29_01_world.sql';
UPDATE `updates` SET `name`='2026_11_30_00_world_local.sql' WHERE `name`='2026_11_30_00_world.sql';
UPDATE `updates` SET `name`='2026_12_01_00_world_local.sql' WHERE `name`='2026_12_01_00_world.sql';
UPDATE `updates` SET `name`='2026_12_01_10_world_local.sql' WHERE `name`='2026_12_01_10_world.sql';
UPDATE `updates` SET `name`='2026_12_01_11_world_local.sql' WHERE `name`='2026_12_01_11_world.sql';
UPDATE `updates` SET `name`='2026_12_01_20_world_local.sql' WHERE `name`='2026_12_01_20_world.sql';
UPDATE `updates` SET `name`='2026_12_01_21_world_local.sql' WHERE `name`='2026_12_01_21_world.sql';
UPDATE `updates` SET `name`='2026_12_01_22_world_local.sql' WHERE `name`='2026_12_01_22_world.sql';
UPDATE `updates` SET `name`='2026_12_02_00_world_local.sql' WHERE `name`='2026_12_02_00_world.sql';
UPDATE `updates` SET `name`='2026_12_02_01_world_local.sql' WHERE `name`='2026_12_02_01_world.sql';
UPDATE `updates` SET `name`='2026_12_02_02_world_local.sql' WHERE `name`='2026_12_02_02_world.sql';
UPDATE `updates` SET `name`='2026_12_02_03_world_local.sql' WHERE `name`='2026_12_02_03_world.sql';
UPDATE `updates` SET `name`='2026_12_02_04_world_local.sql' WHERE `name`='2026_12_02_04_world.sql';
UPDATE `updates` SET `name`='2026_12_02_05_world_local.sql' WHERE `name`='2026_12_02_05_world.sql';
COMMIT;

-- Expect 37 and 0:
SELECT COUNT(*) AS renamed_present FROM `updates` WHERE `name` IN (
'2026_11_22_00_world_local.sql',
'2026_11_22_01_world_local.sql',
'2026_11_22_02_world_local.sql',
'2026_11_22_03_world_local.sql',
'2026_11_22_04_world_local.sql',
'2026_11_22_05_world_local.sql',
'2026_11_22_06_world_local.sql',
'2026_11_22_10_world_local.sql',
'2026_11_22_11_world_local.sql',
'2026_11_22_12_world_local.sql',
'2026_11_22_13_world_local.sql',
'2026_11_22_14_world_local.sql',
'2026_11_23_00_world_local.sql',
'2026_11_23_01_world_local.sql',
'2026_11_24_00_world_local.sql',
'2026_11_24_01_world_local.sql',
'2026_11_24_02_world_local.sql',
'2026_11_24_03_world_local.sql',
'2026_11_25_00_world_local.sql',
'2026_11_26_00_world_local.sql',
'2026_11_27_00_world_local.sql',
'2026_11_28_00_world_local.sql',
'2026_11_29_00_world_local.sql',
'2026_11_29_01_world_local.sql',
'2026_11_30_00_world_local.sql',
'2026_12_01_00_world_local.sql',
'2026_12_01_10_world_local.sql',
'2026_12_01_11_world_local.sql',
'2026_12_01_20_world_local.sql',
'2026_12_01_21_world_local.sql',
'2026_12_01_22_world_local.sql',
'2026_12_02_00_world_local.sql',
'2026_12_02_01_world_local.sql',
'2026_12_02_02_world_local.sql',
'2026_12_02_03_world_local.sql',
'2026_12_02_04_world_local.sql',
'2026_12_02_05_world_local.sql'
);
SELECT COUNT(*) AS old_names_left FROM `updates` WHERE `name` IN (
'2026_11_22_00_world.sql',
'2026_11_22_01_world.sql',
'2026_11_22_02_world.sql',
'2026_11_22_03_world.sql',
'2026_11_22_04_world.sql',
'2026_11_22_05_world.sql',
'2026_11_22_06_world.sql',
'2026_11_22_10_world.sql',
'2026_11_22_11_world.sql',
'2026_11_22_12_world.sql',
'2026_11_22_13_world.sql',
'2026_11_22_14_world.sql',
'2026_11_23_00_world.sql',
'2026_11_23_01_world.sql',
'2026_11_24_00_world.sql',
'2026_11_24_01_world.sql',
'2026_11_24_02_world.sql',
'2026_11_24_03_world.sql',
'2026_11_25_00_world.sql',
'2026_11_26_00_world.sql',
'2026_11_27_00_world.sql',
'2026_11_28_00_world.sql',
'2026_11_29_00_world.sql',
'2026_11_29_01_world.sql',
'2026_11_30_00_world.sql',
'2026_12_01_00_world.sql',
'2026_12_01_10_world.sql',
'2026_12_01_11_world.sql',
'2026_12_01_20_world.sql',
'2026_12_01_21_world.sql',
'2026_12_01_22_world.sql',
'2026_12_02_00_world.sql',
'2026_12_02_01_world.sql',
'2026_12_02_02_world.sql',
'2026_12_02_03_world.sql',
'2026_12_02_04_world.sql',
'2026_12_02_05_world.sql'
);

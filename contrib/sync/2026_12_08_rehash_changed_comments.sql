-- Run once on the WORLD database before the first start with a checkout from after 2026-12-08, if that
-- database applied these updates before. Only comments changed in these files, but the updater compares
-- file hashes and would apply them again. With an empty hash it stores the new one and applies nothing
-- (Updates.AllowRehash = 1, the default). A database that never applied them does not need this.
UPDATE `updates` SET `hash` = '' WHERE `name` IN (
    '2026_11_22_36_world.sql',
    '2026_11_24_67_world.sql',
    '2026_11_29_70_world.sql',
    '2026_11_29_71_world.sql',
    '2026_11_29_77_world.sql',
    '2026_12_07_01_world.sql',
    '2026_12_07_02_world.sql',
    '2026_12_08_13_world.sql'
);

-- Ashenvale (Horde), S6 fix round 2: remove the level-90 Splintertree Guard 51814 static (coverage audit item 3; S1 hand-off).
-- Sourced: neither TDB spawns 51814 anywhere in the zone box (dossier A S2 row; re-checked in tdb-box-1210 / -442). Guid 238077
--   stands 2.4 yd from the Splintertree Guard 12903 237398, which is on the TDB spot of 270990 - the hub keeps its guard.
-- 51814 is a 4.1-era level-90 hub defender like 51770 / 51816 / 51507 (_58) and the Northern Barrens 51914 / 51815, all deleted
--   as statics. 238077 has no addon, pool, event, formation, SmartAI or SmartAI-target row; nothing summons 51814.
DELETE FROM `creature` WHERE `guid`=238077 AND `id`=51814;

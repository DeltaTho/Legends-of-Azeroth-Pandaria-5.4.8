-- Mulgore A-07: delete the static Grimtotem Ambusher 370762 (the War Dance scene summons them)
-- Sourced = both retail TDBs (1210 and 442) / Wowhead / wiki as cited per line; ours = anything marked 'ours'. Idempotent.
-- A-07 The static Grimtotem Ambusher at Orno's ledge: neither TDB spawns 37062; Orno's scene summons them
DELETE FROM `creature_addon` WHERE `guid`=370762;
DELETE FROM `creature` WHERE `guid`=370762 AND `id`=37062;

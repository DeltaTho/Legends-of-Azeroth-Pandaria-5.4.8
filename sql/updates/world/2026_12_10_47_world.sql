-- Mulgore (zone 215) fix round 1, spawn rows.
-- 1) Agitated Earth Spirit 250625 (-1977.6,458.8,135.5) stands 1.1 yd from 580188 (a TDB 294235 spot, 120 s / wander 7.8): the
--    same spirit imported twice (250625: respawn 300, wander 3, no addon, pool, event, formation or SmartAI row [V]). Delete it.
DELETE FROM `creature` WHERE `id`=36845 AND `guid`=250625;
-- 2) Snagglespear (5786, pool 1270, 2 points): the Wowhead comments give a respawn of 1-2 hours, mop has 8 h. 3600 s = the
--    shorter end of the sourced range (less grindy).
UPDATE `creature` SET `spawntimesecs`=3600 WHERE `id`=5786 AND `guid` IN (52259,74922);

-- Mulgore (zone 215) rares stood up twice or all at once; each rare is up once at a time.
-- Sourced: dossier D item 3.2 (Wowhead MoP Classic pins; TDB lacks the rares, retail did not remove them), Wowhead comments of
-- 770 (Ghost Howl: 10-45 min respawn: 2012-09, 2014-06 [+16]).
-- Ours: the new pools (3169890, 3169891; max 1, points as in mop), the 600 s respawn of Ghost Howl (comments say 10 to 45 min,
-- less grindy when unsure; quest 770 starts from his drop), joining Hatelash 260954 to her pool instead of deleting it.
-- Not applied: scope C's C-F8 (delete Ghost Howl's three vanilla points and pools 1261 / 1045161): the orchestrator ruled
-- "one at a time, pooled" instead, so all four points stay in pool 1261 and exactly one Ghost Howl is up.
-- Rechecked 2026-11-30: no formation, event, linked respawn or guid SmartAI row ties to the guids touched.

-- 1a) Snagglespear 261488 stands 4 yd from pooled point 52259 (pool 1270): the same point twice. Delete.
DELETE FROM `creature` WHERE `id`=5786 AND `guid`=261488;

-- 1b) Sister Hatelash 260954 (-1059,455) is 36 yd from the nearest pooled point 33860 and has a Wowhead pin 6.7 yd away (33860
--     has none within 36 yd): a separate point, unpooled, so she stood up beside the pool's pick. Overturns the dossier's delete:
--     join pool 200 (three Hatelash points chance 4 each + placeholder 33564) like her siblings.
DELETE FROM `pool_creature` WHERE `guid`=260954;
INSERT INTO `pool_creature` (`guid`,`pool_entry`,`chance`,`description`) VALUES (260954,200,4,'5785 Sister Hatelash');

-- 1c) Ghost Howl 3056: 261437 (-707,-145, Wowhead pin 5 yd away) is a separate point, unpooled with a 300 s respawn: join pool
--     1261 (34338 with its 68-point path, 131399, 131400; max 1). All four points respawn after 600 s.
DELETE FROM `pool_creature` WHERE `guid`=261437;
INSERT INTO `pool_creature` (`guid`,`pool_entry`,`chance`,`description`) VALUES (261437,1261,0,'Ghost Howl (3056), Mulgore');
UPDATE `creature` SET `spawntimesecs`=600 WHERE `id`=3056 AND `guid` IN (34338,131399,131400,261437);

-- 1d) Enforcer Emilgund (2 points) and The Rake (3 points, two on paths) had no pool: all up at once. One at a time.
DELETE FROM `pool_creature` WHERE `guid` IN (34569,262030,52633,261947,262223);
DELETE FROM `pool_template` WHERE `entry` IN (3169890,3169891);
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES
  (3169890,1,'Mulgore - Enforcer Emilgund (5787)'),
  (3169891,1,'Mulgore - The Rake (5807)');
INSERT INTO `pool_creature` (`guid`,`pool_entry`,`chance`,`description`) VALUES
  (34569,3169890,0,'Enforcer Emilgund (5787)'),(262030,3169890,0,'Enforcer Emilgund (5787)'),
  (52633,3169891,0,'The Rake (5807)'),(261947,3169891,0,'The Rake (5807)'),(262223,3169891,0,'The Rake (5807)');

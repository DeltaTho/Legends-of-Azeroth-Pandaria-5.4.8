-- Mazzranache 3068 (26188 Mazzranache; meat source of 11129): one at a time (dossier D hand-off to B).
-- Sourced: Wowhead comments call her a rare (one tallstrider); both TDBs have a single spawn. mop has two unpooled spawns, 31492
-- at (-1770,-832) and 265870 at (-1871.8,-154.4), both 28800 s, so two could be up at once.
-- Ours: pool 3168590 (max 1) holds both; the pool number, and keeping both points, are ours (the TDB spot is -1809.6,-93.4).
-- Her four young Hazzranache / Razzranache / Jazzranache / Spazzranache 43973-43976 (level 1 neutral critters, 300 s, beside
-- 265870) stay as they are: pooling them with her would re-roll the family whenever one dies.
DELETE FROM `pool_creature` WHERE `pool_entry`=3168590;
DELETE FROM `pool_template` WHERE `entry`=3168590;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (3168590,1,'NPC 3068');
INSERT INTO `pool_creature` (`guid`,`pool_entry`,`chance`,`description`) VALUES (31492,3168590,0,'NPC 3068'),(265870,3168590,0,'NPC 3068');

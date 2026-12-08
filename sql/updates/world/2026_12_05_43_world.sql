-- Stranglethorn Vale: rares one at a time, on their sourced spots, back in 1-3 hours (H-R).
--
-- Sourced (Wowhead comments, R\evidence\H_npcs.md; wiki):
-- - Verifonix 14492 "just sat there. Wasn't even flagged as hostile" (2011-03-16 [+81]); the sitter 184405 is the TDB spot by the
--   road east of the Arena: the old patrol copy 91579 and its path go.
-- - Rippa 14490 stays in Booty Bay harbour after Cataclysm and the Bruisers shoot him from the dock (2011-03-24 [+54], 2012-09-11
--   [+12], 2012-03-29, 2011-02-14; all 11 Cape map pins in the harbour; 300898 lies 12 yd from one). Pool 1341's two roaming
--   spots 58 / 61913 are the pre-Cataclysm range, 276-369 yd from any pin: they go with their paths, pool 1341 and its otherwise
--   empty master pool 1045001 ("split of pool 5625"). 300898 stays.
-- - Gluggl 14487, Roloch 14488, Kurmokk 14491, Scale Belly 1552: two copies each, both up today: a pool of one each.
-- - Respawns: troll spirits Mahamba 51662 / Pogeyan 51663 / Tsul'Kalu 51661 "around 2 hours ... updated for Pandaria's shorter
--   spawns", 1 h to 3.5 h observed -> 1-3 h; Lord Sakrasis 2541 four kills timed 2013-07-31: 1.5-2 h; Scale Belly wiki 1-3 h.
--   Rippa, Gluggl, Roloch, Kurmokk, Verifonix, Mogh 51658, Hai'watna 11383: no post-Cataclysm timer anywhere -> 1-3 h (the user's
--   rule: the less grindy value when not certain; the zone's sourced pattern). mop had 8 h for all.
-- - Mosh'Ogg Butcher 723 "spawns as a replacement for one of the Mosh'Ogg Lords guarding the Mosh'Ogg Bounty" (2012-07-20 [+9]; 2024
--   Classic comments agree). Today both stand 5.6 yd apart: one pool of one (3160000) with the Lord 183772.
-- - Abilities the comments describe and mop lacks (both TDBs lack them too): Kurmokk "chain casts spell 83012" (Fling Filth;
--   2011-02-27 [+13], 2011-04-01 [+8]); Tsul'Kalu "a massive neutral white gorilla with an earth shield" (2011-02-12 [+53], 2011-08-22
--   [+18]); Hai'watna's Hex (her Wowhead abilities tab; old comments "her hex spell").
-- Ours: the Butcher's chance (10 %%); Earth Shield spell id 79927 (as the zone's Stonesplinter shamans cast it); the cast timers.
-- Verifonix
DELETE FROM `waypoint_data` WHERE `id`=91579;
DELETE FROM `creature_addon` WHERE `guid`=91579;
DELETE FROM `creature` WHERE `guid`=91579 AND `id`=14492;
-- Rippa
DELETE FROM `pool_creature` WHERE `pool_entry`=1341 AND `guid` IN (58,61913);
DELETE FROM `pool_pool` WHERE `pool_id`=1341 AND `mother_pool`=1045001;
DELETE FROM `pool_template` WHERE `entry` IN (1341,1045001);
DELETE FROM `waypoint_data` WHERE `id` IN (58,61913);
DELETE FROM `creature_addon` WHERE `guid` IN (58,61913);
DELETE FROM `creature` WHERE (`guid`,`id`) IN ((58,14490),(61913,14490));
-- Gluggl, Roloch, Kurmokk, Scale Belly: one of two up at a time
DELETE FROM `pool_creature` WHERE `pool_entry` BETWEEN 3159000 AND 3159003;
DELETE FROM `pool_template` WHERE `entry` BETWEEN 3159000 AND 3159003;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES
(3159000,1,'Gluggl 14487 (Kal''ai Ruins)'),(3159001,1,'Roloch 14488 (Mizjah Ruins)'),(3159002,1,'Kurmokk 14491 (Mistvale)'),(3159003,1,'Scale Belly 1552 (Crystalvein Mine)');
INSERT INTO `pool_creature` (`guid`,`pool_entry`,`chance`,`description`) VALUES
(54491,3159000,0,'Gluggl'),(318337,3159000,0,'Gluggl'),(54490,3159001,0,'Roloch'),(301944,3159001,0,'Roloch'),
(81178,3159002,0,'Kurmokk'),(317155,3159002,0,'Kurmokk'),(53015,3159003,0,'Scale Belly'),(317164,3159003,0,'Scale Belly');
-- Respawns
UPDATE `creature` SET `spawntimesecs`=3600, `spawntimesecs_max`=10800 WHERE (`guid`,`id`) IN ((53015,1552),(317164,1552),(302491,51663),(307859,51662),(315472,51661),
  (300898,14490),(54491,14487),(318337,14487),(54490,14488),(301944,14488),(81178,14491),(317155,14491),(184405,14492),(315414,51658),(312828,11383));
UPDATE `creature` SET `spawntimesecs`=5400, `spawntimesecs_max`=7200 WHERE `guid`=91201 AND `id`=2541;
-- Mosh'Ogg Lord / Butcher
DELETE FROM `pool_creature` WHERE `pool_entry`=3160000;
DELETE FROM `pool_template` WHERE `entry`=3160000;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES (3160000,1,'Mosh''Ogg Lord 680 / Mosh''Ogg Butcher 723 (rare placeholder)');
INSERT INTO `pool_creature` (`guid`,`pool_entry`,`chance`,`description`) VALUES (183772,3160000,0,'Mosh''Ogg Lord'),(315416,3160000,10,'Mosh''Ogg Butcher');
-- Abilities
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (14491,51661,11383);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=14491 AND `id`=1) OR (`entryorguid`=51661 AND `id`=1) OR (`entryorguid`=11383 AND `id`=2));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(14491,0,1,0,0,0,100,0,2000,4000,5000,8000,0,11,83012,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Kurmokk - In Combat - Cast Fling Filth'),
(51661,0,1,0,1,0,100,0,500,1000,600000,600000,0,11,79927,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Tsul''Kalu - Out of Combat - Cast Earth Shield'),
(11383,0,2,0,0,0,100,0,8000,12000,20000,25000,0,11,18503,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'High Priestess Hai''watna - In Combat - Cast Hex');

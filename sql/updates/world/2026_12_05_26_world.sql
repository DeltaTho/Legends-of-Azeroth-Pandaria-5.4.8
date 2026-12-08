-- Stranglethorn Vale (Cape), 7810 Arena Master / 7838 Arena Grandmaster: the Gurubashi Arena Booty Run runs again, with Short John
-- Mithril's walk; the Stranglethorn Fishing Extravaganza runs again (internal notes G.md M2, G-C, G-D; plan S2 and
-- its ruling "game_events 14 / 15 / 16 end_time -> 2030 in G's block").
-- Why: GameEventMgr::CheckOneGameEvent needs now < end_time. Event 16 ended 2020-12-30, so the arena chest never appeared and item
-- 18706, which starts 7810 and is what 7838 wants (its only source is chest 179697), could not be had. Events 14 / 15 ended in Dec 2020.
-- Sourced: every three hours Short John yells "Arrr, Me Hearties! ...", walks round the arena, sets the chest in the middle and yells
-- "Let the Bloodletting Begin!" (2012-07-09 [+6], 2012-03-11 [+21], 2013-06-23 [+8]); both TDBs: SmartAI on event 16 start -> path
-- 116065 (33 points), point 1 line 0, point 15 line 1 + cast 23176 Summon Pirate Booty (DND) (summons 179697 at him) + run, point 33
-- face 4.41568. The cadence from 10:00 every 180 min gives 01/04/07/10/13/16/19/22 h, as the 2013 comment.
-- The event-linked static chest 18970 (at the TDBs' point-15 spot) goes, else two chests.
-- What the player should see: at the hour Short John yells, walks the upper ring, goes down to the floor, yells again and the chest
-- appears where he stands; he runs back up to his spot and faces the ring. Known limit: a walk starts only on the event's start
-- transition (a boot inside a window starts none), and only if his grid is loaded then.
-- Fishing Extravaganza hours (review round 1, W1): mop's base times ran the contest Sunday 00:00-02:00 and the announce Saturday
-- 23:50 for 130 min; both TDBs (4.4.2, 12.1.0): 15 from 2016-10-30 14:00 (Sunday 14:00-16:00, every 10080 min, 120 min), 14 from
-- 2016-10-28 23:00 (Friday 23:00, 1440 min). Taken over with the end in 2030. Event 16 keeps mop's 10:00 base (the comment's hours;
-- the TDBs' 02:00 base would give 02/05/08...).
-- Doubled event NPCs (review round 1, M1): with the events running again each contest NPC showed twice - Riggle Bassbait / Jang /
-- Fishbot 5000 on the Booty Bay dock (81456 / 52967 / 52968) and together by the Salty Sailor (315471 / 315467 / 315470), Grinkle
-- in Orgrimmar (52976 and 301905, 12 yd apart), Barrus in Ironforge (123736 and 307685, 5 yd apart). Only Grinkle is in the TDBs,
-- at 301905's spot; so the newer (sniffed) set of each is kept and the older copies go, Orgrimmar and Ironforge included because
-- this revival is what makes them visible. No pool, formation, addon or per-guid SmartAI rows on them.
-- Event 15 also carries S3's Booty Bay Elites (stv-s3 2026_12_05_44 links them; they need this file to spawn at all).

UPDATE `game_event` SET `end_time`='2030-12-31 23:59:59' WHERE `eventEntry` IN (14,15,16);
UPDATE `game_event` SET `start_time`='2016-10-28 23:00:00', `occurence`=10080, `length`=1440 WHERE `eventEntry`=14;
UPDATE `game_event` SET `start_time`='2016-10-30 14:00:00', `occurence`=10080, `length`=120 WHERE `eventEntry`=15;

DELETE FROM `game_event_creature` WHERE `eventEntry` IN (14,15) AND `guid` IN (81456,52967,52968,52976,123736);
DELETE FROM `creature` WHERE `guid` IN (81456,52967,52968,52976,123736) AND `id` IN (15077,15078,15079,15116,15119);

DELETE FROM `game_event_gameobject` WHERE `eventEntry`=16 AND `guid`=18970;
DELETE FROM `gameobject` WHERE `guid`=18970 AND `id`=179697;

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=14508 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=14508 AND `source_type`=0 AND `id` BETWEEN 0 AND 5;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(14508,0,0,0,68,0,100,0,16,0,0,0,0,53,0,116065,0,0,0,0,1,0,0,0,0,0,0,0,0,'Short John Mithril - On Game Event 16 Started - Start Waypoint'),
(14508,0,1,0,40,0,100,0,1,116065,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Short John Mithril - On Waypoint 1 Reached - Say Line 0'),
(14508,0,2,3,40,0,100,0,15,116065,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Short John Mithril - On Waypoint 15 Reached - Say Line 1'),
(14508,0,3,4,61,0,100,0,0,0,0,0,0,11,23176,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Short John Mithril - On Waypoint 15 Reached - Cast ''Summon Pirate Booty (DND)'''),
(14508,0,4,0,61,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Short John Mithril - On Waypoint 15 Reached - Set Run On'),
(14508,0,5,0,40,0,100,0,33,116065,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,0,4.41568,'Short John Mithril - On Waypoint 33 Reached - Set Orientation');

DELETE FROM `waypoints` WHERE `entry`=116065;
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`point_comment`) VALUES
(116065,1,-13187.1,319.775,33.2346,0,0,'Short John Mithril'),(116065,2,-13215.1,322.781,33.2446,0,0,''),(116065,3,-13234.3,314.129,33.2076,0,0,''),
(116065,4,-13248.8,299.046,33.2264,0,0,''),(116065,5,-13254.9,284.07,33.2425,0,0,''),(116065,6,-13255.6,264.58,33.245,0,0,''),
(116065,7,-13247.6,243.589,33.2082,0,0,''),(116065,8,-13237.6,231.746,33.2374,0,0,''),(116065,9,-13233.3,231.889,33.2352,0,0,''),
(116065,10,-13235.3,231.821,33.2323,0,0,''),(116065,11,-13234.5,239.465,33.3607,0,0,''),(116065,12,-13239.7,247.561,29.2974,0,0,''),
(116065,13,-13244.5,256.393,22.6305,0,0,''),(116065,14,-13241.2,261.35,21.933,0,0,''),(116065,15,-13204.1,277.168,21.9821,0,0,'chest'),
(116065,16,-13219.2,275.451,21.9821,0,0,''),(116065,17,-13240.6,268.921,21.933,0,0,''),(116065,18,-13240.6,268.921,21.933,0,0,''),
(116065,19,-13244,261.878,21.933,0,0,''),(116065,20,-13243.4,254.911,23.8869,0,0,''),(116065,21,-13239,245.371,29.2373,0,0,''),
(116065,22,-13233.6,238.16,33.3501,0,0,''),(116065,23,-13237.5,232.776,33.2308,0,0,''),(116065,24,-13250,248.904,33.2329,0,0,''),
(116065,25,-13255.2,264.038,33.2444,0,0,''),(116065,26,-13255.3,282.627,33.2429,0,0,''),(116065,27,-13248.9,298.446,33.2419,0,0,''),
(116065,28,-13233.8,314.316,33.2081,0,0,''),(116065,29,-13216,322.76,33.2444,0,0,''),(116065,30,-13199.4,323.398,33.2425,0,0,''),
(116065,31,-13188.3,320.076,33.2348,0,0,''),(116065,32,-13184.8,329.885,37.955,0,0,''),(116065,33,-13184.5,332.671,40.3299,0,0,'home');

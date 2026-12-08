-- Arathi Highlands: Captain Nials' turn-in scene for Stromgarde Badges (26095).
-- Sourced: both TDBs (4.4.2 and 12.1.0, identical): smart_scripts 2700 and 270000, path 21601 (4 nodes), creature_text 2700
-- groups 0-5 (already in mop); spawn facing 5.27091 (mop 5.01385); warcraft.wiki.gg's turn-in transcript and Wowhead comment
-- 2010-12-18 [+5] with replies (different names each time: groups 1 and 2 pick one of four lines).
-- Ours: the walk starts with react state 2, not the TDBs' 0 (this core applies WP_START param 6 as the react state, and 0 would
-- leave Nials passive for good). Everything else is the TDBs' rows as they are; their 17 s pause at the head of the action list
-- works here: the node is reached in Unit::Update, before UpdateAI runs the action list and then UpdatePath in the same tick.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 2700;
UPDATE `creature` SET `orientation` = 5.27091 WHERE `guid` = 160005 AND `id` = 2700;

DELETE FROM `waypoints` WHERE `entry` = 21601;
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`point_comment`) VALUES
(21601,1,-1276.56,-2514.61,21.4246,NULL,0,'Captain Nials'),
(21601,2,-1276.63,-2512.68,21.5479,NULL,0,'Captain Nials'),
(21601,3,-1275.98,-2515.15,21.4072,NULL,0,'Captain Nials'),
(21601,4,-1274.69,-2516.63,21.4792,NULL,0,'Captain Nials');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 2700 AND `source_type` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 270000 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2700,0,0,0,20,0,100,0,26095,0,0,0,0,83,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Quest ''Stromgarde Badges'' Rewarded - Remove Npc Flag Questgiver'),
(2700,0,1,0,20,0,100,0,26095,0,0,0,0,53,0,21601,0,0,0,2,1,0,0,0,0,0,0,0,0,'Captain Nials - On Quest ''Stromgarde Badges'' Rewarded - Start Waypoint 21601 (walk, aggressive)'),
(2700,0,2,0,40,0,100,0,2,21601,0,0,0,80,270000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Waypoint 2 Reached - Run Script'),
(2700,0,3,0,40,0,100,0,4,21601,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,0,5.27122,'Captain Nials - On Waypoint 4 Reached - Set Orientation'),
(2700,0,4,0,40,0,100,0,4,21601,0,0,0,82,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Waypoint 4 Reached - Add Npc Flag Questgiver'),
(270000,9,0,0,0,0,100,0,0,0,0,0,0,54,17000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Script - Pause Waypoint'),
(270000,9,1,0,0,0,100,0,1000,1000,0,0,0,17,69,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Script - Set Emote State 69'),
(270000,9,2,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Script - Say Line 0'),
(270000,9,3,0,0,0,100,0,2000,2000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Script - Say Line 1'),
(270000,9,4,0,0,0,100,0,4500,4500,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Script - Say Line 2'),
(270000,9,5,0,0,0,100,0,3000,3000,0,0,0,17,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Script - Set Emote State 0'),
(270000,9,6,0,0,0,100,0,0,0,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Script - Say Line 3'),
(270000,9,7,0,0,0,100,0,1500,1500,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Script - Say Line 4'),
(270000,9,8,0,0,0,100,0,5000,5000,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Nials - On Script - Say Line 5');

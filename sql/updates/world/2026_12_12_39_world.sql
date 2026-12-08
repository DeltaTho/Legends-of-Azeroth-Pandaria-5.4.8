-- Lost Isles: Foreman Dampwick (town / Lost Peak, 36471) says his accept lines (dossier L3 F03 and L4 B2; plan ruling R4).
--
-- 27139 Hobart Needs You, on accept: "Hobart's right behind you, $g sir : ma'am;." (group 0, 49888) - text and moment sourced
--   (wiki Hobart Needs You "On accept"; TDB creature_text 36471).
-- 24945 Three Little Pygmies: "Remember, look for the pygmy leaders: Gaahl, Malmo, and Teloch." (group 1, 50081) - only the text
--   is sourced (TDB creature_text 36471); the wiki page has no Notes, so saying it on accept is ours.
-- 36471 had no AI. Ids per R4: 0-9 kept free, 10 = 27139 (L3), 11 = 24945 (L4). This file owns every 36471 SmartAI row;
-- LI-Q2's L4 draft row (36471 id 0) is replaced by id 11 here.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36471 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36471 AND `source_type` = 0 AND `id` IN (10, 11);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36471,0,10,0,19,0,100,0,27139,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Foreman Dampwick - On Quest Hobart Needs You Accepted - Say Line 0'),
(36471,0,11,0,19,0,100,0,24945,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Foreman Dampwick - On Quest Three Little Pygmies Accepted - Say Line 1');

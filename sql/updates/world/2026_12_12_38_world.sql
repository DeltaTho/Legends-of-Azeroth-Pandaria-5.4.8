-- Lost Isles: Town-in-a-Box quest lines the wiki records and nothing said (dossier L3 F03; Foreman Dampwick's are 2026_12_12_39).
--
-- Sourced (wiki quest notes; texts and BroadcastTextIds already in creature_text, from the TDB):
--   24671 Cluster Cluck, on hand-in at Hobart: Bamm Megabomb "Hey, $n, come over here, would ya?..." (38122 group 0, 41261);
--   24741 Trading Up, on accept at Bamm: "Now get us some real eggs." (38122 group 1, 49899); on its hand-in at Bamm: Hobart
--   "$n, over here if you please." (38120 group 1, 41262) - Hobart gives the next quest;
--   24859 Naga Hide, on accept: Brett "We can discuss the cut after you come back with the hides..." (38381 group 0, 49948);
--   24901 Town-In-A-Box: Under Attack: Sassy yells "$n, hop into one of those B.C. Eliminators and wipe out the pygmies!"
--   (38387 group 0, 49973) - ours: on accept (the line fits the quest; no source names the moment).
-- Ids: Hobart 38120 218 (next free after 217); Bamm 38122 0-1 (no AI before); Brett 38381 0 (no AI before); Sassy 38387 30
-- (ids 0-4 are her gossip rows, 5-7 and 250-252 are LI-Q2's drafts for L4-L6).
-- Bamm and Hobart stand 11.5 yd apart in the town (232686 / 232716); the other one speaks through a closest-creature target.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38120 AND `source_type` = 0 AND `id` = 218;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38120,0,218,0,20,0,100,0,24671,0,0,0,0,1,0,0,0,0,0,0,19,38122,40,0,0,0,0,0,0,'Hobart Grapplehammer - On Quest Cluster Cluck Rewarded - Bamm Megabomb Says Line 0');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 38122 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38122 AND `source_type` = 0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38122,0,0,0,19,0,100,0,24741,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bamm Megabomb - On Quest Trading Up Accepted - Say Line 1'),
(38122,0,1,0,20,0,100,0,24741,0,0,0,0,1,1,0,0,0,0,0,19,38120,40,0,0,0,0,0,0,'Bamm Megabomb - On Quest Trading Up Rewarded - Hobart Grapplehammer Says Line 1');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 38381 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38381 AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38381,0,0,0,19,0,100,0,24859,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Brett Coins McQuid - On Quest Naga Hide Accepted - Say Line 0');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38387 AND `source_type` = 0 AND `id` = 30;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38387,0,30,0,19,0,100,0,24901,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Sassy Hardwrench - On Quest Town-In-A-Box: Under Attack Accepted - Yell Line 0');

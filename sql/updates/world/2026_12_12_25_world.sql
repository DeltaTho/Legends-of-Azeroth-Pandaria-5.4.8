-- Lost Isles: Sassy's and Maxx Avalanche's accept / hand-in lines (dossier L1 F7).
--
-- Sourced (wiki quest notes; the texts are TDB creature_text with the same BroadcastTextIds, already in mop):
--   Sassy Hardwrench 35650 on accepting 14248 Help Wanted: "Dampwick's at the cave entrance just to the southeast." (group 1, 49832);
--   on accepting 14234 The Enemy of My Enemy: "We need some new friends ... the orcs won't just kill you on sight." (group 2, 49835);
--   Maxx Avalanche 35786 on accepting 14473 It's Our Problem Now: "$n, you gotta get those teraptor hatchlings before they get us!"
--   (group 0, 49828); on its hand-in: "Did you hear the matriarch growling up on the cliff? Steer clear of her!" (group 1, 49829).
-- Sassy 35650 keeps id 0 (14014 accept); ids 1-2 are new. Maxx (a class trainer, no AI before) gets SmartAI with ids 0-1.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35650 AND `source_type` = 0 AND `id` IN (1, 2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35650,0,1,0,19,0,100,0,14248,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Sassy Hardwrench - On Quest Help Wanted Accepted - Say Line 1'),
(35650,0,2,0,19,0,100,0,14234,0,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Sassy Hardwrench - On Quest The Enemy of My Enemy Accepted - Say Line 2');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35786 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35786 AND `source_type` = 0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35786,0,0,0,19,0,100,0,14473,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Maxx Avalanche - On Quest It''s Our Problem Now Accepted - Say Line 0'),
(35786,0,1,0,20,0,100,0,14473,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Maxx Avalanche - On Quest It''s Our Problem Now Rewarded - Say Line 1');

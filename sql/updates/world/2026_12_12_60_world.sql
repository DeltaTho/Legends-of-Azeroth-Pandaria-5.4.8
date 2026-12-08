-- Lost Isles (LI-Q2): 25093 The Heads of the SI:7 - Aggra's lines, Alexi's Shadowstep, Cyn's Sprint (dossier L5 F6, F7).
-- Sourced: creature_text 39065 groups 0/1 = TDB both (BroadcastText 50094 / 50096), wiki "On completion" for group 1;
-- comment 2010-12-10 [+3] "Alexi will shadowstep"; 79864 Shadowstep / 66060 Sprint are in the two rogues' ability
-- lists (ABILITY-UNUSED). Ours: the timers and Cyn's 30 % threshold.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 39065 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39065 AND `source_type` = 0 AND `id` IN (0, 1);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39143 AND `source_type` = 0 AND `id` = 3;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39142 AND `source_type` = 0 AND `id` = 2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39065,0,0,0,19,0,100,0,25093,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Aggra - On Quest 25093 Accepted - Say Line 0'),
(39065,0,1,0,20,0,100,0,25093,0,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Aggra - On Quest 25093 Rewarded - Say Line 1'),
(39143,0,3,0,0,0,100,0,5000,8000,15000,20000,0,11,79864,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Alexi Silenthowl - In Combat - Cast Shadowstep'),
(39142,0,2,0,2,0,100,1,0,30,0,0,0,11,66060,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Darkblade Cyn - Between 0-30% Health - Cast Sprint (No Repeat)');

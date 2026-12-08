-- Azshara: 14130 Friends Come In All Colors, Kalec helps the player across the bay and only Kalec gives the quest.
-- Section A1, dossier A5 (14130 claims 1, 1a, 1b, 2).
--
-- What the player sees: on accepting the quest Kalec says "You'll find Ergll to the northeast. This should help you
-- get across the bay more quickly." and the player can walk (or ride) on water for five minutes. Abandoning and
-- retaking the quest gives it again; a bystander gets nothing. Ergll no longer offers the quest he receives.
--
-- Sourced: Wowhead 2010-11-23 [+6] ("Kalec tells you ... and casts a 5-minute Water Walking effect on you ... works
-- while mounted too") and its reply [+2] (abandon and retake to get it again); the line is broadcast_text 50057; both
-- TDBs list Kalec 35867 as the only starter and Ergll 35142 as the ender.
-- Ours: the spell. No TDB or sniff names it; 93395 Water Walking is the only 5.4.8 water-walk aura that lasts 300 s,
-- takes a single target, has no aura interrupt flags (damage and mounting do not end it) and is castable while
-- mounted. Its visual may differ from the original's.
-- Idempotent: absolute UPDATE; DELETE + INSERT.
DELETE FROM `creature_queststarter` WHERE `id` = 35142 AND `quest` = 14130;

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35867;

DELETE FROM `creature_text` WHERE `CreatureID` = 35867 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(35867,0,0,'You''ll find Ergll to the northeast. This should help you get across the bay more quickly.',12,0,100,0,0,0,0,50057,0,'Kalec - on accepting 14130');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 35867 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35867,0,0,1,19,0,100,0,14130,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kalec - On Quest 14130 Accepted - Say Line 0'),
(35867,0,1,0,61,0,100,0,0,0,0,0,0,11,93395,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kalec - Linked - Cast Water Walking (5 min) on Invoker');

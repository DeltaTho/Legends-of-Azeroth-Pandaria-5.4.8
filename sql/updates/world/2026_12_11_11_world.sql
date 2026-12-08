-- Kezan: the class trainers say their "All you gotta do..." line when their level 3 quest is accepted, and Slinky her cap line
-- for 14123 (dossier KA, F-16, KA-16; dossier KB, KB-7).
--
-- Mop: Fizz Lighter (34689) and Evol Fingers (34696) say an unsourced English text (BroadcastTextId 0); Slinky Sharpshiv
-- (34693) says a machine-translated line on ANY quest accepted (event param 0) and another for 14123; Maxx Avalanche (34695)
-- answers 14011 with his bickering line; Bamm Megabomb (34673) and Warrior-Matic NX-01 (34697, no AI) say nothing.
-- Sourced: BroadcastText 49028 (Bamm), 49029 (Fizz), 49031 (Slinky, rogue), 49032 (Maxx), 49033 (Evol), 49034
-- (Warrior-Matic), 49035 (Slinky, Waltz Right In: wiki "On accept"); TDB 12.1.0 SmartAI of the trainers (quest taken ->
-- say). Warrior-Matic's unit_flags2 CANNOT_TURN (0x8000) is in neither TDB (33556480 there).
-- Not built: Sister Goldskimmer's 49030 (14009) - she runs the C++ npc_sister_goldskimmer (2026_12_11_12), which has no quest
-- accept hook; lead for the script owner.
UPDATE `creature_text` SET `BroadcastTextId`=49029, `Text`='All you gotta do is learn how to cast Frost Nova. Then, head over to the training dummies that Bamm is shooting at and let ''er rip.' WHERE `CreatureID`=34689 AND `GroupID`=0 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=49035, `Text`='I''ll set the cap to auto-activate once you''re at the villa. Just make sure you avoid those pigs!' WHERE `CreatureID`=34693 AND `GroupID`=0 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=49031, `Text`='All you gotta do is let me teach you how to do an Eviscerate. Then, head over to one of those training dummies that Bamm is shooting at and attack it with a Sinister Strike. Once you''ve done that, finish it off with the Eviscerate.' WHERE `CreatureID`=34693 AND `GroupID`=1 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=49033, `Text`='All you gotta do is learn how to cast Corruption, and then go use it on these training dummies that Bamm is shooting at. Corrupt ''em!' WHERE `CreatureID`=34696 AND `GroupID`=0 AND `ID`=0;
UPDATE `creature_text` SET `BroadcastTextId`=49034, `Text`='Insert coins to let Warrior-Matic NX-01 teach you how to Charge. Then use it on the training dummies.' WHERE `CreatureID`=34697 AND `GroupID`=0 AND `ID`=0;
DELETE FROM `creature_text` WHERE `CreatureID`=34695 AND `GroupID`=2;
DELETE FROM `creature_text` WHERE `CreatureID`=34673 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(34695,2,0,'All you gotta do is let me teach you how to perform a Primal Strike and then use it on these training dummies that Bamm is shooting at.',12,0,100,1,0,0,0,49032,0,'Maxx Avalanche - 14011 accepted'),
(34673,0,0,'All you gotta do is let me teach you how to do a Steady Shot and then use it on these training dummies right here.',12,0,100,1,0,0,0,49028,0,'Bamm Megabomb - 14007 accepted');

-- Slinky: the rogue line only for 14010 Eviscerate
UPDATE `smart_scripts` SET `event_param1`=14010 WHERE `entryorguid`=34693 AND `source_type`=0 AND `id`=1 AND `event_type`=19;
-- Maxx: his own line for 14011
UPDATE `smart_scripts` SET `action_param1`=2 WHERE `entryorguid`=34695 AND `source_type`=0 AND `id`=2 AND `event_type`=19 AND `event_param1`=14011;
-- Bamm
DELETE FROM `smart_scripts` WHERE `entryorguid`=34673 AND `source_type`=0 AND `id`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34673,0,1,0,19,0,100,0,14007,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Bamm Megabomb - On Quest 14007 Accepted - Say Line 0');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=34673 AND `ScriptName`='';
-- Warrior-Matic NX-01
UPDATE `creature_template` SET `AIName`='SmartAI', `unit_flags2`=`unit_flags2`&~0x8000 WHERE `entry`=34697 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=34697 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34697,0,0,0,19,0,100,0,14013,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Warrior-Matic NX-01 - On Quest 14013 Accepted - Say Line 0');

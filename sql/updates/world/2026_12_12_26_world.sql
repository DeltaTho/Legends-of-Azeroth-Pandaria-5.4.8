-- Lost Isles: the Pygmy Witchdoctor in the Kaja'mite Cavern yells when pulled (dossier L1 F8; 14021 / 14233).
--
-- Sourced: wiki Miner Troubles ("Pygmy" section) and Pygmy Witchdoctor; TDB creature_text 35838 (yells 36348, 36349, 36346, in three
-- groups). Nothing said them. Comment 14233 2010-12-08 [+6]: the dead orc is "guarded by a troll mob" (this witchdoctor).
-- Ours: the three yells become one random group said on aggro (the sources give the lines, not the moment).
DELETE FROM `creature_text` WHERE `CreatureID` = 35838;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(35838,0,0,'Taronto bosch!',14,0,100,0,0,0,0,36348,0,'Pygmy Witchdoctor - aggro'),
(35838,0,1,'Mkay, m''ne ta oor!',14,0,100,0,0,0,0,36349,0,'Pygmy Witchdoctor - aggro'),
(35838,0,2,'Eekum Bokum!',14,0,100,0,0,0,0,36346,0,'Pygmy Witchdoctor - aggro');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35838 AND `source_type` = 0 AND `id` = 3;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35838,0,3,0,4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Pygmy Witchdoctor - On Aggro - Yell Line 0 (random)');

-- Lost Isles: the two orcs freed by Weed Whacker say their line and move on (dossier L2 F6, 14236 Weed Whacker).
--
-- What the player sees: on handing in 14236 at Kilag in the Vicious Vale, the two Orc Scouts the reward spell brings (68289 ->
-- 68286 / 68287, entry 35918, 60 s, SummonProperties 719 = personal) each say one line to him, then run off north-east towards
-- the Wild Overlook and are gone 20 s later. Was: two silent orcs standing for 60 s.
-- Sourced: the lines - wiki Weed Whacker "On completion" (BroadcastText 36110, 36113, 36116, 36109) and the two TDB creature_text
-- rows of 35918 (36115, 36111, "Orc Scout to Player", emote 3); all six belong to one BroadcastText block (36109-36116).
-- Ours: one random group 2 with all six lines (groups 0/1 keep the TDB rows), TextRange 5 (the orcs are personal summons),
-- the run towards Kilag's Wild Overlook spot (868.8, 2820.6, 108.8) after 3 s, the despawn after 20 s.
DELETE FROM `creature_text` WHERE `CreatureID` = 35918 AND `GroupID` = 2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(35918,2,0,'$n has cleared a path. We will go ahead.',12,0,100,3,0,0,0,36110,5,'Orc Scout - Weed Whacker complete'),
(35918,2,1,'We will scout ahead to the Wild Overlook and see you there, Kilag.',12,0,100,3,0,0,0,36113,5,'Orc Scout - Weed Whacker complete'),
(35918,2,2,'We should move now.  See you at the Wild Overlook.',12,0,100,3,0,0,0,36116,5,'Orc Scout - Weed Whacker complete'),
(35918,2,3,'We will move ahead, Kilag.',12,0,100,3,0,0,0,36109,5,'Orc Scout - Weed Whacker complete'),
(35918,2,4,'Time to go. I hope that we will meet again, $n.',12,0,100,3,0,0,0,36115,5,'Orc Scout - Weed Whacker complete'),
(35918,2,5,'Do not wait long, Kilag. We will scout ahead.',12,0,100,3,0,0,0,36111,5,'Orc Scout - Weed Whacker complete');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35918 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35918 AND `source_type` = 0 AND `id` IN (0, 1, 2, 3, 4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35918,0,0,0,54,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Orc Scout - On Just Summoned - Say Line 2 (random) to the summoner'),
(35918,0,1,0,54,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Orc Scout - On Just Summoned - Set Run'),
(35918,0,2,0,54,0,100,0,0,0,0,0,0,67,1,3000,3000,0,0,100,1,0,0,0,0,0,0,0,0,'Orc Scout - On Just Summoned - Timed Event 1 in 3 s'),
(35918,0,3,0,59,0,100,0,1,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,0,868.8,2820.6,108.8,0,'Orc Scout - On Timed Event 1 - Run towards the Wild Overlook'),
(35918,0,4,0,59,0,100,0,1,0,0,0,0,41,20000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Orc Scout - On Timed Event 1 - Despawn in 20 s');

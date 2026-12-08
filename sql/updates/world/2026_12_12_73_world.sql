-- Lost Isles (LI-Q2, review round 1 M6): only a captive still held in the cyclone is freed by a dying shaman.
-- 56 had the dying shaman remove the cyclone from the closest captive within 10 yd (id 202) and, separately, tell it to
-- speak and leave (id 205). The walking captive 233186 (own path, no cyclone) could be that closest captive and then spoke
-- and despawned too. Now the shaman only tells the closest captive within 10 yd (id 202, SetData 1 1); the captive acts
-- only if it carries Enveloping Winds 72522 (condition 22 on its id 0): it removes the cyclone itself, says a line and is
-- gone 4 s later. Same visible behaviour for the held captives as 56; ours as in 56.
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (38644, 38574) AND `source_type` = 0 AND `id` IN (202, 205);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38643 AND `source_type` = 0 AND `id` IN (0, 1, 2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38644,0,202,0,6,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,38643,10,0,0,0,0,0,0,'Oomlot Shaman - On Death - Set Data 1 1 on closest Goblin Captive within 10 yd (frees it)'),
(38574,0,202,0,6,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,38643,10,0,0,0,0,0,0,'Oomlot Shaman - On Death - Set Data 1 1 on closest Goblin Captive within 10 yd (frees it)'),
(38643,0,0,1,38,0,100,1,1,1,0,0,0,28,72522,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Goblin Captive - On Data 1 1 (shaman died, still in the cyclone) - Remove Enveloping Winds (No Repeat)'),
(38643,0,1,2,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Goblin Captive - Linked - Say Line 0 (random of 4)'),
(38643,0,2,0,61,0,100,0,0,0,0,0,0,41,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Goblin Captive - Linked - Despawn In 4 s');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 38643 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,38643,0,0,1,1,72522,0,0,0,0,0,'','Goblin Captive - freed only while held in Enveloping Winds');

-- Lost Isles (LI-Q2): Candy Cane's lines (dossier L6 F9).
-- Sourced: wiki 25243 notes (on aggro "But, sweetie...?"; at 10 % one of four yells); creature_text 39426 groups 0 / 1 =
-- TDB both (BroadcastText 39465 / 40623). The other three 10 % yells have no BroadcastText in either TDB: not added.
-- Ours: the 10 % threshold read literally, said once.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39426 AND `source_type` = 0 AND `id` IN (1, 2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39426,0,1,0,4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Candy Cane - On Aggro - Say Line 0'),
(39426,0,2,0,2,0,100,1,0,10,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Candy Cane - Between 0-10% Health - Yell Line 1 (No Repeat)');

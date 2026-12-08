-- Lost Isles (LI-Q2): Sassy Hardwrench 38387's accept lines, quests of L4-L6 (dossiers L4 B2, L5 F5, L6 F9).
-- Sourced: creature_text 38387 groups 1-7 (TDB both, BroadcastText 49974 / 50013 / 50095 / 50097 / 50099 / 50114 /
-- 43948) and the wiki "On accept" notes of 24924 Oomlot Village, 24940 Up the Volcano, 25058 Mine Disposal, 25066 The
-- Pride of Kezan, 25098 The Warchief Wants You, 25243 She Loves Me, She Loves Me NOT!, 25251 Final Confrontation.
-- Nothing said them. Ids 250-256 (R4: LI-Q1 owns Sassy's L1-L3 rows, id 30; 0-4 are her gossip rows).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38387 AND `source_type` = 0 AND `id` BETWEEN 250 AND 256;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38387,0,250,0,19,0,100,0,24924,0,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Sassy Hardwrench - On Quest 24924 Accepted - Say Line 1'),
(38387,0,251,0,19,0,100,0,24940,0,0,0,0,1,2,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Sassy Hardwrench - On Quest 24940 Accepted - Say Line 2'),
(38387,0,252,0,19,0,100,0,25058,0,0,0,0,1,3,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Sassy Hardwrench - On Quest 25058 Accepted - Say Line 3'),
(38387,0,253,0,19,0,100,0,25066,0,0,0,0,1,4,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Sassy Hardwrench - On Quest 25066 Accepted - Say Line 4'),
(38387,0,254,0,19,0,100,0,25098,0,0,0,0,1,5,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Sassy Hardwrench - On Quest 25098 Accepted - Say Line 5'),
(38387,0,255,0,19,0,100,0,25243,0,0,0,0,1,6,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Sassy Hardwrench - On Quest 25243 Accepted - Say Line 6'),
(38387,0,256,0,19,0,100,0,25251,0,0,0,0,1,7,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Sassy Hardwrench - On Quest 25251 Accepted - Say Line 7');

-- Kezan: Do it Yourself (14070) deadbeats - Sudsy Magee's Frostbolt, and the surrender credit for everyone in the fight
-- (dossier KA, F-13 / F-14, KA-13 / KA-14).
--
-- Mop: Sudsy Magee 34878 casts only Bubble Blast; each deadbeat (34835 Bruno, 34876 Frankie, 34877 Jack, 34878 Sudsy) gives
-- the surrender credit at 30 % to the last invoker only, so a second player in the same fight gets nothing.
-- Sourced: TDB 4.4.2 / 12.1.0 SmartAI 34878 "In Combat - Cast 'Frostbolt'" (9672, repeat 3.4-4.7 s, victim, cast flag 64);
-- the four deadbeats' credit row targets 24 (threat list) in both TDBs; wiki Do it Yourself (Sudsy: Frostbolt, Bubble Blast).
DELETE FROM `smart_scripts` WHERE `entryorguid`=34878 AND `source_type`=0 AND `id`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34878,0,9,0,0,0,100,0,0,0,3400,4700,0,11,9672,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Sudsy Magee - In Combat - Cast Frostbolt');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=34878 AND `ScriptName`='';
UPDATE `smart_scripts` SET `target_type`=24 WHERE `entryorguid` IN (34835,34876,34877,34878) AND `source_type`=0 AND `id`=1 AND `action_type`=33;

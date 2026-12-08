-- Stonetalon Mountains (Horde), scope C: a rescued Frightened Peon 41989 runs about before he vanishes (ours, cosmetic).
-- mop's SmartAI sets run and despawns 2 s after the line, standing still and cowering (template addon emote 431); his lines
-- ("Which way to go???") and the quest ("get them out!") say he flees. Neither TDB scripts him.
-- Ours: the line shows 3.5 s, the cower stops and he runs at random within 8 yd meanwhile, then despawns as before.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=41989 AND `AIName`='';
UPDATE `smart_scripts` SET `action_param2`=3500 WHERE `entryorguid`=41989 AND `source_type`=0 AND `id`=2;
UPDATE `smart_scripts` SET `link`=5 WHERE `entryorguid`=41989 AND `source_type`=0 AND `id`=3;
DELETE FROM `smart_scripts` WHERE `entryorguid`=41989 AND `source_type`=0 AND `id` IN (5,6);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(41989,0,5,6,61,0,100,0,0,0,0,0,0,17,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Frightened Peon - Linked To Id 3 - Stop cowering (emote state 0)'),
(41989,0,6,0,61,0,100,0,0,0,0,0,0,89,8,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Frightened Peon - Linked To Id 5 - Random Move 8 yd');

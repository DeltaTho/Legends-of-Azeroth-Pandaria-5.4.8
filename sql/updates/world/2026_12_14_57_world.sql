-- Azshara, Northern Rocketway: Sable Drake 36640 casts Fireball in a fight (Ice Cold 14261).
-- Sourced: Wowhead MoP Classic npc 36640, Abilities tab: Fireball 16101 and nothing else; creature_template.spell1 is
-- 16101 here. The drake had neither AIName nor ScriptName, so it only bit.
-- Ours: the timers.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36640 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36640 AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,
  `event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,
  `action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,
  `target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36640,0,0,0,0,0,100,0,2000,4000,7000,10000,0,11,16101,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Sable Drake - In Combat - Cast Fireball');

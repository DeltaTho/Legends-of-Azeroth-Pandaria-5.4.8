-- Kezan: Pirate Party Crashers (14115) - the pirates do not pull a player who merely walks by (coverage audit 1.6; dossier KB
-- 14115 claim 4).
--
-- Mop: 35200 runs SmartAI with the default aggressive react state and faction 2102 (hostile), so every pirate pulls on sight.
-- Sourced: wiki Pirate Party Crashers Notes ("they will not aggro on the player merely by walking by").
-- Ours: the mechanism - defensive react state on respawn and on every reset (only REACT_AGGRESSIVE creatures pull on sight in
-- this core). A pirate still fights back when attacked, and its pack still assists.
DELETE FROM `smart_scripts` WHERE `entryorguid`=35200 AND `source_type`=0 AND `id` IN (3,4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35200,0,3,0,11,0,100,0,0,0,0,0,0,8,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Pirate Party Crasher - On Respawn - Set Defensive'),
(35200,0,4,0,25,0,100,0,0,0,0,0,0,8,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Pirate Party Crasher - On Reset - Set Defensive');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=35200 AND `ScriptName`='';

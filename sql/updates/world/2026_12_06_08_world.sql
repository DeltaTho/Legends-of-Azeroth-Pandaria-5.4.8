-- Cape of Stranglethorn: Zanzil Zombies (1488) cannibalize when hurt.
--
-- Sourced (behaviour only): comment 26533 2010-12-24 [+5], 1488 2013-04-10 [+1] - zombies "jump to the corpse and proceed to
-- cannibalize it and regain health". Both TDBs' SmartAI of 1488 equals mop's (Contagion of Rot, Zanzil's Elixir on spawn,
-- Birth): no Cannibalize.
-- Ours: 83884 Cannibalize (heals 5 % a second for 10 s) sits beside the zombie's 83867 aura in the id block and is used the same
-- way by mop's Flesh Eater (3): below 50 % health, every 31 s. No corpse check (no corpse is looked for).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 1488 AND `source_type` = 0 AND `id` = 3;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(1488,0,3,0,2,0,100,0,0,50,31000,31000,0,11,83884,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Zanzil Zombie - Health 0-50% (every 31 s) - Cast Cannibalize');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 1488 AND `ScriptName` = '';

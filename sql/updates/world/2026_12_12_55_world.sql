-- Lost Isles (LI-Q2): 24942 Zombies vs. Super Booster Rocket Boots - the Nord zombies count (dossier L4 E1).
-- Sourced: comment npc 38813 2011-03-24 [+2] (the Oystein Nord zombies die to the boots like the others); conditions
-- 13/1/72886 already list 38813 as a target of the boots' fire. The credit row is the one 38753 / 38816 carry (credit
-- 38807 to the killer on any kill). They burn only once LI-C3 adds 38813 to lovolc_spell_boot_damage's filter (L4 EB2);
-- until then a kill by hand counts, as for the other zombies.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 38813 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38813 AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38813,0,0,0,6,0,100,0,0,0,0,0,0,33,38807,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Goblin Zombie (Oystein Nord) - On Death - Quest Credit Zombies vs. Super Booster Rocket Boots');

-- Lost Isles (LI-Q2, coverage list / L6 E7): steam from the released valves (25204 Release the Valves).
-- What the player sees: turning a valve on the oil platform lets out a burst of steam at the valve.
-- Sourced: comment 25204 2013-04-08 (steam from the valves); DBC 73838 "Release The Valves: Dummy to Bunny" (the valves'
-- goober spell, a dummy on bunny 33765 with no script) and 73839 "Cosmetic - Water Steam Impact (Forward Pitch 90
-- degrees)". Ours: the valve object casts 73839 itself on use (SmartAI CAST from a GO needs a unit target: the user; the
-- spell targets its caster, the GO's trigger at the valve) (SmartGameObjectAI on gossip hello, which returns false so
-- the goober's use and credit go on) - the generic ELM bunny 33765 is used world-wide and gets no AI for this.
UPDATE `gameobject_template` SET `AIName` = 'SmartGameObjectAI' WHERE `entry` IN (202609, 202610, 202611, 202612) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (202609, 202610, 202611, 202612) AND `source_type` = 1 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(202609,1,0,0,64,0,100,0,0,0,0,0,0,11,73839,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Valve #1 - On Use - Cast Cosmetic Water Steam Impact'),
(202610,1,0,0,64,0,100,0,0,0,0,0,0,11,73839,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Valve #2 - On Use - Cast Cosmetic Water Steam Impact'),
(202611,1,0,0,64,0,100,0,0,0,0,0,0,11,73839,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Valve #3 - On Use - Cast Cosmetic Water Steam Impact'),
(202612,1,0,0,64,0,100,0,0,0,0,0,0,11,73839,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Valve #4 - On Use - Cast Cosmetic Water Steam Impact');

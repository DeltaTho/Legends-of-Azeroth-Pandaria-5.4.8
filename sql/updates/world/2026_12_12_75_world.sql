-- Lost Isles (LI-Q2, walk LW5 / coordinator ruling): the Lost Caldera camp - Volcanoth Champions fight the Goblin Survivors
-- without end, the service NPCs stay alive, a visiting player is not pulled.
-- What the player sees: in phase 182 the Champions around Doc, Sally, Gobber, Izzy and Ace are locked in fights with the
-- Goblin Survivors (neither side drops below 85 %); Sally keeps selling and repairing; a player walking up to the trainer,
-- vendor or bank is left alone unless he attacks a Champion or a Priest himself.
-- Sourced: Wowhead (tmp\orchestrator\U7-caldera.md: the Champions fight NPCs outside the cave); TDB 12.1.0 phase 182 sniff
-- interleaves 42 Champions with the camp's goblins.
-- Ours: the sparring caps (38850 and 38409, 85 %), the Champions' and Priests' REACT_DEFENSIVE (they no longer pull
-- players on sight), the Champions starting the fight (out of combat every 3-6 s: attack the closest live Goblin Survivor
-- within 20 yd - static NPCs never start a fight by line of sight), Sally 38511 IMMUNE_TO_NPC (template: she is the only
-- service NPC of the camp without it; Doc, Gobber, Izzy, Ace and Hobart have it already).
DELETE FROM `creature_sparring_template` WHERE `creature_id` IN (38850, 38409);
INSERT INTO `creature_sparring_template` (`creature_id`,`health_limit_pct`,`comment`) VALUES
(38850, 85, 'Volcanoth Champion - endless fight with the Goblin Survivors at the Lost Caldera camp (Volcanoth!)'),
(38409, 85, 'Goblin Survivor - endless fight with the Volcanoth Champions at the Lost Caldera camp (Volcanoth!)');
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 512 WHERE `entry` = 38511;
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 38850 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38850 AND `source_type` = 0 AND `id` IN (0, 1, 2);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38851 AND `source_type` = 0 AND `id` IN (1, 2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38850,0,0,0,37,0,100,0,0,0,0,0,0,8,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Volcanoth Champion - On AI Init - Set Defensive'),
(38850,0,1,0,25,0,100,0,0,0,0,0,0,8,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Volcanoth Champion - On Reset - Set Defensive'),
(38850,0,2,0,1,0,100,0,3000,6000,3000,6000,0,49,0,0,0,0,0,0,19,38409,20,0,0,0,0,0,0,'Volcanoth Champion - OOC - Attack closest Goblin Survivor within 20 yd'),
(38851,0,1,0,37,0,100,0,0,0,0,0,0,8,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Volcanoth Priest - On AI Init - Set Defensive'),
(38851,0,2,0,25,0,100,0,0,0,0,0,0,8,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Volcanoth Priest - On Reset - Set Defensive');

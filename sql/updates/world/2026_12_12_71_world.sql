-- Lost Isles (LI-Q2): Gallywix Docks - the orcs and the bodyguards fight without end, Thrall stays with Gallywix
-- (dossier L6 F2, F2b; ruling R6: ours).
-- What the player sees: Orc Battlesworn and Brute Bodyguards that come to blows keep fighting (neither drops below 85 %)
-- instead of killing each other off; Thrall does not leave Gallywix's platform to attack a bodyguard, and still fights
-- Gallywix when a uniformed player arrives (npc_Prince calls his AttackStart; SmartAI::AttackStart ignores the react
-- state, SmartAI::MoveInLineOfSight engages only when aggressive).
-- Sourced: "only the people fighting around the outside are there" (comment 2011-05-23); TDB pairs orcs and bodyguards on
-- the same spots, factions hostile both ways. Ours: the sparring cap (precedent Skull Rock 3197 / 3198 at 85) and
-- Thrall's defensive state. Static pairs start nothing by themselves; this only keeps a fight that starts from ending.
DELETE FROM `creature_sparring_template` WHERE `creature_id` IN (39589, 39591);
INSERT INTO `creature_sparring_template` (`creature_id`,`health_limit_pct`,`comment`) VALUES
(39589, 85, 'Brute Bodyguard - endless fight with the Orc Battlesworn at the Gallywix Docks (Final Confrontation)'),
(39591, 85, 'Orc Battlesworn - endless fight with the Brute Bodyguards at the Gallywix Docks (Final Confrontation)');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 39594 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39594 AND `source_type` = 0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39594,0,0,0,37,0,100,0,0,0,0,0,0,8,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Thrall (Gallywix Docks) - On AI Init - Set Defensive'),
(39594,0,1,0,25,0,100,0,0,0,0,0,0,8,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Thrall (Gallywix Docks) - On Reset - Set Defensive');

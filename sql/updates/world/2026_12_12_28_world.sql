-- Lost Isles: Gallywix names the player and takes off from the Rocket Sling (dossier L2 F4, 14244 Up, Up & Away!).
--
-- What the player sees: on accepting 14244 at Sassy, Trade Prince Gallywix appears by the sling, yells his three lines (the last
-- "Mark my words! I'm gonna get you, <the player>!"), runs to the Rocket Sling and flies off on his own Sling Rocket.
-- Was: Sassy summoned him (so $n was Sassy) for 45 s, while his script cast the rocket at 49 s: he vanished after his last line.
-- Sourced: 68815 "Up, Up & Away!: Quest Accept" summons 36513 at the sniffed spell_target_position (856.168, 2751.02, 118.784), 60 s,
-- SummonProperties 3048 (personal: only the summoner sees him); 68819 -> 68817 summons his Sling Rocket 36514 at the sniffed point
-- (878.42, 2740.18, 130.784; accessory 36403, path npc_fusee_gob = script_waypoint 36514); wiki "Gallywix runs to the rocket sling
-- and takes off"; his three yells (TDB creature_text 36513, "to Player").
-- Ours: the spot by the sling he runs to (3 yd from GO 196439), the timings after his last line, and TextRange 5 on his yells
-- (he is a personal summon of the player; others nearby would hear lines of a Gallywix they cannot see, with another's name).
-- Sassy 36425 id 1 (linked from id 0, the accept line) makes the player cast 68815 (INVOKER_CAST), so the summoner and $n are the player.
UPDATE `smart_scripts` SET `action_type` = 85, `action_param1` = 68815, `action_param2` = 2, `action_param3` = 0, `target_type` = 7,
  `target_x` = 0, `target_y` = 0, `target_z` = 0, `target_o` = 0,
  `comment` = 'Sassy Hardwrench - Linked - Invoker Cast Up, Up & Away!: Quest Accept (summons Gallywix)'
  WHERE `entryorguid` = 36425 AND `source_type` = 0 AND `id` = 1;
-- Actionlist 3651300 (called on Just Summoned): ids 0-2 (say 0 at once, say 1 after 8 s, say 2 after 20 s more) stay.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3651300 AND `source_type` = 9 AND `id` IN (3, 4, 5, 6);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3651300,9,3,0,0,0,100,0,1000,1000,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Trade Prince Gallywix - On Script - Set Run'),
(3651300,9,4,0,0,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,0,876.0,2743.0,122.6,0,'Trade Prince Gallywix - On Script - Run to the Rocket Sling'),
(3651300,9,5,0,0,0,100,0,7000,7000,0,0,0,11,68819,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Trade Prince Gallywix - On Script - Cast Force Cast from Trade Prince Gallywix (his Sling Rocket)'),
(3651300,9,6,0,0,0,100,0,1000,1000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Trade Prince Gallywix - On Script - Despawn');
UPDATE `creature_text` SET `TextRange` = 5 WHERE `CreatureID` = 36513 AND `GroupID` BETWEEN 0 AND 2;

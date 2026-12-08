-- Lost Isles (LI-C2): 25066 The Pride of Kezan - the Gnomeregan Stealth Fighters shoot back (dossier L5 B3).
-- What the player sees: a stealth fighter he attacks returns fire with its machine guns (about 44 damage every 3-4 s and
-- 175 every 9-12 s); a long fight with several of them can bring the Pride of Kezan down (then the parachute of LI-Q2).
-- Sourced: comment 2011 [+3] "I continually got smoked out of the sky"; the guns 73486 (44) / 73485 (175) are spell1-2 of
-- 40785 "Gnomeregan Stealth Fighter Machine Gun", the seat-1 accessory of 39039.
-- Ours: the timers, and the caster - the fighter 39039 fires them itself, not the gun passenger (a passenger that enters
-- combat would melee at level 80 rank 3 and run its evade on a flying vehicle seat); the fighter already fights back today
-- only by melee when the plane comes into reach. In combat only: it never opens fire on its own.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39039 AND `source_type` = 0 AND `id` IN (2, 3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39039, 0, 2, 0, 0, 0, 100, 0, 2000, 3000, 3000, 4000, 0, 11, 73486, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Gnomeregan Stealth Fighter - In Combat - Cast Machine Gun (44)'),
(39039, 0, 3, 0, 0, 0, 100, 0, 6000, 8000, 9000, 12000, 0, 11, 73485, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Gnomeregan Stealth Fighter - In Combat - Cast Machine Gun (175)');

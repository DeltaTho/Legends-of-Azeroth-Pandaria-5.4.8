-- Lost Isles: the Mechachicken fights as the comments describe (dossier L3 F04, 24744 The Biggest Egg Ever).
--
-- What the player sees: pulling a Mechachicken ends his electrical overload at once; in the fight he lobs his Deadly Egg Barrage
-- (2 s cast, about 14 damage in 5 yd) every 5-8 s. Was: the overload stayed on, the barrage was never cast (spell1 71657 is not
-- used by SmartAI; his only row summons the egg on death).
-- Sourced: comments 2010-12-07 ("egg barrage which hits for 14x4 ... every 5 seconds or so", "every 5-8 seconds"), 2010-12-19
-- ("the animation of him shorting out cancels immediately when you aggro"); spells 71657 / 71423 (Spell.dbc).
-- Ours: the first barrage 5-8 s into the fight. An evade reloads the addon auras (71423 back on 233310; 233440's own addon has none).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38224 AND `source_type` = 0 AND `id` IN (1, 2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38224,0,1,0,0,0,100,0,5000,8000,5000,8000,0,11,71657,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Mechachicken - In Combat - Cast Deadly Egg Barrage'),
(38224,0,2,0,4,0,100,0,0,0,0,0,0,28,71423,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Mechachicken - On Aggro - Remove Mechachicken Overload');

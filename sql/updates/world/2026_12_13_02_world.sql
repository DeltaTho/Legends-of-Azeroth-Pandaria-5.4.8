-- Lost Isles: a captured cave painting's marker goes away (coverage list 1 #3; dossier L1 14031 #7 / U5).
--
-- Each marker bunny (37872, 37895, 37896, 37897; invisibility types 5 / 7 / 8 / 9) is seen through a detection aura spell_area gives
-- in area 4778 while 14031 is in the log (70661 / 70678 / 70680 / 70681 "See Invis Target Bunny 1-4"). The markers stayed until
-- the hand-in. Sourced: the retail spells 68349 / 68936 / 68943 / 68937 "Capturing The Unknown: Remove See Invis 1-4" say a capture
-- removed that marker's detection; in 5.4.8 they are a 0.5 s dummy aura only, so the bunny removes the aura itself.
-- Ours: SmartAI id 1 on each bunny removes its own detection aura from the snapping player; spell_area for the four auras is
-- narrowed to 14031 incomplete (status mask 8; was 74 / 11 = incomplete or complete), so the last capture, which completes the
-- quest, clears all markers. After a relog or re-entering the cave while incomplete, spell_area gives all four back (snapping a
-- captured one again gives nothing).
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (37872, 37895, 37896, 37897) AND `source_type` = 0 AND `id` = 1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(37872,0,1,0,8,0,100,0,68280,0,0,0,0,28,70661,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Cave Painting 1 - On Spell Hit Snapflash - Remove See Invis Target Bunny 1 from the player'),
(37895,0,1,0,8,0,100,0,68280,0,0,0,0,28,70678,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Cave Painting 2 - On Spell Hit Snapflash - Remove See Invis Target Bunny 2 from the player'),
(37896,0,1,0,8,0,100,0,68280,0,0,0,0,28,70680,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Cave Painting 3 - On Spell Hit Snapflash - Remove See Invis Target Bunny 3 from the player'),
(37897,0,1,0,8,0,100,0,68280,0,0,0,0,28,70681,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Cave Painting 4 - On Spell Hit Snapflash - Remove See Invis Target Bunny 4 from the player');
UPDATE `spell_area` SET `quest_start_status` = 8, `quest_end_status` = 8 WHERE `spell` IN (70661, 70678, 70680, 70681) AND `area` = 4778 AND `quest_start` = 14031 AND `quest_end` = 14031;

-- Lost Isles: Thrall runs up top (dossier L2 F7, 14326 Meet Me Up Top).
--
-- What the player sees: on accepting 14326 in the captain's cabin of the Vengeance Wake, a Thrall beside him says "I will see you
-- up top, <name>. Thank you again for my freedom!", runs out and up to the deck and disappears where the deck Thrall 36161 stands.
-- Was: the cabin Thrall 36145 (phase 8) said the line and summoned 36622 in his own phase 8 for 10 s, but accepting 14326
-- completes it and moves the player to phase 1024 at once (conditions 25 / 4720 / 4 and spell_area 67854, applied in
-- SetQuestStatus before the accept event) - the player never saw the runner, and 36622 had no AI.
-- Sourced: wiki Meet Me Up Top ("Thrall runs up top"); 69079 "Meet Me Up Top: Summon The Warchief" (36622, 30 s); the line is
-- TDB creature_text 36622 group 0 (36558, sound 20140, "Thrall to Player"), already in mop.
-- Ours: 69079 itself is not used (its DEST_NEARBY_ENTRY target is the cabin Thrall 36145 by condition 13, which the player in
-- 1024 can no longer find); 36145 summons 36622 at his own spot for 30 s (69079's duration) and the runner moves itself to
-- phase 1024 (public: others on the deck in 1024 may see him run past); the line goes to the nearest player (TextRange 5);
-- the run to the deck Thrall's spot (980.924, 3823.16, 11.2704) by path finding, despawn on arrival.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36145 AND `source_type` = 0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36145,0,1,0,19,0,100,0,14326,0,0,0,0,12,36622,1,30000,0,0,0,8,0,0,0,0,993.146,3852.02,3.227,0,'Thrall - On Quest Meet Me Up Top Accepted - Summon Thrall (runs up top, 30 s)');
UPDATE `creature_text` SET `TextRange` = 5 WHERE `CreatureID` = 36622 AND `GroupID` = 0;
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36622 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36622 AND `source_type` = 0 AND `id` IN (0, 1, 2, 3, 4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36622,0,0,0,54,0,100,0,0,0,0,0,0,44,1024,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Thrall - On Just Summoned - Set Phase Mask 1024 (the player''s phase after accepting Meet Me Up Top)'),
(36622,0,1,0,54,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,21,15,0,0,0,0,0,0,0,'Thrall - On Just Summoned - Say Line 0 to the nearest player'),
(36622,0,2,0,54,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Thrall - On Just Summoned - Set Run'),
(36622,0,3,0,54,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,0,980.924,3823.16,11.2704,0,'Thrall - On Just Summoned - Run up to the deck'),
(36622,0,4,0,34,0,100,0,8,1,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Thrall - On Reached the deck - Despawn');

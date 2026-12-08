-- Azshara: 14135 Up a Tree. Buzzsaw cuts Azshara Saplings, each cut sapling drops three Talrendis Snipers.
-- Section A1, dossier A2 (14135 claims 2, 3, 6, 8; 14155 claim 2).
--
-- What the player sees: in the Reprogrammed Shredder, Buzzsaw (key 1) at a sapling within 5 yd in front: three Talrendis
-- Snipers drop around the tree and attack the shredder, the sapling falls and is gone 3 s later (back after 5 min).
-- No snipers stand in the woods beforehand. Buzzsaw's heavy cut hurts nothing but the Talrendis Ancient (its light cone
-- damage on enemies is unchanged). The quest is handed in from the log ("over the radio") and Defend the Gates! follows.
--
-- Sourced: Wowhead 2010-11-27 [+20] (only the targetable sapling, key 1, it falls and 3 snipers come out), 2010-12-21
-- [+8], 2012-05-12 [+3]; DBC 66811 Buzzsaw (effect 1 dummy and effect 2 1001 damage on TARGET_UNIT_CONE_ENTRY, which
-- takes its targets from conditions), 66822 Summon Sniper (35149 at a random spot within 8 yd, 180 s; the sapling's
-- template spell1); both TDBs: no static 35149, quest Flags 589824 (0x10000 = handed in from the log).
-- Ours: three casts per sapling (the comments say 3, one says 3-4), the 3 s corpse, snipers running at the nearest
-- Reprogrammed Shredder.
-- Idempotent: absolute UPDATEs; DELETE + INSERT.

-- Buzzsaw 66811: without conditions the cone-entry effects hit every unit in front, friendly NPCs and players included.
-- SourceGroup is the effect mask: 2 = effect 1 (dummy), 4 = effect 2 (damage).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 66811;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,2,66811,0,0,31,0,3,35162,0,0,'Buzzsaw - dummy on Azshara Sapling'),
(13,2,66811,0,1,31,0,3,35198,0,0,'Buzzsaw - dummy on Talrendis Ancient'),
(13,4,66811,0,0,31,0,3,35198,0,0,'Buzzsaw - damage on Talrendis Ancient');

-- Azshara Sapling 35162. The casts are triggered because the sapling carries UNIT_FLAG_STUNNED.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35162;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35162 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35162,0,0,1,8,0,100,1,66811,0,0,0,0,11,66822,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Azshara Sapling - On Buzzsaw Hit - Summon Sniper (No Repeat)'),
(35162,0,1,2,61,0,100,0,0,0,0,0,0,11,66822,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Azshara Sapling - Linked - Summon Sniper'),
(35162,0,2,3,61,0,100,0,0,0,0,0,0,11,66822,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Azshara Sapling - Linked - Summon Sniper'),
(35162,0,3,4,61,0,100,0,0,0,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Azshara Sapling - Linked - Die (falls)'),
(35162,0,4,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Azshara Sapling - Linked - Despawn in 3 s');

-- Talrendis Sniper 35149: a summoned one goes for the shredder that cut its tree.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35149;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35149 AND `source_type` = 0 AND `id` = 2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35149,0,2,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,19,35129,20,0,0,0,0,0,0,'Talrendis Sniper - On Summoned - Attack closest Reprogrammed Shredder');

-- The static snipers (nine before section F, eight after) are sniffed copies of those summons (neither TDB spawns 35149; they stand in threes 7-15 yd
-- from saplings). They go in the same file as the sapling script: without it the quest would have no snipers.
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM (SELECT `guid` FROM `creature` WHERE `id` = 35149) t);
DELETE FROM `creature` WHERE `id` = 35149;

-- Handed in from the log, as both TDBs (589824).
UPDATE `quest_template` SET `Flags` = 589824 WHERE `ID` = 14135;

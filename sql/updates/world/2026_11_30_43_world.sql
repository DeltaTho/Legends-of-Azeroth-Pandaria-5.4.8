-- Ashenvale: 6621 King of the Foulweald (dossier F, F-7 / F-11).
-- Sourced: only Chief Murgut's basket holds Murgut's Totem (quest text; neither TDB gives 12921 any loot); Senani is the only
-- giver and ender (both TDBs; Karang Amakkar's rows are pre-Cataclysm); Murgut says his aggro line (his creature_text group 0,
-- both TDBs: the row was a LINK nothing linked to); one banner at a time on the mound (TDB condition 17/20737); the mound's map
-- area belongs to the Murgut's Totem objective (index 0, objective 257447, TDB 12.1.0), not old-format index 5.
-- Waves one attacker at a time, Chief Murgut after the seventh (wiki Notes; comment 2011-02-27 "one by one ... after about 7-8
-- kills"); the 12 s spacing and Murgut's 180 s are ours.
DELETE FROM `creature_loot_template` WHERE `entry`=12921 AND `item`=16976;
DELETE FROM `creature_queststarter` WHERE `id`=12757 AND `quest`=6621;
DELETE FROM `creature_questender` WHERE `id`=12757 AND `quest`=6621;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=12918 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=12918 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(12918,0,0,1,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,21,100,0,0,0,0,0,0,0,'Chief Murgut - On Just Summoned - Attack Closest Player'),
(12918,0,1,0,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Chief Murgut - Linked - Say Line 0'),
(12918,0,2,3,6,0,100,0,0,0,0,0,0,11,20818,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Chief Murgut - On Death - Cast Summon Foulweald Totem Basket'),
(12918,0,3,0,61,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Chief Murgut - Linked - Say Line 1');
DELETE FROM `event_scripts` WHERE `id`=6721;
INSERT INTO `event_scripts` (`id`,`delay`,`command`,`datalong`,`datalong2`,`dataint`,`x`,`y`,`z`,`o`) VALUES
(6721,0,10,12921,120000,0,2235.62,-1513.57,90.4863,4.65774),
(6721,12,10,12921,120000,0,2235.66,-1587.98,86.2744,1.68378),
(6721,24,10,12921,120000,0,2276.14,-1536.84,90.5515,3.50258),
(6721,36,10,12921,120000,0,2195.59,-1550.55,86.5951,6.276),
(6721,48,10,12921,120000,0,2235.62,-1513.57,90.4863,4.65774),
(6721,60,10,12921,120000,0,2235.66,-1587.98,86.2744,1.68378),
(6721,72,10,12921,120000,0,2276.14,-1536.84,90.5515,3.50258),
(6721,84,10,12918,180000,0,2195.59,-1550.55,86.5951,6.276);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceEntry`=20737;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,20737,0,0,30,0,178205,40,0,1,0,0,'','Summon Banner only if no Senani banner within 40 yd');
UPDATE `quest_poi` SET `ObjectiveIndex`=0,`QuestObjectiveId`=257447 WHERE `QuestID`=6621 AND `Idx1`=1;

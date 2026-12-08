-- Azshara, Lake Mennar: Survey the Lakeshore (14202). Ships with spell_azshara_escorting_a_surveyor and
-- spell_azshara_survey_complete (zone_azshara_a2.cpp).
-- Sourced: the beacon, the three markers, the surveyor's and the shades' lines (broadcast_text 35836-35849, 35858-35865),
-- the shade timers (both TDBs), the marker positions (Wowhead 2010-11-26 [+5]: West 34,76 North 34,71 East 37,74), "the
-- beacon is refused until you click the buff off" as a retail fault (2011-01-06 [+6], 2010-12-20 [+40]).
-- Ours: how the surveyor leaves (he is unsummoned when Escorting a Surveyor goes: turn-in, abandon, leaving Lake Mennar
-- and the Rocketway Exchange, map change, the 1 h timeout).

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (35485, 35503) AND `ScriptName` = '';

-- The surveyor belongs to its summoner. It stored "closest player within 5 yd" and gave that player Escorting a Surveyor
-- 67570 and, after the first marker, its follow. Store the owner instead (target 23) and let the owner cast 67570 on
-- himself (cast flags 0x10 force target self | 0x02 triggered): 67570 now has spell_area rows (below), and a creature
-- caster would fail SpellInfo::CheckLocation there (no player to test the quest rows with).
UPDATE `smart_scripts` SET `target_type` = 23, `target_param1` = 0 WHERE `entryorguid` = 35485 AND `source_type` = 0 AND `id` = 0;
UPDATE `smart_scripts` SET `action_param2` = 18 WHERE `entryorguid` = 35485 AND `source_type` = 0 AND `id` = 1;

-- A dead surveyor left 67570 on the player for up to an hour, and the beacon (67569 excludeCasterAuraSpell 67570) said
-- "You can't do that yet" until the buff was clicked off. Remove it when he dies.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35485 AND `source_type` = 0 AND `id` = 20;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
 `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,
 `action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,
 `target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35485,0,20,0,6,0,100,0,0,0,0,0,0,28,67570,0,0,0,0,0,23,0,0,0,0,0,0,0,0,'Goblin Surveyor Jr. Grade - On Death - Remove Escorting a Surveyor from owner');

-- The same after a relog: the aura was saved, the guardian is not.
DELETE FROM `spell_custom_attribute` WHERE `spell` = 67570 AND `attribute` = 'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB';
INSERT INTO `spell_custom_attribute` (`spell`,`attribute`,`comment`) VALUES
(67570,'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB','Escorting a Surveyor (14202): the guardian is not saved, so neither is its aura');

-- 67597 Quest Complete (the quest's RewardSpell, SCRIPT_EFFECT bp 67570) has no handler, so the aura and the 1 h surveyor
-- outlived the turn-in and an abandon. spell_area rows without autocast: the aura is stripped as soon as 14202 is neither
-- incomplete nor complete (status mask 10). Areas = AreaGroup 3171 of 67569 / 67570 (1234 Lake Mennar, 4830 Orgrimmar
-- Rocketway Exchange). The AuraScript unsummons the surveyor when the aura goes.
DELETE FROM `spell_area` WHERE `spell` = 67570;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(67570,1234,14202,0,0,0,2,0,10,0),
(67570,4830,14202,0,0,0,2,0,10,0);
DELETE FROM `spell_script_names` WHERE `spell_id` = 67570;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (67570,'spell_azshara_escorting_a_surveyor');

-- The markers' ids 2 and 9 remove and add npcflag 512, which is UNIT_NPC_FLAG_VENDOR_FOOD (template npcflag 0): after its
-- first survey each marker showed a vendor cursor and opened an empty vendor window. Drop both rows.
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (-243096,-243097,-243098) AND `source_type` = 0 AND `id` IN (2, 9);
UPDATE `smart_scripts` SET `link` = 0 WHERE `entryorguid` IN (-243096,-243097,-243098) AND `source_type` = 0 AND `id` = 8;

-- A marker enters SmartAI phase 1 on the surveyor's signal and leaves it only through its own list, which starts when
-- Surveying 67588 lands about a second later. A surveyor that went in that second (death, and now also a dropped buff)
-- left the marker in phase 1, deaf to every surveyor until a restart. On entering phase 1 it now arms a 10 s timer that
-- the Surveying hit disarms; if the hit never comes the marker returns to phase 0.
UPDATE `smart_scripts` SET `link` = 10 WHERE `entryorguid` IN (-243096,-243097,-243098) AND `source_type` = 0 AND `id` = 1;
UPDATE `smart_scripts` SET `link` = 11 WHERE `entryorguid` IN (-243096,-243097,-243098) AND `source_type` = 0 AND `id` = 6;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (-243096,-243097,-243098) AND `source_type` = 0 AND `id` IN (10, 11, 12);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
 `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,
 `action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,
 `target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-243096,0,10,0,61,0,100,0,0,0,0,0,0,67,35486,10000,10000,0,0,0,1,0,0,0,0,0,0,0,0,'Survey Equipment - Linked To Id 1 - Create Timed Event (survey never started)'),
(-243096,0,11,0,61,0,100,0,0,0,0,0,0,74,35486,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Survey Equipment - Linked To Id 6 - Remove Timed Event'),
(-243096,0,12,0,59,1,100,0,35486,0,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Survey Equipment - On Timed Event Triggered - Set Phase 0'),
(-243097,0,10,0,61,0,100,0,0,0,0,0,0,67,35486,10000,10000,0,0,0,1,0,0,0,0,0,0,0,0,'Survey Equipment - Linked To Id 1 - Create Timed Event (survey never started)'),
(-243097,0,11,0,61,0,100,0,0,0,0,0,0,74,35486,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Survey Equipment - Linked To Id 6 - Remove Timed Event'),
(-243097,0,12,0,59,1,100,0,35486,0,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Survey Equipment - On Timed Event Triggered - Set Phase 0'),
(-243098,0,10,0,61,0,100,0,0,0,0,0,0,67,35486,10000,10000,0,0,0,1,0,0,0,0,0,0,0,0,'Survey Equipment - Linked To Id 1 - Create Timed Event (survey never started)'),
(-243098,0,11,0,61,0,100,0,0,0,0,0,0,74,35486,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Survey Equipment - Linked To Id 6 - Remove Timed Event'),
(-243098,0,12,0,59,1,100,0,35486,0,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Survey Equipment - On Timed Event Triggered - Set Phase 0');

-- The marker's Survey Complete (67585 North, 67586 West, 67587 East: kill credit for everybody within 100 yd of the
-- marker) was cast once at each player within 15 yd, and not at all when nobody stood that close at the end of the 22 s:
-- a player who fought the shades a little way off got nothing and the marker stayed shut for 30 s more. The spell is an
-- area spell around its caster; the marker casts it on itself. Its targets have no conditions, so it credited every
-- player with the quest within 100 yd, surveyor or not: the SpellScript keeps the players whose surveyor did the survey
-- (ours: no source says who was credited).
UPDATE `smart_scripts` SET `target_type` = 1, `target_param1` = 0 WHERE `entryorguid` IN (-243096,-243097,-243098) AND `source_type` = 0 AND `id` = 4;
DELETE FROM `spell_script_names` WHERE `spell_id` IN (67585, 67586, 67587);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(67585,'spell_azshara_survey_complete'),
(67586,'spell_azshara_survey_complete'),
(67587,'spell_azshara_survey_complete');

-- After "I got it!" the surveyor followed at distance 0, angle 0 (SmartAI::SetFollow takes both as given): she stood
-- inside the player. 1 yd is the distance she follows at from her summon (PET_FOLLOW_DIST); the angle is in whole
-- radians, 2 is beside and a little behind.
UPDATE `smart_scripts` SET `action_param1` = 1, `action_param2` = 2 WHERE `entryorguid` = 35485 AND `source_type` = 0 AND `id` = 13;

-- Shade of Hate: Burning Hatred 80819 (DoT and 50% snare) every 3 s; both TDBs 2000-4500 then 12000-20000.
UPDATE `smart_scripts` SET `event_param1` = 2000, `event_param2` = 4500, `event_param3` = 12000, `event_param4` = 20000
 WHERE `entryorguid` = 35503 AND `source_type` = 0 AND `id` = 2;
-- Shades are summoned for 10 min (67581) and stood out the rest of them where a survey was left: one that evades, or
-- finds nobody to attack within 20 s of its summon, leaves (ours).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35503 AND `source_type` = 0 AND `id` IN (4, 5);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
 `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,
 `action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,
 `target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35503,0,4,0,7,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Shade of Hate - On Evade - Despawn'),
(35503,0,5,0,1,0,100,0,20000,20000,20000,20000,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Shade of Hate - Out of Combat 20 s - Despawn');
-- its text group held 35859 twice; the block's unused 35858 takes the second place
UPDATE `creature_text` SET `Text` = 'Leave ... this ... place ...', `BroadcastTextId` = 35858
 WHERE `CreatureID` = 35503 AND `GroupID` = 0 AND `ID` = 1;

-- Surveyor lines of the block that were left out: 35836 on the summon (Wowhead npc 35485), 35865 when a shade dies.
DELETE FROM `creature_text` WHERE `CreatureID` = 35485 AND ((`GroupID` = 0 AND `ID` = 3) OR (`GroupID` = 3 AND `ID` = 3));
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(35485,0,3,'I ain''t ''fraid of no ghost!',12,0,100,0,0,0,0,35836,0,'Goblin Surveyor Jr. Grade - summoned'),
(35485,3,3,'...and stay dead!',12,0,100,0,0,0,0,35865,0,'Goblin Surveyor Jr. Grade - shade killed');

-- Map areas: the West and East objectives sat on each other's markers. Marker 243098 (2563,-5263) casts West Survey
-- Complete 67586 (credit 35488, objective 0, id 266976); marker 243097 (2637,-5434) casts East 67587 (credit 35489,
-- objective 2, id 266978). Area 2 is at (2583,-5238), area 3 at (2628,-5440); TDB 1210 has them this way round.
UPDATE `quest_poi` SET `ObjectiveIndex` = 0, `QuestObjectiveId` = 266976 WHERE `QuestID` = 14202 AND `Idx1` = 2;
UPDATE `quest_poi` SET `ObjectiveIndex` = 2, `QuestObjectiveId` = 266978 WHERE `QuestID` = 14202 AND `Idx1` = 3;

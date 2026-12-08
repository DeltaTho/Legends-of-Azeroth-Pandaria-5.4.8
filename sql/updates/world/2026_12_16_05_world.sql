-- Azshara, Hacking the Construct (14430): the quest has an objective, and the Arcane Construct 36599 can be hacked.
-- Before: no quest_objective row and SpecialFlags 0, so Player::CanCompleteQuest found nothing open and the quest was
-- complete on accept; the construct's gossip (menu 10825, text 15010) had no option and the creature no script.
-- Sourced:
--   * objective "Arcane Construct Hacked": quest_template.AreaDescription (5.4.8 client data) and the Wowhead MoP Classic
--     objective list;
--   * the scene, Wowhead quest 14430 2010-12-21 [+21]: the construct's text box, the player's line "Um... Al'teth ... la
--     c'tolgar? Or something." (broadcast_text 36528), the chat line "The Arcane Construct surges with uncontrolled
--     arcane energies." (36535), then it "wanders forward and attacks all of the nearby Apprentice Illuminators and
--     Apprentice Investigators. It kills them by charring them to the bone with an arcane aoe blast before it itself
--     dies away";
--   * the blast: creature_template.spell1 of 36599 = 68998 Arcane Chaos, a dummy at the caster on TARGET_UNIT_DEST_AREA_ENTRY
--     within 40 yd, i.e. a spell that needs an entry list and a reaction on its targets, both missing;
--   * Andorel's progress text: Wowhead MoP Classic quest page;
--   * back within about 2 min: both TDBs have a 120 s spawn time (300 here).
-- Ours: the objective id 999430 (no TDB has an objective row; checked unused); the option only while 14430 is in progress;
-- credit when the line is chosen, for the speaker, his party in range (SmartAI GROUPEVENTHAPPENS) and any other player
-- on the quest within 30 yd, who would otherwise wait for the next construct, and again at the blast and when it dies
-- away for one who walked up during the scene and watched it; the spawn time 60 s, which with the 60 s a
-- corpse lies makes the construct return 2 min after it dies; the walk-to point
-- 4297.5,-6281.0 (22 yd from the construct towards the two apprentices that stand there in both TDB layouts) and the
-- timing (line, 2 s, walk 10 s, blast, 2.5 s, dies); the apprentices die by their own hand on the hit, so an untapped
-- one gives no loot or experience (the construct is the killer in the story); one a player had already tapped still
-- pays that player.
-- The objective and the script are one file on purpose: the script's event-credit row is rejected at load unless the
-- quest has SpecialFlags 2.

-- 1. Objective (the shape Player::AreaExploredOrEventHappens counts: type 10, object -1; 87 quests use it). The quest_poi
--    row of the construct (Idx1 1, ObjectiveIndex 16, the event-objective index of this client) is already right.
UPDATE `quest_template_addon` SET `SpecialFlags` = `SpecialFlags` | 2 WHERE `ID` = 14430;
DELETE FROM `quest_objective` WHERE `questId` = 14430;
INSERT INTO `quest_objective` (`questId`,`id`,`index`,`type`,`objectId`,`amount`,`flags`,`description`) VALUES
(14430, 999430, 0, 10, -1, 0, 0, 'Arcane Construct Hacked');

DELETE FROM `quest_request_items` WHERE `ID` = 14430;
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`CompletionText`,`VerifiedBuild`) VALUES
(14430, 0, 0, 'Did it work? Tell me everything! Describe the looks on their faces!', 0);

-- 2. The player's line.
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 10825;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,
  `OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`)
SELECT 10825, 0, 0, b.`Text`, 36528, 1, 1, 0, 0, 0, 0, NULL, 0, 0 FROM `broadcast_text` b WHERE b.`ID` = 36528;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10825;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10825,0,0,0,9,0,14430,0,0,0,0,0,'','Arcane Construct - the command phrase only while Hacking the Construct is in progress');

-- 3. The chat line.
DELETE FROM `creature_text` WHERE `CreatureID` = 36599;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,
  `SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 36599, 0, 0, b.`Text`, 16, 0, 100, 0, 0, 0, 0, 36535, 0, 'Arcane Construct - hacked' FROM `broadcast_text` b WHERE b.`ID` = 36535;

-- 4. Arcane Chaos hits the apprentices only.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 68998;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,68998,0,0,31,0,3,36592,0,0,0,0,'','Arcane Chaos - Apprentice Investigator'),
(13,1,68998,0,1,31,0,3,36593,0,0,0,0,'','Arcane Chaos - Apprentice Illuminator');

-- 5. The construct. The gossip flag it drops comes back with the respawn (Creature::setDeathState, JUST_RESPAWNED).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36599;
DELETE FROM `smart_scripts` WHERE (`entryorguid` = 36599 AND `source_type` = 0) OR (`entryorguid` = 3659900 AND `source_type` = 9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
  `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,
  `action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,
  `target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36599,0,0,1,62,0,100,0,10825,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Arcane Construct - On Gossip Select 10825/0 - Close Gossip'),
(36599,0,1,2,61,0,100,0,0,0,0,0,0,26,14430,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Arcane Construct - Linked - Group Event Happens 14430 (speaker and party in range)'),
(36599,0,2,3,61,0,100,0,0,0,0,0,0,15,14430,0,0,0,0,0,17,0,30,0,0,0,0,0,0,'Arcane Construct - Linked - Event Happens 14430 (players on the quest within 30 yd)'),
(36599,0,3,4,61,0,100,0,0,0,0,0,0,83,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Arcane Construct - Linked - Remove Gossip Flag (back on respawn)'),
(36599,0,4,0,61,0,100,0,0,0,0,0,0,80,3659900,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Arcane Construct - Linked - Run Actionlist 3659900'),
(3659900,9,0,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Arcane Construct - Actionlist - Emote: surges with uncontrolled arcane energies'),
(3659900,9,1,0,0,0,100,0,2000,2000,0,0,0,59,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Arcane Construct - Actionlist - Walk'),
(3659900,9,2,0,0,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,0,4297.5,-6281.0,95.4,0,'Arcane Construct - Actionlist - Wander forward towards the apprentices (point ours)'),
(3659900,9,3,0,0,0,100,0,10000,10000,0,0,0,11,68998,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Arcane Construct - Actionlist - Cast Arcane Chaos (apprentices within 40 yd)'),
(3659900,9,4,0,0,0,100,0,0,0,0,0,0,15,14430,0,0,0,0,0,17,0,30,0,0,0,0,0,0,'Arcane Construct - Actionlist - Event Happens 14430 (players on the quest within 30 yd at the blast)'),
(3659900,9,5,0,0,0,100,0,2500,2500,0,0,0,15,14430,0,0,0,0,0,17,0,30,0,0,0,0,0,0,'Arcane Construct - Actionlist - Event Happens 14430 (players on the quest within 30 yd as it dies)'),
(3659900,9,6,0,0,0,100,0,0,0,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Arcane Construct - Actionlist - Die (dies away)');

-- 6. The apprentices are charred by the blast (ids 0-1 of 36592 and 0-2 of 36593 are their fight; untouched).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (36592, 36593);
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND ((`entryorguid` = 36592 AND `id` = 2) OR (`entryorguid` = 36593 AND `id` = 3));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
  `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,
  `action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,
  `target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36592,0,2,0,8,0,100,0,68998,0,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Apprentice Investigator - On Spellhit Arcane Chaos - Die'),
(36593,0,3,0,8,0,100,0,68998,0,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Apprentice Illuminator - On Spellhit Arcane Chaos - Die');

-- 7. Back for the next player 2 min after it dies: Creature::setDeathState adds the corpse time (60 s) to the spawn time.
UPDATE `creature` SET `spawntimesecs` = 60 WHERE `id` = 36599;

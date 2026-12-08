-- Azshara, Warlord Krogg 42641 (Where Is My Warfleet? 26324, Ready the Ground Troops 26374): his greeting fits the
-- player, and he addresses the Axebite Warriors.
--
-- Sourced: comment 2010-11-27 and reply (a low-level character is told "...we need soldiers who are a bit more...
-- battle-hardened... continue your training!", a level 80 one is "a fellow veteran of the Northrend campaign");
-- comment 2011-06-29 (he "occasionally strides over to the group" of Axebite Warriors 42647 "and delivers an
-- inspirational speech", five lines quoted, "some lines are randomly chosen", alternatives of the first line listed);
-- broadcast_text 42642-42654: thirteen lines in five runs of one emote each (1, 274, 5, 25, 15), and the quoted speech
-- is one line of each run in that order.
-- Ours: the level 80 cut; 16321 ("A soldier could get into a lot of trouble in a town like this.") while Ready the
-- Ground Troops is in the log; every time, distance and position of the speech; the warriors' roar at its end.

-- 1. Gossip text of menu 11668 (three texts, no conditions: Player::GetGossipTextId kept whichever row came last).
--    The three sets of conditions exclude each other, so the row order does not matter.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 11668 AND `SourceEntry` IN (16319, 16320, 16321);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,
  `ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14, 11668, 16319, 0, 0, 27, 0, 80, 2, 0, 0, 0, 0, '', 'Warlord Krogg: "continue your training" below level 80'),
(14, 11668, 16319, 0, 0, 9, 0, 26374, 0, 0, 1, 0, 0, '', 'Warlord Krogg: ... and Ready the Ground Troops not in the log'),
(14, 11668, 16320, 0, 0, 27, 0, 80, 3, 0, 0, 0, 0, '', 'Warlord Krogg: veteran greeting at level 80 or higher'),
(14, 11668, 16320, 0, 0, 9, 0, 26374, 0, 0, 1, 0, 0, '', 'Warlord Krogg: ... and Ready the Ground Troops not in the log'),
(14, 11668, 16321, 0, 0, 9, 0, 26374, 0, 0, 0, 0, 0, '', 'Warlord Krogg: AWOL text while Ready the Ground Troops is in the log');

-- 2. The speech: one line of each run, as quoted. (Both TDBs carry two of the thirteen lines and no script.)
DELETE FROM `creature_text` WHERE `CreatureID` = 42641;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 42641, g.grp, g.idx, b.`Text`, 12, 0, 100, b.`EmotesID`, 0, 0, 0, b.`ID`, 0, g.cmt
FROM `broadcast_text` b JOIN (
  SELECT 42642 AS id, 0 AS grp, 0 AS idx, 'Warlord Krogg - speech 1' AS cmt
  UNION ALL SELECT 42643, 0, 1, 'Warlord Krogg - speech 1'
  UNION ALL SELECT 42644, 0, 2, 'Warlord Krogg - speech 1'
  UNION ALL SELECT 42645, 1, 0, 'Warlord Krogg - speech 2'
  UNION ALL SELECT 42646, 1, 1, 'Warlord Krogg - speech 2'
  UNION ALL SELECT 42647, 1, 2, 'Warlord Krogg - speech 2'
  UNION ALL SELECT 42648, 2, 0, 'Warlord Krogg - speech 3'
  UNION ALL SELECT 42649, 2, 1, 'Warlord Krogg - speech 3'
  UNION ALL SELECT 42650, 2, 2, 'Warlord Krogg - speech 3'
  UNION ALL SELECT 42651, 3, 0, 'Warlord Krogg - speech 4'
  UNION ALL SELECT 42652, 4, 0, 'Warlord Krogg - speech 5'
  UNION ALL SELECT 42653, 4, 1, 'Warlord Krogg - speech 5'
  UNION ALL SELECT 42654, 4, 2, 'Warlord Krogg - speech 5'
) g ON g.id = b.`ID`;

-- 3. SmartAI. Every 4-6 minutes out of combat he walks the 11 yd from his post (3528.7, -6686.4) to the front of the
--    two ranks of warriors (x 3532-3536, y -6667..-6684, facing west), speaks, and walks back.
--    Opening a quest giver's gossip stops his movement (HandleGossipHelloOpcode) and a stopped point move counts as
--    arrived: npc_azshara_warlord_krogg (zone_azshara_d1.cpp, a SmartAI that does nothing else) takes the walk up
--    again on the next update, so a gossip does not stop him. The walk back is still repeated 15 s and 81 s later.
UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = 'npc_azshara_warlord_krogg' WHERE `entry` = 42641;
DELETE FROM `smart_scripts` WHERE (`entryorguid` = 42641 AND `source_type` = 0) OR (`entryorguid` = 4264100 AND `source_type` = 9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
  `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,
  `action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,
  `target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42641,0,0,0,1,0,100,0, 120000,180000,240000,360000,0, 80,4264100,0,0,0,0,0, 1,0,0,0,0, 0,0,0,0,'Warlord Krogg - Out of Combat - Run Script (speech to the Axebite Warriors)'),
(4264100,9,0,0,0,0,100,0, 0,0,0,0,0, 59,0,0,0,0,0,0, 1,0,0,0,0, 0,0,0,0,'Warlord Krogg - On Script - Walk'),
(4264100,9,1,0,0,0,100,0, 0,0,0,0,0, 69,1,0,0,0,0,0, 8,0,0,0,0, 3527.5,-6675.5,96.5,0,'Warlord Krogg - On Script - Move to the front of the warriors'),
(4264100,9,2,0,0,0,100,0, 7000,7000,0,0,0, 66,0,0,0,0,0,0, 8,0,0,0,0, 0,0,0,0.05,'Warlord Krogg - On Script - Face the warriors'),
(4264100,9,3,0,0,0,100,0, 1000,1000,0,0,0, 1,0,0,0,0,0,0, 1,0,0,0,0, 0,0,0,0,'Warlord Krogg - On Script - Say 0'),
(4264100,9,4,0,0,0,100,0, 6000,6000,0,0,0, 1,1,0,0,0,0,0, 1,0,0,0,0, 0,0,0,0,'Warlord Krogg - On Script - Say 1'),
(4264100,9,5,0,0,0,100,0, 6000,6000,0,0,0, 1,2,0,0,0,0,0, 1,0,0,0,0, 0,0,0,0,'Warlord Krogg - On Script - Say 2'),
(4264100,9,6,0,0,0,100,0, 6000,6000,0,0,0, 1,3,0,0,0,0,0, 1,0,0,0,0, 0,0,0,0,'Warlord Krogg - On Script - Say 3'),
(4264100,9,7,0,0,0,100,0, 5000,5000,0,0,0, 1,4,0,0,0,0,0, 1,0,0,0,0, 0,0,0,0,'Warlord Krogg - On Script - Say 4'),
(4264100,9,8,0,0,0,100,0, 2000,2000,0,0,0, 5,15,0,0,0,0,0, 11,42647,30,0,0, 0,0,0,0,'Warlord Krogg - On Script - Axebite Warriors roar'),
(4264100,9,9,0,0,0,100,0, 4000,4000,0,0,0, 69,2,0,0,0,0,0, 8,0,0,0,0, 3528.68,-6686.35,96.36,0,'Warlord Krogg - On Script - Move back to his post'),
(4264100,9,10,0,0,0,100,0, 7000,7000,0,0,0, 66,0,0,0,0,0,0, 1,0,0,0,0, 0,0,0,0,'Warlord Krogg - On Script - Face as spawned'),
(4264100,9,11,0,0,0,100,0, 15000,15000,0,0,0, 69,3,0,0,0,0,0, 8,0,0,0,0, 3528.68,-6686.35,96.36,0,'Warlord Krogg - On Script - Move back to his post again (a gossip stops his walk)'),
(4264100,9,12,0,0,0,100,0, 6000,6000,0,0,0, 66,0,0,0,0,0,0, 1,0,0,0,0, 0,0,0,0,'Warlord Krogg - On Script - Face as spawned'),
(4264100,9,13,0,0,0,100,0, 60000,60000,0,0,0, 69,4,0,0,0,0,0, 8,0,0,0,0, 3528.68,-6686.35,96.36,0,'Warlord Krogg - On Script - Move back to his post once more'),
(4264100,9,14,0,0,0,100,0, 6000,6000,0,0,0, 66,0,0,0,0,0,0, 1,0,0,0,0, 0,0,0,0,'Warlord Krogg - On Script - Face as spawned');

-- Azshara, Mysterious Azsharite (14370): some humanoid-shaped Azsharite Formations hold a Crystallized Note.
-- Formations 152620 (display 2590) and 152621 (display 2591) list items 10839 and 10840 Crystallized Note (page texts
-- 1311-1314) at -100, a quest-only drop. The only quest that names them is the retired vanilla 3602 "Azsharite", so
-- Player::HasQuestForItem never passed and the notes never dropped.
-- Sourced: Wowhead quest 14370, 2012-09-01 [+7] (the notes and their text) and the replies to 2010-11-26 [+10] ("looted
-- four humanoid shapes, only got two notes, each note was different").
-- Ours: the rate. One formation in two gives a note (group 1, 25 % each, so never both), from that single count. The
-- notes drop only while 14370 is in progress, so the formations stay closed to everyone else as before.
-- A note is unique (maxcount 1): it is offered only to a player who does not hold that note yet (bags or bank), so it
-- cannot be left in the formation as an item nobody can take, and a player finds each note once ("each note was
-- different").
UPDATE `gameobject_loot_template` SET `ChanceOrQuestChance` = 25, `groupid` = 1
 WHERE `entry` IN (152620, 152621) AND `item` IN (10839, 10840);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 4 AND `SourceGroup` IN (152620, 152621) AND `SourceEntry` IN (10839, 10840);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(4,152620,10839,0,0,9,0,14370,0,0,0,0,0,'','Crystallized Note - Mysterious Azsharite in progress'),
(4,152620,10839,0,0,2,0,10839,1,1,1,0,0,'','Crystallized Note - does not hold this note yet'),
(4,152620,10840,0,0,9,0,14370,0,0,0,0,0,'','Crystallized Note - Mysterious Azsharite in progress'),
(4,152620,10840,0,0,2,0,10840,1,1,1,0,0,'','Crystallized Note - does not hold this note yet'),
(4,152621,10839,0,0,9,0,14370,0,0,0,0,0,'','Crystallized Note - Mysterious Azsharite in progress'),
(4,152621,10839,0,0,2,0,10839,1,1,1,0,0,'','Crystallized Note - does not hold this note yet'),
(4,152621,10840,0,0,9,0,14370,0,0,0,0,0,'','Crystallized Note - Mysterious Azsharite in progress'),
(4,152621,10840,0,0,2,0,10840,1,1,1,0,0,'','Crystallized Note - does not hold this note yet');

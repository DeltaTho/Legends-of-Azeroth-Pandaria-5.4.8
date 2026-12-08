-- Azshara, Valormok: the offer order of the four offensive quests. Section C3, dossier C7-valormok-offensive.
-- Before: Blacken the Skies 24430, Let Them Feast on Fear 24433, Commando Drop 24434 and The Conquest of Azshara 24439 had
-- no prerequisite at all and were offered on arrival (neither TDB has a quest_template_addon row for them either).
-- Sourced (Wowhead 24439, 2010-12-27 Siatia +17 and the replies Cierona +5, Rawveggie +7, henrikl1337 +1; wiki infoboxes):
--   24430 after Chawg's two quests (24433, Where's My Head? 14462) and after Kroum's line, which ends in Push the Button! 14477
--         (wiki: previous = Rigged to Blow, Push the Button!)
--   24439 after 24430 (wiki: previous) and Commando Drop 24434
--   24434 after Airborne Again 24497 (wiki: previous)
-- Ours: 24433 after 24497 (Chawg is the ender of 24497 and offers 24433 together with 14462, which the zone's sequencing
--   file gates on 24497).
-- PrevQuestID carries one predecessor, source-19 conditions the others (all rows positive, all quests Horde-only).
-- The (24434, 24497) value is also written by the zone's sequencing file (2026_12_17_8x); both set the same value.
-- Depends on: 14477 being completable (section C4), or 24430 and everything after it is out of reach.

INSERT IGNORE INTO `quest_template_addon` (`ID`) VALUES (24430),(24433),(24434),(24439);
UPDATE `quest_template_addon` SET `PrevQuestID` = 14477 WHERE `ID` = 24430;
UPDATE `quest_template_addon` SET `PrevQuestID` = 24497 WHERE `ID` IN (24433, 24434);
UPDATE `quest_template_addon` SET `PrevQuestID` = 24430 WHERE `ID` = 24439;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` IN (24430, 24439);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,24430,0,0,8,0,24433,0,0,0,0,0,'','Blacken the Skies requires Let Them Feast on Fear'),
(19,0,24430,0,0,8,0,14462,0,0,0,0,0,'','Blacken the Skies requires Where''s My Head?'),
(19,0,24439,0,0,8,0,24434,0,0,0,0,0,'','The Conquest of Azshara requires Commando Drop');

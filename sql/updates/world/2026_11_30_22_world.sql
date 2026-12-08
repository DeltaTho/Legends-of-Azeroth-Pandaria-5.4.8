-- Ashenvale (Horde) S3: Krokk / lumber camp chain order (dossier C 13865 13870 13871 13873 24463). Sourced: wiki infoboxes and
-- comments as below; the links themselves are in neither TDB (ours from the sources). R1: 13875 keeps PrevQuestID 13873.
-- Krokk / lumber camp chain order (wiki infoboxes and the Krokk page; comments 13871 2011-06-12 [+24], 13873 2010-12-23 [+32],
-- 13808 2011-08-26 "I only accepted the first 2 quests he gives"). Neither TDB has these links: OURS, from the sources.
-- 13815 and 13865 both after 13808; 13870 after both (conditions, not a negative ExclusiveGroup - Durotar lesson);
-- RewardNextQuest as TDB 12.1.0 (13808 0, 13815 13870, 13865 13870).
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (13865,13808),(13871,13870) ON DUPLICATE KEY UPDATE `PrevQuestID`=VALUES(`PrevQuestID`);
UPDATE `quest_template_addon` SET `PrevQuestID`=13871 WHERE `ID`=13873;
UPDATE `quest_template_addon` SET `NextQuestID`=0 WHERE `ID`=13808;
UPDATE `quest_template` SET `RewardNextQuest`=0 WHERE `ID`=13808;
UPDATE `quest_template` SET `RewardNextQuest`=13870 WHERE `ID` IN (13815,13865);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry` IN (13870,24463);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,13870,0,0,8,0,13815,0,0,0,0,0,'','As Good as it Gets - needs Making Stumps rewarded'),
(19,0,13870,0,0,8,0,13865,0,0,0,0,0,'','As Good as it Gets - needs Wet Work rewarded'),
(19,0,24463,0,0,47,0,13866,74,0,1,0,0,'','Probing into Ashenvale - not with To The Ramparts! taken or done'),
(19,0,24463,0,0,47,0,13612,74,0,1,0,0,'','Probing into Ashenvale - not with Mor''shan Defense taken or done'),
(19,0,24463,0,0,47,0,28493,74,0,1,0,0,'','Probing into Ashenvale - not with Warchief''s Command: Ashenvale! taken or done');
-- 24463 after 24439 The Conquest of Azshara (wiki previous; comment 2012-03-24 [+23])
UPDATE `quest_template_addon` SET `PrevQuestID`=24439 WHERE `ID`=24463;
-- OPTIONAL (decision): 13875 takeable without 13873 (comments 2010-11-25 [+19], 2010-12-11 [+8], 2011-05-20 [+5])
-- against both TDBs (PrevQuestID 13873):
-- UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID`=13875;

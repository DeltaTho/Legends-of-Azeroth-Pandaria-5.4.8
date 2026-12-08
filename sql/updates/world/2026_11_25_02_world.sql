-- Into Arathi (26139) and Hero's Call: Arathi Highlands! (28573) are breadcrumbs to Northfold Manor (26093).
-- In this core a quest's NextQuestID makes the next quest require it (ObjectMgr DependentPreviousQuests), so a player who
-- reached Refuge Pointe without either breadcrumb was never offered Northfold Manor or Stromgarde Badges; and both
-- breadcrumbs could be taken and done, also after Northfold Manor.
-- Sourced: the breadcrumbs gate nothing (Wowhead comment 2011-04-11 [+2] on 26139); neither can be done once Northfold
-- Manor is done (comment 2011-10-06 [+11]); they are one-of (both TDBs: ExclusiveGroup 26139 on both); 28573 is listed under
-- Arathi Highlands (Wowhead category 45, both TDBs QuestSortID 45; mop had 3358, Arathi Basin).
-- Ours: the mechanism. NextQuestID 0 (both TDBs keep 26093 there, which this core reads as a requirement); a "quest never
-- taken" condition (type 14) on 26093, which also closes the breadcrumbs while Northfold Manor is only in the log. Their
-- RewardNextQuest 26093 stays, so Nials still offers Northfold Manor when a breadcrumb is handed in.
UPDATE `quest_template_addon` SET `NextQuestID` = 0, `ExclusiveGroup` = 26139 WHERE `ID` IN (26139, 28573);
UPDATE `quest_template` SET `QuestSortID` = 45 WHERE `ID` = 28573;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceEntry` IN (26139, 28573) AND `ConditionTypeOrReference` = 14 AND `ConditionValue1` = 26093;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,26139,0,0,14,0,26093,0,0,0,0,0,'','Into Arathi - only while Northfold Manor has never been taken'),
(19,0,28573,0,0,14,0,26093,0,0,0,0,0,'','Hero''s Call: Arathi Highlands! - only while Northfold Manor has never been taken');

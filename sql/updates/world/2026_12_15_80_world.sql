-- Azshara: My Favorite Subject 14442 leads to Nine's Plan 14408 and is not needed for it.
-- Sourced: 14442 is offered after Bad Science! Bad! 14322 (wiki infobox "previous"; Wowhead 2012-02-04). Nine's Plan can
-- be taken from Subject Nine without it: Wowhead 2010-11-30 alone says so; both TDBs and the wiki infobox keep
-- 14408.PrevQuestID 14442. Inferred: the breadcrumb is gone once Nine has been found (the 2011-01-14 reply says "if you
-- have already found Subject Four, this quest is no longer available"; Four read as Nine, whom the quest sends you to).
-- Before: 14442 had no prerequisite and 14408 needed it twice over (PrevQuestID 14442, and 14442.NextQuestID 14408 makes
-- 14408 depend on it too: Player::SatisfyQuestDependentPreviousQuests), so a player who walked to Nine was offered nothing.
-- 14408.NextQuestID 14422 goes as in both TDBs; 14422 keeps its own PrevQuestID 14408.
-- Not BreadcrumbForQuestId: the core offers a breadcrumb only while its target could be taken, and 14408 needs level 12
-- while 14442 is a level 11 quest (Wowhead "Requires level 11"), so a level 11 character would have been offered nothing.
-- The condition hides it once Nine's Plan is in the log or done; what is lost is only that 14408 would wait for 14442
-- to be handed in first (same NPC, no source asks for it).
UPDATE `quest_template_addon` SET `PrevQuestID` = 14322, `NextQuestID` = 0, `BreadcrumbForQuestId` = 0 WHERE `ID` = 14442;
UPDATE `quest_template_addon` SET `PrevQuestID` = 0, `NextQuestID` = 0 WHERE `ID` = 14408;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 14442;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,14442,0,0,47,0,14408,74,0,1,0,0,'','My Favorite Subject - not once Nine''s Plan is taken, complete or rewarded');

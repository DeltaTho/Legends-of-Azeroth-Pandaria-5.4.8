-- Stonetalon Mountains (Horde), 26069 Nura Pathfinder breadcrumb (scope D)
-- Approved by the user 2026-11-22. The 28549 line is outside the zone (Southern Barrens Warchief's Command).
-- Sourced: comments 2011-04-04 [+16]/[+7] (not offered after Clear the High Road 24504, nor while 28549 is in the log) and
-- 2014-09-20 [+13] (hand in 28549 first, take nothing from Nura, then Jin'Zil offers 26069): both are breadcrumbs to 24504.
-- mop/TDB: 28549 NextQuestID 24504 makes 24504 REQUIRE 28549 rewarded (ObjectMgr DependentPreviousQuests), so a player sent
-- by 26069 finds Nura with nothing to give.
DELETE FROM `quest_template_addon` WHERE `ID` = 26069;
INSERT INTO `quest_template_addon` (`ID`, `BreadcrumbForQuestId`) VALUES (26069, 24504);
UPDATE `quest_template_addon` SET `NextQuestID` = 0, `BreadcrumbForQuestId` = 24504 WHERE `ID` = 28549;

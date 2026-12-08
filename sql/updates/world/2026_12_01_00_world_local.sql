-- Stonetalon Mountains (Horde), scope A: quest chain rows of the Silverwind arrival
-- 28532 Warchief's Command: Stonetalon Mountains! is a breadcrumb for 25945 (Wowhead comments 2011-02-18, 2012-02-23 [+36]:
-- 25945 is taken at Aldo Rockrain without it; 2012-09-04: the Warchief's Command quests close once the zone's chain starts).
-- Both TDBs give 25945 PrevQuestID 28532 (and mop adds NextQuestID 25945 on 28532), which makes the board quest compulsory.
UPDATE `quest_template_addon` SET `NextQuestID`=0, `BreadcrumbForQuestId`=25945 WHERE `ID`=28532;
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID`=25945;
-- 26004 Krom'gar Fortress is started by Saurboz only (both TDBs, Wowhead); Krom'gar offering it at the fortress lets a player skip the delivery walk
DELETE FROM `creature_queststarter` WHERE `id`=41023 AND `quest`=26004;
-- 25999 Barrier to Entry: Saurboz's progress text (Wowhead MoP page; TDB 4.4.2 row with EmoteOnIncomplete 6 talk)
DELETE FROM `quest_request_items` WHERE `ID`=25999;
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`CompletionText`,`VerifiedBuild`) VALUES
(25999,0,6,'What do you have to report, grunt?',15595);

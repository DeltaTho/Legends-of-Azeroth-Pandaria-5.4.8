-- Azshara, Valormok offensive: map areas under the wrong objective, and three missing progress texts.
-- Section C3, dossier C7-valormok-offensive (24430 "Map areas", 24433 "Map areas" and claim 5, 24434 claim 4).
--
-- 1. quest_poi, matched point by point against TDB 12.1.0 (research tdb-diff, section 6):
--    24430 Blacken the Skies: Idx1 1 (seven points, 2671..2917 / -4092..-3906, the glaive throwers) was filed under
--          'Command Center Bombed' and Idx1 3 (the single point 2694,-3882 at the command center, Flags 7) under the
--          Glaive Throwers: swapped.
--    24433 Let Them Feast on Fear: Idx1 2 and 3 are Sentinel areas in the TDB and were filed under the Defenders, so they
--          cleared with the wrong count.
UPDATE `quest_poi` SET `ObjectiveIndex` = 0, `QuestObjectiveId` = 267563 WHERE `QuestID` = 24430 AND `Idx1` = 1;
UPDATE `quest_poi` SET `ObjectiveIndex` = 1, `QuestObjectiveId` = 267564 WHERE `QuestID` = 24430 AND `Idx1` = 3;
UPDATE `quest_poi` SET `ObjectiveIndex` = 1, `QuestObjectiveId` = 267265 WHERE `QuestID` = 24433 AND `Idx1` IN (2, 3);

-- 2. Progress texts (what the ender says while the quest is unfinished). 24433: TDB 12.1.0 quest_request_items;
--    24430 and 24434: the "Progress" sections of the wiki pages. mop had none of the three.
DELETE FROM `quest_request_items` WHERE `ID` IN (24430, 24433, 24434);
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`CompletionText`,`VerifiedBuild`) VALUES
(24430,0,0,'More bombs. More bombs!',0),
(24433,0,0,'I trust you''ve left our foes in complete disarray?',0),
(24434,0,0,'If Andorel''s instructions are to be believed, it should be easy to refocus the stone''s energies.',0);

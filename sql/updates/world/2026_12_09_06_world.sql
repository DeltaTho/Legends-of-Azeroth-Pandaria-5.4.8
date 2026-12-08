-- Camp Narache quest map areas that clear on the wrong objective or never.
--
-- (a) Feed of Evil 14461: each trough's area carried another trough's objective (the area at the First Trough named the Second
-- Trough's objective 251692, and so on round), so burning a trough cleared another trough's area. Sourced: TDB 4.4.2 and TDB
-- 12.1.0 quest_poi (area at (-3358,-232) = First Trough, (-3391,-211) = Second, (-3406,-265) = Third); mop's own points
-- (quest_poi_points Idx1 1-3) and trough spawns 260130 (-3358,-232) 260131 (-3391,-211) 260129 (-3406,-265), objectives
-- 251691-251693 (index 0-2).
-- (b) Practice quests 27020 27021 27023 27027 27066 27067: the training-dummy area (Idx1 1) is in the Cataclysm format
-- (QuestObjectiveId 0), which the 5.4.8 client never clears. Ours, as Durotar's 2026_11_27_02: the "Practice" objective's id
-- and its quest_objective.index 0 (27023 had ObjectiveIndex 1).
UPDATE `quest_poi` SET `ObjectiveIndex` = 0, `QuestObjectiveId` = 251691 WHERE `QuestID` = 14461 AND `Idx1` = 1;
UPDATE `quest_poi` SET `ObjectiveIndex` = 1, `QuestObjectiveId` = 251692 WHERE `QuestID` = 14461 AND `Idx1` = 2;
UPDATE `quest_poi` SET `ObjectiveIndex` = 2, `QuestObjectiveId` = 251693 WHERE `QuestID` = 14461 AND `Idx1` = 3;
UPDATE `quest_poi` SET `ObjectiveIndex` = 0, `QuestObjectiveId` = 266148 WHERE `QuestID` = 27020 AND `Idx1` = 1;
UPDATE `quest_poi` SET `ObjectiveIndex` = 0, `QuestObjectiveId` = 265802 WHERE `QuestID` = 27021 AND `Idx1` = 1;
UPDATE `quest_poi` SET `ObjectiveIndex` = 0, `QuestObjectiveId` = 267104 WHERE `QuestID` = 27023 AND `Idx1` = 1;
UPDATE `quest_poi` SET `ObjectiveIndex` = 0, `QuestObjectiveId` = 255940 WHERE `QuestID` = 27027 AND `Idx1` = 1;
UPDATE `quest_poi` SET `ObjectiveIndex` = 0, `QuestObjectiveId` = 266664 WHERE `QuestID` = 27066 AND `Idx1` = 1;
UPDATE `quest_poi` SET `ObjectiveIndex` = 0, `QuestObjectiveId` = 266654 WHERE `QuestID` = 27067 AND `Idx1` = 1;

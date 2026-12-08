-- Sunken Treasure (26051) and Drowned Sorrows (26055): quest map areas on the objectives retail ties them to (TDB 12.1.0 quest_poi, areas
-- matched by position). Sourced; nothing here is ours.
-- 26051 area 1 (the eastern gem field) was in the old format (objective index 5, no objective id), so it never cleared after the 10th gem:
-- now on objective 0, the Elven Gems (257317), like area 2.
-- 26055 area 2 (-2308, -1705) is drawn over three of the Daggerspine Sorceress spawns (-2348 -1745, -2291 -1653, -2285 -1719) but was tied to
-- the raiders (256096): now on objective 1, the sorceresses (256097), so it clears with them.
UPDATE `quest_poi` SET `ObjectiveIndex` = 0, `QuestObjectiveId` = 257317 WHERE `QuestID` = 26051 AND `Idx1` = 1;
UPDATE `quest_poi` SET `ObjectiveIndex` = 1, `QuestObjectiveId` = 256097 WHERE `QuestID` = 26055 AND `Idx1` = 2;

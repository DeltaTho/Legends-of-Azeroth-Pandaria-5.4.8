-- Stonetalon Mountains (Horde), S4: map areas of 26082 To Battlescar! and 26099 Is This Justice? (dossier E hand-off H-6).
-- Zone: stonetalon-mountains
-- Sourced: TDB 12.1.0 quest_poi / quest_poi_points, areas matched by their points (identical to mop's).
-- 26082: the western Battlescar area (1140-1425, 1538-1831; retail blob Idx1 3) belongs to the 20 Alliance soldiers
-- (index 1, 267019), not to the Glaive Throwers: their map marking pointed the player at the wrong half of the valley.
UPDATE `quest_poi` SET `ObjectiveIndex` = 1, `QuestObjectiveId` = 267019 WHERE `QuestID` = 26082 AND `Idx1` = 2;
-- 26099: the area round Cliffwalker is the "Defend yourself." objective (index 0, 334767, shipped by 2026_12_01_44); mop
-- had the old index 16 with no objective. The turn-in point (Idx1 1, index -1, at Masha) stays.
UPDATE `quest_poi` SET `ObjectiveIndex` = 0, `QuestObjectiveId` = 334767 WHERE `QuestID` = 26099 AND `Idx1` = 0;

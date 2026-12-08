-- Lost Isles: The Hammer's map area belongs to the kill objective (dossier L3 F07, 24817 A Goblin in Shark's Clothing).
--
-- quest_poi 24817 Idx1 4 (the strait, 803,2473) was tied to objective index 0 (Use the Mechashark X-Steam Controller); TDB 12.1.0
-- ties it to index 1 = quest_objective 265687 (kill The Hammer 36682), as mop's quest_objective rows also number it.
UPDATE `quest_poi` SET `ObjectiveIndex` = 1, `QuestObjectiveId` = 265687 WHERE `QuestID` = 24817 AND `Idx1` = 4;

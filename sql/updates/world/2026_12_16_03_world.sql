-- Azshara, Azsharite Experiment Number One (14385): the quest map marks Bingham's tower for the laxative.
-- quest_objective: 263384 (index 0) = credit 36420 "Try to Feed Gormungan", 263385 (index 1) = item 49230 Giant-Sized
-- Laxative. quest_poi Idx1 0 is the point at 2264,-5573, the Giant-Sized Laxative crate 196462 in the tower, but carried
-- objective 0 / 263384 like Idx1 2 (Gormungan, 2604,-6006): the map showed no area for the laxative and two for the
-- feeding. Sourced: both TDBs (4.4.2 and 12.1.0) put the tower point on objective 1 / 263385.
UPDATE `quest_poi` SET `ObjectiveIndex` = 1, `QuestObjectiveId` = 263385 WHERE `QuestID` = 14385 AND `Idx1` = 0;

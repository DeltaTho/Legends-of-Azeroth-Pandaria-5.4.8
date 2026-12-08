-- Azshara, quests 14323 Absorbent and 14324 Full of Hot Water: the objective map areas never cleared.
-- Sourced: TDB 1210 quest_poi (ObjectiveIndex 0, QuestObjectiveId 266081 / 254767 at the same places). mop kept the
-- Cataclysm item format (ObjectiveIndex 5, id 0), which the 5.4.8 client never clears. The geometry is unchanged.
UPDATE `quest_poi` SET `ObjectiveIndex`=0, `QuestObjectiveId`=266081 WHERE `QuestID`=14323 AND `Idx1`=1
  AND EXISTS (SELECT 1 FROM `quest_objective` WHERE `questId`=14323 AND `id`=266081 AND `objectId`=49172);
UPDATE `quest_poi` SET `ObjectiveIndex`=0, `QuestObjectiveId`=254767 WHERE `QuestID`=14324 AND `Idx1`=1
  AND EXISTS (SELECT 1 FROM `quest_objective` WHERE `questId`=14324 AND `id`=254767 AND `objectId`=49174);

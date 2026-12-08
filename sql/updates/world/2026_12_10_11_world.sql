-- Mulgore C-F5: 744 Preparation for Ceremony map areas
-- Sourced = both retail TDBs (1210 and 442) / Wowhead / wiki as cited per line; ours = anything marked 'ours'. Idempotent.
-- C-F5 (744 Preparation for Ceremony): map areas on the objective TDB 1210 gives each spot (mop had them swapped).
UPDATE `quest_poi` SET `ObjectiveIndex` = 0, `QuestObjectiveId` = 254296 WHERE `QuestID` = 744 AND `Idx1` = 1;
UPDATE `quest_poi` SET `ObjectiveIndex` = 1, `QuestObjectiveId` = 254297 WHERE `QuestID` = 744 AND `Idx1` IN (4, 5, 6, 7);

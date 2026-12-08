-- Mulgore A-05: quest_poi objective links of 20440 and 24441
-- Sourced = both retail TDBs (1210 and 442) / Wowhead / wiki as cited per line; ours = anything marked 'ours'. Idempotent.
-- A-05 Map areas on the right objectives (both TDBs: paws area at -2281,-456, talons at -2103,-454;
--      stalker claws at -1487,200, cougar claws at -1743,-422)
UPDATE `quest_poi` SET `ObjectiveIndex`=0, `QuestObjectiveId`=255646 WHERE `QuestID`=20440 AND `Idx1`=1;
UPDATE `quest_poi` SET `ObjectiveIndex`=1, `QuestObjectiveId`=255647 WHERE `QuestID`=20440 AND `Idx1`=2;
UPDATE `quest_poi` SET `ObjectiveIndex`=0, `QuestObjectiveId`=255536 WHERE `QuestID`=24441 AND `Idx1`=1;
UPDATE `quest_poi` SET `ObjectiveIndex`=1, `QuestObjectiveId`=255537 WHERE `QuestID`=24441 AND `Idx1`=3;

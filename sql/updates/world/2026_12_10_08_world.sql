-- Mulgore C-F1: 773 Rite of Wisdom follows Rite of Vision
-- Sourced = both retail TDBs (1210 and 442) / Wowhead / wiki as cited per line; ours = anything marked 'ours'. Idempotent.
-- C-F1 (773 Rite of Wisdom): the Cataclysm link (both TDBs: PrevQuestID 20441, NextQuestID 0; 772 NextQuestID 0).
-- mop kept the vanilla chain 772 -> 773 -> 775; 772 has no starter, so 773 was never offered.
UPDATE `quest_template_addon` SET `PrevQuestID` = 20441, `NextQuestID` = 0 WHERE `ID` = 773;
UPDATE `quest_template_addon` SET `NextQuestID` = 0 WHERE `ID` = 772;

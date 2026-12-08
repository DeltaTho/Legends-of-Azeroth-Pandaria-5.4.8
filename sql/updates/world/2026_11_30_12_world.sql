-- Ashenvale, 13806 Demon Duty: Locke Okarr (11820) offers it only after Never Again! 26449 (which itself needs 26447
-- Diabolical Plans). Sourced: Wowhead comment 2010-11-25 [+10]; wiki Notes and "previous". 13806 had no addon row.
INSERT IGNORE INTO `quest_template_addon` (`ID`) VALUES (13806);
UPDATE `quest_template_addon` SET `PrevQuestID`=26449 WHERE `ID`=13806;

-- Azshara: A Hello to Arms (24458) and Fade to Black (24467) are offered only after their chains.
--
-- 24458 <- 14388 Azsharite Experiment Number Two (ender Assistant Greely): wiki A_Hello_to_Arms "previous"; Wowhead 24458
--          2011-03-07 [+5] ("available right after you return Azsharite Experiment Number Two to Greely"). Until now
--          Hobart offered it at level 13 to anyone.
-- 24467 <- 14391 Turning the Tables: wiki Fade_to_Black "previous"; Wowhead 24467 2010-11-24 [+59] (numbered chain,
--          23 -> 24). Until now Kalec offered the finale at level 15 before the Azuregos chain.
-- Neither TDB (4.4.2, 12.1.0) carries a prerequisite for either quest (their addon rows are missing throughout the
-- zone), so both gates rest on the wiki and the comments.
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (24458,14388)
  ON DUPLICATE KEY UPDATE `PrevQuestID` = 14388;
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (24467,14391)
  ON DUPLICATE KEY UPDATE `PrevQuestID` = 14391;

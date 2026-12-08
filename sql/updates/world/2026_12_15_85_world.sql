-- Azshara: Pro-liberation 14297 is offered only after Turning the Tables 14391 is handed in.
-- Sourced: Wowhead 2011-05-21 "This quest and quest 14261 become available after turning in quest 14391". Both TDBs
-- leave it ungated, so the era comment decides. Same field as Ice Cold 14261 (section A2); the condition on
-- Farewell, Minnow 14392 (section B3: 14297 and 14261 rewarded) relies on this value.
-- 14297 had no quest_template_addon row; 14391 starts at 36436 and ends at 35867.
INSERT IGNORE INTO `quest_template_addon` (`ID`) VALUES (14297);
UPDATE `quest_template_addon` SET `PrevQuestID` = 14391 WHERE `ID` = 14297;

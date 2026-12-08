-- The Stone Shards, Alliance (26341, Skuerto) and Horde (26909, Zaruk), are breadcrumbs to The Princess Trapped (26039, from the Shards of
-- Myzrael). Both had NextQuestID 26039, which this core reads as "The Princess Trapped requires one of them" (ObjectMgr
-- DependentPreviousQuests): a player who reached the Shards without the breadcrumb was offered nothing there.
-- Sourced: they are breadcrumbs that gate nothing and close once The Princess Trapped is started (Wowhead 26909: 2011-07-24 [+4] "A
-- breadcrumb quest", 2013-05-27 [+8] "If you start The Princess Trapped before you start this quest, it will become unavailable";
-- 2020-02-20 on 26341/26909 "It's just a breadcrumb to lead you to the big crystal").
-- Ours: the mechanism, as for Arathi's Northfold Manor breadcrumbs (2026_11_25_02). NextQuestID 0 (both TDBs keep 26039 there, a requirement
-- here) and a "The Princess Trapped never taken" condition (type 14) on each, which also closes the breadcrumb while 26039 is in the log.
-- RewardNextQuest 26039 stays, so the Shards still offer The Princess Trapped when the breadcrumb is handed in there; a breadcrumb already in
-- the log can still be handed in. 26039 has AllowableRaces 0, so the condition holds for both factions. No ExclusiveGroup: one quest per faction.
UPDATE `quest_template_addon` SET `NextQuestID` = 0 WHERE `ID` IN (26341, 26909);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceEntry` IN (26341, 26909) AND `ConditionTypeOrReference` = 14 AND `ConditionValue1` = 26039;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,26341,0,0,14,0,26039,0,0,0,0,0,'','The Stone Shards (Alliance) - only while The Princess Trapped has never been taken'),
(19,0,26909,0,0,14,0,26039,0,0,0,0,0,'','The Stone Shards (Horde) - only while The Princess Trapped has never been taken');

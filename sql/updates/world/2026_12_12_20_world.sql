-- Lost Isles: Help Wanted and The Enemy of My Enemy wait for the quests the sources put before them (dossier L1 F1, F2).
--
-- 14248 Help Wanted needs 14014 Get Our Stuff Back!, 14019 Monkey Business and 14473 It's Our Problem Now, all three rewarded
-- (wiki Help Wanted "previous"; both TDBs: 14019/14473 NextQuestID 14248, ExclusiveGroup -14014). Today it comes after 14014 alone.
-- 14234 The Enemy of My Enemy: SUPERSEDED by 2026_12_12_44 (review round 1): any one of 14021 / 14031 / 14233, as both TDBs.
-- The all-three gate below was the wiki's alone (comment 2010-12-10 covers 14233 only; the TDBs put 14021 in a group of its
-- own and 14031 / 14233 in the positive group 14031).
-- Core: Player::SatisfyQuestDependentPreviousQuests - the first rewarded dependent quest whose ExclusiveGroup is < 0 demands
-- every quest of that group; SatisfyQuestExclusiveGroup ignores groups <= 0, so each trio stays available side by side.
-- 14019 / 14473 keep PrevQuestID 0 and their gender-OR conditions (a PrevQuestID 14001 as in the TDBs would lock out 14474).
-- 14014 joins group -14014: needed in this core, since its positive PrevQuestID also lands in 14248's dependent list.
UPDATE `quest_template_addon` SET `NextQuestID` = 14248, `ExclusiveGroup` = -14014 WHERE `ID` IN (14014, 14019);
DELETE FROM `quest_template_addon` WHERE `ID` = 14473;
INSERT INTO `quest_template_addon` (`ID`, `MaxLevel`, `AllowableClasses`, `SourceSpellID`, `PrevQuestID`, `NextQuestID`, `ExclusiveGroup`,
  `BreadcrumbForQuestId`, `RewardMailTemplateID`, `RewardMailDelay`, `RequiredSkillID`, `RequiredSkillPoints`, `RequiredMinRepFaction`,
  `RequiredMaxRepFaction`, `RequiredMinRepValue`, `RequiredMaxRepValue`, `ProvidedItemCount`, `SpecialFlags`, `ScriptName`) VALUES
(14473, 0, 0, 0, 0, 14248, -14014, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '');
UPDATE `quest_template_addon` SET `NextQuestID` = 14234, `ExclusiveGroup` = -14021 WHERE `ID` IN (14021, 14031, 14233);

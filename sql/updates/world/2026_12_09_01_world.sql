-- Camp Narache: Adana Thunderhorn's quests in their order, and the next quest window on each turn-in.
--
-- Mop: 14455 Stop the Thorncallers and 14456 Rite of Courage have no quest_template_addon row, 14459 The Battleboars and
-- 14461 Feed of Evil no ExclusiveGroup, so Adana offers all four to a level-1 tauren who walks past her before Grull's
-- quests, and 14460 Rite of Honor needs only 14461.
-- Sourced: TDB 4.4.2 and TDB 12.1.0 quest_template_addon (identical): 14455/14456 PrevQuestID 14458, NextQuestID 14459,
-- ExclusiveGroup -14455; 14459/14461 NextQuestID 14460, ExclusiveGroup -14459. warcraft.wiki.gg: Stop the Thorncallers and
-- Rite of Courage follow Go to Adana; The Battleboars and Feed of Evil follow both; Rite of Honor follows both of those.
-- In this core (Player::SatisfyQuestDependentPreviousQuests) a rewarded dependent quest of a negative ExclusiveGroup demands
-- the whole group rewarded: 14459 then needs 14455 AND 14456; 14460 needs 14459 AND 14461 (mop's own PrevQuestID 14461 on
-- 14460 is kept: it asks for nothing the group does not).
-- Ours (from the wiki, not the TDBs): 14461 PrevQuestID 14455. TDB 14461 has no gate of its own, so with only the TDB rows
-- Feed of Evil would be offered as soon as Adana is reached; through the group -14455 it now waits for both rites, as the
-- wiki says.
-- Sourced: both TDBs RewardNextQuest 14449>14452>24852>14458 and 14459/14461>14460>24861>23733>24215 (mop 0 on all): the
-- next quest window opens at turn-in. Player::RewardQuest offers it only when the ender starts it and CanTakeQuest passes, so
-- 14460's window opens on the second of 14459/14461.
DELETE FROM `quest_template_addon` WHERE `ID` IN (14455, 14456);
INSERT INTO `quest_template_addon` (`ID`, `MaxLevel`, `AllowableClasses`, `SourceSpellID`, `PrevQuestID`, `NextQuestID`, `ExclusiveGroup`,
 `BreadcrumbForQuestId`, `RewardMailTemplateID`, `RewardMailDelay`, `RequiredSkillID`, `RequiredSkillPoints`, `RequiredMinRepFaction`,
 `RequiredMaxRepFaction`, `RequiredMinRepValue`, `RequiredMaxRepValue`, `ProvidedItemCount`, `SpecialFlags`, `ScriptName`) VALUES
(14455, 0, 0, 0, 14458, 14459, -14455, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, ''),
(14456, 0, 0, 0, 14458, 14459, -14455, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '');
UPDATE `quest_template_addon` SET `ExclusiveGroup` = -14459 WHERE `ID` IN (14459, 14461);
UPDATE `quest_template_addon` SET `PrevQuestID` = 14455 WHERE `ID` = 14461;
UPDATE `quest_template` SET `RewardNextQuest` = 14452 WHERE `ID` = 14449;
UPDATE `quest_template` SET `RewardNextQuest` = 24852 WHERE `ID` = 14452;
UPDATE `quest_template` SET `RewardNextQuest` = 14458 WHERE `ID` = 24852;
UPDATE `quest_template` SET `RewardNextQuest` = 14460 WHERE `ID` IN (14459, 14461);
UPDATE `quest_template` SET `RewardNextQuest` = 24861 WHERE `ID` = 14460;
UPDATE `quest_template` SET `RewardNextQuest` = 23733 WHERE `ID` = 24861;
UPDATE `quest_template` SET `RewardNextQuest` = 24215 WHERE `ID` = 23733;

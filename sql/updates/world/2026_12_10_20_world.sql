-- Mulgore B: the Bloodhoof quest line 14438 / 24459 / 749 / 751 / 26179 / 26180 (dossier B findings F1, F2, F3).
-- Sourced (both TDBs, 12.1.0 and 4.4.2; warcraft.wiki.gg "previous"; Wowhead 2010-11-25 [+24] Solarax):
--   24459 BreadcrumbForQuestId 749 with no NextQuestID, 749 without a prerequisite, 26179 / 26180 PrevQuestID 751,
--   RewardNextQuest 24459 -> 749, 749 -> 751, 14438 -> 14491.
-- Ours: nothing.
-- Why: mop made 24459 mandatory for 749 (749 Prev 24459 + 24459 Next 749), so a player who skipped or abandoned Morin's
-- breadcrumb never got 749 / 751 / 26179 / 26180; the two Venture Co. quests were offered before the caravan.
UPDATE `quest_template_addon` SET `NextQuestID`=0, `BreadcrumbForQuestId`=749 WHERE `ID`=24459;
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID`=749;
DELETE FROM `quest_template_addon` WHERE `ID` IN (26179,26180);
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (26179,751),(26180,751);
UPDATE `quest_template` SET `RewardNextQuest`=749 WHERE `ID`=24459;
UPDATE `quest_template` SET `RewardNextQuest`=751 WHERE `ID`=749;
UPDATE `quest_template` SET `RewardNextQuest`=14491 WHERE `ID`=14438;

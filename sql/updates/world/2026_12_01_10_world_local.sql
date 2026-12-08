-- Stonetalon Mountains (Horde), scope B: Krom'gar Fortress quest gating.
-- 26009 Seek and Destroy, 26011 Enemy of the Horde: Marshal Paltrow, 26026 Dream of a Better Tomorrow, 26043 BEWARE OF CRAGJAW!
-- follow 26004 Krom'gar Fortress (warcraft.wiki.gg "previous" on all four: 26011/26026/26043 in R\wiki, 26009 in R\tmp\B\Seek_and_Destroy_(Stonetalon).txt; Wowhead comment 2011-01-31 [+24] on 26043:
-- "cannot be started until you complete 26004"). Neither TDB has these rows (TDB carries few Cata prerequisites).
-- 26009 is unavailable at Revered with Orgrimmar (Wowhead comments 2010-12 .. 2026, a GM answer quoted; wiki: patch 9.0.1
-- "now available even if Exalted"), so RequiredMaxRepFaction 76 / RequiredMaxRepValue 21000 (Revered).
INSERT IGNORE INTO `quest_template_addon` (`ID`) VALUES (26011),(26043);
UPDATE `quest_template_addon` SET `PrevQuestID`=26004 WHERE `ID` IN (26009,26011,26026,26043);
UPDATE `quest_template_addon` SET `RequiredMaxRepFaction`=76, `RequiredMaxRepValue`=21000 WHERE `ID`=26009;

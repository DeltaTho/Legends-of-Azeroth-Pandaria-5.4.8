-- Ashenvale (Horde), S6: Splintertree townsfolk quests (dossier G Part 1, draft G_01).
-- Sourced: 28493 breadcrumb (wiki, comment 2012-09-04 [+6]); 6441 after 26449 (wiki, comments 2013-02-04 [+17], 2011-03-06 [+8]);
--   1918 globe Horde-only (both TDBs condition 6/67) and only with 25 in the log (wiki, comments 2011-01-26 [+6], 2013-03-28 [+8]);
--   26447 starter 20 % (both TDBs).
-- Ours: Satyr Horn 5481 at 100 % (rate unknown: house rule, the less grindy value); 1918 mask 10 (complete|incomplete) because
--   Tideress is an objective of 25 and her kill may complete 25 before the loot is rolled.

-- 28493 Warchief's Command: Ashenvale! is a breadcrumb to 13612 Mor'shan Defense (RewardNextQuest 13612; wiki "next";
-- comment on 13866 2011-09-18 [+8]; "unavailable as soon as you start any chain in the zone", 2012-09-04 [+6]).
-- Both TDBs: NextQuestID 13612 + ExclusiveGroup 28493 - in this core a NextQuestID makes 13612 REQUIRE 28493 (C79), and
-- a breadcrumb in an exclusive group is logged as an error: neither is taken. Same shape as 13866 (live) and NB's 28877/29094.
DELETE FROM `quest_template_addon` WHERE `ID`=28493;
INSERT INTO `quest_template_addon` (`ID`,`MaxLevel`,`AllowableClasses`,`SourceSpellID`,`PrevQuestID`,`NextQuestID`,`ExclusiveGroup`,`BreadcrumbForQuestId`,`RewardMailTemplateID`,`RewardMailDelay`,`RequiredSkillID`,`RequiredSkillPoints`,`RequiredMinRepFaction`,`RequiredMaxRepFaction`,`RequiredMinRepValue`,`RequiredMaxRepValue`,`ProvidedItemCount`,`SpecialFlags`,`ScriptName`) VALUES
(28493,0,0,0,0,0,0,13612,0,0,0,0,0,0,0,0,0,0,'');

-- 6441 Satyr Horns: Pixel offers it only after Never Again! 26449 (wiki "previous = Never Again! (Horde)"; comments
-- 2013-02-04 [+17] "Valusha's quests must be completed first", 2011-03-06 [+8], 2012-10-03 reply). Neither TDB has the link.
DELETE FROM `quest_template_addon` WHERE `ID`=6441;
INSERT INTO `quest_template_addon` (`ID`,`MaxLevel`,`AllowableClasses`,`SourceSpellID`,`PrevQuestID`,`NextQuestID`,`ExclusiveGroup`,`BreadcrumbForQuestId`,`RewardMailTemplateID`,`RewardMailDelay`,`RequiredSkillID`,`RequiredSkillPoints`,`RequiredMinRepFaction`,`RequiredMaxRepFaction`,`RequiredMinRepValue`,`RequiredMaxRepValue`,`ProvidedItemCount`,`SpecialFlags`,`ScriptName`) VALUES
(6441,0,0,0,26449,0,0,0,0,0,0,0,0,0,0,0,0,0,'');

-- 1918 The Befouled Element: Tideress drops the globe only for the Horde (both TDBs: condition 6 / 67) and only while
-- Simmer Down Now 25 is in the log (wiki "previous = Simmer Down Now (in-progress)"; comments 2011-01-26 [+6],
-- 2011-03-08 [+5], 2013-03-28 [+8] and replies). Tideress is an objective of 25, so the kill may complete 25 before the
-- loot is checked: mask 10 = complete | incomplete.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=1 AND `SourceGroup`=12759 AND `SourceEntry`=16408;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(1,12759,16408,0,0,6,0,67,0,0,0,0,0,'','Tideress - Befouled Water Globe drops for the Horde only'),
(1,12759,16408,0,0,47,0,25,10,0,0,0,0,'','Tideress - Befouled Water Globe drops while Simmer Down Now is in the log');

-- 26447 Diabolical Plans: the starter drops at 20 % in both TDBs (mop 5 %); Wowhead MoP Classic 4.5 % counts every kill
-- of every faction and of players who already did it. The house rule (less grindy when not certain): 20 %.
UPDATE `creature_loot_template` SET `ChanceOrQuestChance`=20 WHERE `item`=23797 AND `entry` IN (6073,6115,11697);

-- 6441 Satyr Horns: rate unknown (Wowhead 34 % over all kills, one 2011-12-19 [+3] "drop rate now is 100%", Classic
-- complaints of ~10 %); house rule: the less grindy value. Ours.
UPDATE `creature_loot_template` SET `ChanceOrQuestChance`=-100 WHERE `item`=5481 AND `ChanceOrQuestChance`=-50;

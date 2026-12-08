-- Northern Stranglethorn (Alliance): Rebel Camp order, breadcrumbs, Krazek and the chiefs' stone.
--
-- C-B Spared from Madness 26736: the rescued three (43884 Osborn, 43885 Emerine, 43886 Berrin) are quest-invisible at the Rebel
--   Camp and seen through 49416 from spell_area area 99; status 74 (incomplete|complete|rewarded) showed them at the camp, giving
--   quests, from the moment the rescue was accepted while they were still in the cage. Sourced: they appear after the rescue
--   ("We'll thank you in person later"; 26732 2011-05-03 [+36] "after Spared from Madness ... an npc required in the next step").
--   66 = complete|rewarded.
-- C-C 26736 map area 1 (Rescue Emerine Junis) had QuestObjectiveId 0 and never cleared: objective 266965.
-- C-D Hero's Call: Northern Stranglethorn Vale! 28699 and Rebels Without a Clue 26838 are alternative breadcrumbs (both TDBs
--   ExclusiveGroup 26838; 26838 2010-12-31 [+13] "accepting 28699 makes this unavailable", 2011-11-11 [+22]). The Fate of Kurzen
--   still needs one of them rewarded (NextQuestID on both).
-- C-E Krazek's Cookery 26740 is carried from Corporal Kaleb to Krazek; both TDBs: Kaleb 770 only. Krazek 773 offered it too and
--   it was done on the spot.
-- C-F The Source of the Madness 26734: Whispering Blue Stone 60263 from the four chiefs at 10-37 % in mop, 75 % in both TDBs
--   ("check the high-ranking Kurzen troops in the back of their cave"). The trash keeps its 2-6 %.
UPDATE `spell_area` SET `quest_start_status` = 66
 WHERE `spell` = 49416 AND `area` = 99 AND `quest_start` = 26736 AND `aura_spell` = 0 AND `racemask` = 0 AND `gender` = 2;
UPDATE `quest_poi` SET `QuestObjectiveId` = 266965 WHERE `QuestID` = 26736 AND `Idx1` = 1 AND `ObjectiveIndex` = 1;
INSERT INTO `quest_template_addon` (`ID`,`ExclusiveGroup`) VALUES (28699,26838),(26838,26838)
  ON DUPLICATE KEY UPDATE `ExclusiveGroup`=26838;
DELETE FROM `creature_queststarter` WHERE `id` = 773 AND `quest` = 26740;
UPDATE `creature_loot_template` SET `ChanceOrQuestChance` = -75
 WHERE `item` = 60263 AND `entry` IN (43910, 43911, 43912, 43913);

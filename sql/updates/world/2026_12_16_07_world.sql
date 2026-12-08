-- Azshara, The Blackmaw Doublecross (14435): map areas, the robes' real-time duration, prerequisites.

-- 1. Map areas. quest_objective: index 0 = 259477 credit 36625 "Negotiations Sabotaged", 1 = 259478 Blackmaw Warrior
--    36013, 2 = 259479 Blackmaw Shaman 36012. quest_poi Idx1 0 (area 4391,-5397 .. 3890,-5018) pointed at objective 0 and
--    Idx1 1 (area 4243,-5464 .. 4104,-5435) at objective 1; Idx1 3 (the point 4293,-5086 at Ungarl) is objective 0 and
--    right. Sourced: both TDBs give the first area to the warriors (36013), the second to the shaman (36012) and the
--    point to the credit (36625). Before, the map shaded the warrior ground for the talks, the shaman ground for the
--    warriors and nothing for the shaman.
UPDATE `quest_poi` SET `ObjectiveIndex` = 1, `QuestObjectiveId` = 259478 WHERE `QuestID` = 14435 AND `Idx1` = 0;
UPDATE `quest_poi` SET `ObjectiveIndex` = 2, `QuestObjectiveId` = 259479 WHERE `QuestID` = 14435 AND `Idx1` = 1;

-- 2. Ambassador Disguise 49368 (duration 6000 s) runs in real time: the robes are gone after a night logged off and the
--    quest must be abandoned and retaken (Wowhead quest 14435 2010-11-27 [+13], 2011-12-13 and reply, 2013-08-13 [+4];
--    MoP Classic tooltip "Duration: 1 hour (real time)"; item Flags 0x10000). This core does not read that item flag: an
--    item ages offline only with item_template_addon.FlagsCu & 1 (Player::UpdateItemDuration).
INSERT INTO `item_template_addon` (`Id`,`FlagsCu`,`FoodType`,`MinMoneyLoot`,`MaxMoneyLoot`,`SpellPPMChance`)
VALUES (49368, 1, 0, 0, 0, 0)
ON DUPLICATE KEY UPDATE `FlagsCu` = `FlagsCu` | 1;

-- 3. Offered after The Blackmaw Scar (14431), A Pale Brew (14432) and Diplomacy by Another Means (14433): the wiki's
--    quest box lists all three as "previous" and each of them names the Doublecross as "next"; Haggrum's text uses the
--    brew's fumes and the ambassador's robes. Neither TDB has a prerequisite (hand-written data). PrevQuestID carries one
--    quest, quest-accept conditions the other two. All four are Horde quests of Haggrum Bloodfist 8586.
UPDATE `quest_template_addon` SET `PrevQuestID` = 14433 WHERE `ID` = 14435;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 14435;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,14435,0,0,8,0,14431,0,0,0,0,0,'','The Blackmaw Doublecross - after The Blackmaw Scar'),
(19,0,14435,0,0,8,0,14432,0,0,0,0,0,'','The Blackmaw Doublecross - after A Pale Brew');

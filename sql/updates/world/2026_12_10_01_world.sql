-- Mulgore A-01..A-04: Earthmother chain order (Winterhoof after Poison Water, auto-offers, Wildmane needs Thunderhorn Cleansing, Una only for 24550)
-- Sourced = both retail TDBs (1210 and 442) / Wowhead / wiki as cited per line; ours = anything marked 'ours'. Idempotent.
-- A-01 Winterhoof Cleansing only after Poison Water (both TDBs PrevQuestID 20440; wiki "previous = Poison Water";
--      20440's text: "First we will create a cleansing totem ... Return to me with the paws and talons")
UPDATE `quest_template_addon` SET `PrevQuestID`=20440 WHERE `ID`=24440;

-- A-02 RewardNextQuest as both TDBs (the ender also starts the next quest in every case)
UPDATE `quest_template` SET `RewardNextQuest`=24441 WHERE `ID`=24440;
UPDATE `quest_template` SET `RewardNextQuest`=24456 WHERE `ID`=24441;
UPDATE `quest_template` SET `RewardNextQuest`=24457 WHERE `ID`=24456;
UPDATE `quest_template` SET `RewardNextQuest`=20441 WHERE `ID`=24457;
UPDATE `quest_template` SET `RewardNextQuest`=24523 WHERE `ID`=20441;
UPDATE `quest_template` SET `RewardNextQuest`=24524 WHERE `ID`=24523;
UPDATE `quest_template` SET `RewardNextQuest`=24550 WHERE `ID`=24524;
UPDATE `quest_template` SET `RewardNextQuest`=24540 WHERE `ID`=24550;

-- A-03 Wildmane Totem needs Thunderhorn Cleansing, not Rite of Vision (both TDBs PrevQuestID 24456; comment 2011-09-11 [+2]:
--      "The follow-up (Wildmane Totem) does NOT require you to finish this"). 20441's NextQuestID would make 20441 a second,
--      OR-ed prerequisite (ObjectMgr NextQuestID -> DependentPreviousQuests); both TDBs have 0.
UPDATE `quest_template_addon` SET `PrevQuestID`=24456 WHERE `ID`=24523;
UPDATE `quest_template_addon` SET `NextQuestID`=0 WHERE `ID`=20441;

-- A-04 Journey into Thunder Bluff is started by Una Wildmane only (both TDBs, Wowhead MoP Classic Quick Facts)
DELETE FROM `creature_queststarter` WHERE `id`=36648 AND `quest`=24550;

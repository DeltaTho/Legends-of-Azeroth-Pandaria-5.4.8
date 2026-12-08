-- Stonetalon Mountains (Horde), scope C: Spare Part drop, object respawn, progress texts.
-- 26045 Spare Part 56575: Wowhead 7977 of 7977 (100%), both TDBs 100 (loot 29681, QuestRequired); mop -70.6279.
UPDATE `gameobject_loot_template` SET `ChanceOrQuestChance`=-100 WHERE `entry`=203443 AND `item`=56575;
-- Spare Part objects 203443: 28 spawns as both TDBs; respawn 300 -> 120 (both TDBs 120; the less grindy value).
UPDATE `gameobject` SET `spawntimesecs`=120 WHERE `id`=203443 AND `spawntimesecs`=300;
-- Progress texts: TDB 4.4.2 for 26045 / 26046 / 26047 / 26048 (with emotes); Wowhead "Progress" for 26058.
DELETE FROM `quest_request_items` WHERE `ID` IN (26045,26046,26047,26048,26058);
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`CompletionText`,`VerifiedBuild`) VALUES
(26045,6,6,'How''s that part hunt going?',15595),
(26046,0,25,'Those elementals aren''t going to kill themselves, buddy.',15595),
(26047,0,6,'Did you find my peons?',15595),
(26048,6,0,'Get my parts?',15595),
(26058,0,0,'Our enemies surround us!',15595);

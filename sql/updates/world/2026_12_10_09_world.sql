-- Mulgore C-F2: A Bundle of Hides run, tauren only, auto-offers, retail enders
-- Sourced = both retail TDBs (1210 and 442) / Wowhead / wiki as cited per line; ours = anything marked 'ours'. Idempotent.
-- C-F2 (6361-6364 A Bundle of Hides run, and 861): starters/enders, race and auto-offer as both TDBs.
UPDATE `quest_template` SET `AllowableRaces` = 32 WHERE `ID` = 6361;
UPDATE `quest_template` SET `RewardNextQuest` = 6362 WHERE `ID` = 6361;
UPDATE `quest_template` SET `RewardNextQuest` = 6363 WHERE `ID` = 6362;
UPDATE `quest_template` SET `RewardNextQuest` = 6364 WHERE `ID` = 6363;
-- vanilla Crossroads leftovers: Devrak 3615 (ends 6361, starts 6362), Jahan Hawkwing 3483 (ends 6364)
DELETE FROM `creature_questender`  WHERE `id` = 3615 AND `quest` = 6361;
DELETE FROM `creature_queststarter` WHERE `id` = 3615 AND `quest` = 6362;
DELETE FROM `creature_questender`  WHERE `id` = 3483 AND `quest` = 6364;
-- 861 The Hunter's Way: vanilla second ender Melor Stonehoof 3441 (Thunder Bluff); both TDBs: Skorn only
DELETE FROM `creature_questender`  WHERE `id` = 3441 AND `quest` = 861;

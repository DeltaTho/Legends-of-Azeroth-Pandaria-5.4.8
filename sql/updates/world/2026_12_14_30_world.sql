-- Azshara: 14190 The Perfect Prism, a rogue can pickpocket the Crystal Pendant. Section A1, dossier A3 (14190 claim 3).
-- Sourced: Wowhead 2011-06-30 [+7] "It can be pickpocketed from one of the saboteurs". Neither TDB has the row
-- (pickpocket loot is not sniffed per quest state).
-- Ours: the chance, the same quest-only chance as the kill drop (creature_loot_template 35312 / 47819: -18.2267).
-- Idempotent: DELETE + INSERT.
DELETE FROM `pickpocketing_loot_template` WHERE `entry` = 35312 AND `item` = 47819;
INSERT INTO `pickpocketing_loot_template` (`entry`,`item`,`ChanceOrQuestChance`,`lootmode`,`groupid`,`mincountOrRef`,`maxcount`) VALUES
(35312, 47819, -18.2267, '', 0, 1, 1);

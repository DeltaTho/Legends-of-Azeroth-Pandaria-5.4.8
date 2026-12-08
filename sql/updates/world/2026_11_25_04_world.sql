-- Arathi Highlands quest drops: Witherbark Tusk 4503 and Medicine Pouch 4522 (Worth Its Weight in Gold 26035), Stromgarde Badge
-- 4506 (Stromgarde Badges 26095). mop had every row at 50 %.
-- Sourced: TDB 4.4.2 and 12.1.0 agree on every row: 80 % on the Witherbark trolls 2552-2558 (pouch on the Witch Doctor 2555) and
-- the Syndicate Prowler 2588 (also the loot of the sleeping Syndicate Thieves 24477), Conjuror 2590 and Magus 2591; 100 % on
-- Zalas Witherbark 2605; 75 % on the Witherbark Fisher 51631 and Witch Doctor 51633. Wowhead's percentages are of all kills,
-- not of quest holders, so no rate is certain; by the user's rule the less grindy sourced value is taken.
-- Left: Syndicate Thief 2241 (no spawn, no TDB row) stays at 50 %.
UPDATE `creature_loot_template` SET `ChanceOrQuestChance` = -80 WHERE `item` = 4503 AND `entry` IN (2552,2553,2554,2555,2556,2557,2558);
UPDATE `creature_loot_template` SET `ChanceOrQuestChance` = -80 WHERE `item` = 4522 AND `entry` = 2555;
UPDATE `creature_loot_template` SET `ChanceOrQuestChance` = -100 WHERE `item` = 4503 AND `entry` = 2605;
UPDATE `creature_loot_template` SET `ChanceOrQuestChance` = -75 WHERE `item` = 4503 AND `entry` IN (51631,51633);
UPDATE `creature_loot_template` SET `ChanceOrQuestChance` = -75 WHERE `item` = 4522 AND `entry` = 51633;
UPDATE `creature_loot_template` SET `ChanceOrQuestChance` = -80 WHERE `item` = 4506 AND `entry` IN (2588,2590,2591);

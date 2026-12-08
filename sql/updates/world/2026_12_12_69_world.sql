-- Lost Isles (LI-Q2): heart and part drops at the lumber yard and the Slave Pits (dossier L6 F5).
-- Sourced: Candy Cane's Fickle Heart 52559: TDB both 100 % (quest); Spare Shredder Parts 52530 from Steamwheedle Sharks:
-- TDB both 75 %. Chip Endale's Still-Beating Heart 52531: neither TDB has a row and Wowhead's 55.75 % counts kills by
-- players without the quest, so the user's rule (the less grindy value when not certain): 100 %. One kill, one heart.
UPDATE `creature_loot_template` SET `ChanceOrQuestChance` = -100 WHERE `entry` = 39363 AND `item` = 52531;
UPDATE `creature_loot_template` SET `ChanceOrQuestChance` = -100 WHERE `entry` = 39426 AND `item` = 52559;
UPDATE `creature_loot_template` SET `ChanceOrQuestChance` = -75 WHERE `entry` = 39354 AND `item` = 52530;

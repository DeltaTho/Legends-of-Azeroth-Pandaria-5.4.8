-- Lost Isles (LI-Q2): Kaja'Cola drops in the Gallywix Labor Mine, and the soulstone (dossier L5 F10).
-- Sourced: TDB 12.1.0 + 4.4.2 - Brute Overseer 39193 drops Kaja'Cola Zero-One 52483 and 52484 at 75 % (quest); the
-- cola objects 202552-202554 give 52484 to quest holders only; Blastshadow's Soulstone 52481 comes from his corpse /
-- chest, not from Delicia (quest text: HIS soulstone). Kept (ours, comments 2010-12-23 [+10], 2010-12-09 [+4]): 52483
-- also from the glowing cans and wheelbarrows.
UPDATE `creature_loot_template` SET `ChanceOrQuestChance` = -75 WHERE `entry` = 39193 AND `item` IN (52483, 52484);
UPDATE `gameobject_loot_template` SET `ChanceOrQuestChance` = -100 WHERE `entry` IN (202552, 202553, 202554) AND `item` = 52484;
DELETE FROM `creature_loot_template` WHERE `entry` = 39195 AND `item` = 52481;

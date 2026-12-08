-- Lost Isles: Intact Naga Hide drops three times in four (dossier L3 F01, 24859 Naga Hide).
--
-- Sourced: both TDBs (4.4.2 and 12.1.0) give Intact Naga Hide 50437 at 75 % (quest drop) from the Vashj'elan Warrior 38359 and
-- Siren 38360; mop had 37 % / 30 %. House rule: the correct rate when certain.
-- The Damaged Naga Hide folklore (comments) is not built: 50438 is in no loot row of either TDB.
UPDATE `creature_loot_template` SET `ChanceOrQuestChance` = -75 WHERE `entry` IN (38359, 38360) AND `item` = 50437;

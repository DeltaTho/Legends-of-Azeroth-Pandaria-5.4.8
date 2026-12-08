-- Azshara, First Degree Mortar (14471): the Forlorn Ridge / Eldarath naga drop nothing.
-- Spitelash Screamer 6193 and Spitelash Myrmidon 6196 are level 12 since the Cataclysm revamp but still carried their
-- classic level-50 loot tables (24 and 37 rows: world greens and blues, level-50 cloth, Two of Beasts), on a 60 s
-- respawn and under a mortar that kills them a dozen at a time.
-- Sourced: Wowhead 6196 2011-11-18 [+5] and reply (the mortar targets cannot be looted, the group at 27.6,52.6 "dropped
-- nothing", the valley ones "didn't seem to be lootable, even when killed the normal way"), 2012-04-24 [+4] ("they
-- don't drop anything in Cata"), 6193 2011-11-18 [+2]; neither TDB (4.4.2, 12.1.0) has a creature_loot_template row
-- for 6193 or 6196.
-- The -100 quest row for Some Rune 13815 goes with the table: its quest 5534 (Kim'jael's "Missing" Equipment) is
-- retired, Kim'jael 8420 is not spawned. Pickpocket loot and Warlord Krellian 8408 (both TDBs give him a table) stay.
UPDATE `creature_template` SET `lootid` = 0 WHERE `entry` IN (6193, 6196);
DELETE FROM `creature_loot_template` WHERE `entry` IN (6193, 6196);

-- Wanted! Marez Cowl (26024) and Wanted! Otto and Falconcrest (26079) come from the Wanted Board 2713 at Refuge Pointe only.
-- Sourced: TDB 4.4.2 and 12.1.0 (gameobject_queststarter 2713 only; Captain Nials starts 26093, 26095, 26542 and 26982 there)
-- and Wowhead MoP Classic ("Start: Wanted Board"). mop also had Captain Nials 2700 as a starter. She stays their ender.
DELETE FROM `creature_queststarter` WHERE `id` = 2700 AND `quest` IN (26024, 26079);

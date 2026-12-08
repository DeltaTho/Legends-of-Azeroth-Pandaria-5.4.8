-- Northern Stranglethorn: Kurzen Medicine Men flee but do not heal (Bad Medicine 26732).
--
-- mop's Kurzen Medicine Man 940 had three SmartAI rows: 0 "Renew" (3359 Drink Potion on a friend below 30 %), 1 Inner Fire below
-- 30 %, 2 flee for assist at 15 %. Both TDBs (4.4.2, 12.1.0) keep only the flee row; a 2013-01-25 [+3] comment says how weak
-- they have become, they "used to cast several powerful spells + some strong healing" (the healing comments are all pre-4.0).
-- Sourced: delete rows 0 and 1, keep the flee.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 940 AND `source_type` = 0 AND `id` IN (0, 1);

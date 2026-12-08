-- Kezan spawns KP-8 / KP-15: 38 visible doubles and 7 Mook Disguise statics.
--
-- KP-8. Phase-aware review of research doubles.md + layers.md "same entry twice on one spot": copies <= 1.5 yd from another
-- spawn of the same entry that shares a phase bit, neither on a path (MovementType 2), neither carrying the 90636
-- invisibility. Re-checked against mop_world 2026-12-01: every row below has a visible partner of the same entry within 1.5 yd
-- sharing a bit, and none has a formation, pool, event, linked_respawn or SmartAI row. 339 pairs 1.5-14 yd apart are crowd
-- spacing and 36 are phase layers: not touched. Entries: rats 2110, roaches 4076, citizens 35063/35075, partygoers 35186/
-- 35236/35238, cocktail 48341, socialites 48961/48962, 49773/49774.
-- KP-15. Mook Disguise 48925 x7 (mask 1, villa): neither TDB spawns the entry, no quest, script or SmartAI names it (the
-- template aura 75098 stays: the 14123 cap beam-in visual uses it).
-- Ours: nothing; deletes only.
DELETE FROM `creature_addon` WHERE `guid` IN (229083,229099,229331,229467,230092,230222,228994,229072,229424,230170,230208,
  228893,228951,229003,229316,229468,230171,230255,230389,230787,230901,230895,228944,229923,230830,229646,229690,230382,
  229793,229848,229740,230530,371755,371768,371772,229911,228894,230726,
  230370,230374,230375,230531,230533,230535,230536);
DELETE FROM `creature` WHERE `map`=648 AND `guid` IN (229083,229099,229331,229467,230092,230222,228994,229072,229424,230170,230208,
  228893,228951,229003,229316,229468,230171,230255,230389,230787,230901,230895,228944,229923,230830,229646,229690,230382,
  229793,229848,229740,230530,371755,371768,371772,229911,228894,230726);
DELETE FROM `creature` WHERE `map`=648 AND `id`=48925 AND `guid` IN (230370,230374,230375,230531,230533,230535,230536);

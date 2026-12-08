-- Ashenvale (Horde), S6 fix round 2: the same-spot doubles G listed for D and A (dossier G P8 hand-offs; coverage audit item 4).
-- Sourced: both TDBs have at most one such pair per entry. Each pair: same entry, phase 1, no event, 0.7-1.9 yd apart.
--   Wrathtail Wave Rider 3713: 240024 / 246432 and 241280 / 246447; Wrathtail Sorceress 3717: 241167 / 246437;
--   Rotting Slime 3928: 237982 / 238364 (238041 / 238398 at 2.2 yd is left, as G's 2 yd rule left it).
-- Ours: which copy goes - the one with a waypoint path stays (246447, 246437 patrol), otherwise the higher guid goes. The
--   deleted four have no addon, path, pool, event, formation, SmartAI or SmartAI-target row.
DELETE FROM `creature` WHERE `map`=1 AND `zoneId`=331 AND `id` IN (3713,3717,3928) AND `guid` IN (246432,241280,241167,238364);

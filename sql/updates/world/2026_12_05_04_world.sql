-- Northern Stranglethorn: the altar of Naias is empty until the Gift is used; one Bloodscalp on each spot.
--
-- An Unusual Patron 9457 (H) / The Altar of Naias 26731 (A): the Gift of Naias casts 30015 (spell focus 1373 = Altar of Naias
-- 181636, 10 yd), which sends event 10554: 5 s later Naias 17207 is summoned at the altar for 5 minutes; his SmartAI row 2 (On Just
-- Summoned, target the summoner) says "Who challenges Naias? ..." (creature_text 17207 g0, broadcast 13560). Condition 17/30015 refuses the Gift while a living Naias is within 100 yd. mop also had a static Naias (guid 312920,
-- 4.7 yd from the altar, respawn 300 s); neither TDB spawns him, so the Gift was refused until someone killed the static one
-- and the summon never played. Sourced (event script, condition, comments 2007-2008 and 26731 2010-11-25 [+2]): delete it.
--
-- Stacked Bloodscalp spawns (not pooled, no events): 312950 is a Witch Doctor 0.7 yd from Witch Doctor 312872; the others stand
-- 0-2.5 yd from a Bloodscalp of another entry (layers-33.txt). Ours: keep the lower guid of each pair (both TDBs have one troll
-- on each of these spots).
DELETE FROM `creature_addon` WHERE `guid`=312920;
DELETE FROM `creature` WHERE `guid`=312920 AND `id`=17207;
DELETE FROM `creature_addon` WHERE `guid` IN (312950,302493,312947,312957,312941,312959,312956,312953,312952);
DELETE FROM `creature` WHERE `guid` IN (312950,302493,312947,312957,312941,312959,312956,312953,312952) AND `id` IN (588,595,597,660,671);

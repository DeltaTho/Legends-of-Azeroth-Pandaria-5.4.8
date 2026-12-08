-- The Lost Isles, Kaja'mite Cavern and the crash-site jungle: L1 F9 / F10 (dossier L1, drafted in tmp\L1\L1_draft.sql; plan R2
-- gives the spawn part to LI-P).
-- F9 Smart Mining Monkeys 35812: 45 spawns in one phase (mask 2) where both TDBs have 14-16; the 14021 miner stops while a
--    monkey is within 10 yd (zone_lost_isles.cpp), so every extra copy lengthens the escort. The 26 stacked / offset copies of
--    doubles.md go (45 -> 19). Bomb-Throwing Monkeys 34699: 46 (mask 15) against 38 retail; 7 idle copies go, the four that
--    walk their own waypoint path (231191 231314 231662 231767) stay. Where L1's list and the LS hand-off differ (LS would
--    also delete the four patrols and keep 231287) L1's wins: it is the quest owner's and it looked at the paths.
-- F10 Frightened Miners 35810 (cave dressing; the escort miner is the summoned 35813): template addon 29266 Permanent Feign
--    Death and all 8 spawns wander 3 yd, so the dead ones slide about. Both TDBs: 7 spawns, all idle, 4 dead in the cave
--    (addon 29266) and 3 alive by Dampwick (own empty addon; mop 230905 / 230908 / 230965 already have one). 230907 has no
--    retail spot (nearest TDB miner 26.7 yd). The dead ones get IMMUNE_TO_PC | IMMUNE_TO_NPC on the spawn (768 on top of the
--    template's 32768; a spawn's unit_flags replace the template's).
-- Sourced: TDB 12.1.0 / 4.4.2 spawns, MovementType and addons. Ours: which monkey copies go; the corpse flags.
-- Idempotent: DELETEs name guid AND id; absolute UPDATEs.

-- F9 Smart Mining Monkey 35812 x26
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 35812 AND `guid` IN (231165,231166,231208,231210,231774,231775,231776,231777,231778,231779,231780,231786,231787,231788,231790,231794,231795,231798,231800,231801,231802,231809,231811,231815,231816,231817));
DELETE FROM `waypoint_data` WHERE `id` IN (231165,231166,231208,231210,231774,231775,231776,231777,231778,231779,231780,231786,231787,231788,231790,231794,231795,231798,231800,231801,231802,231809,231811,231815,231816,231817) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 35812 AND `guid` IN (231165,231166,231208,231210,231774,231775,231776,231777,231778,231779,231780,231786,231787,231788,231790,231794,231795,231798,231800,231801,231802,231809,231811,231815,231816,231817);
-- F9 Bomb-Throwing Monkey 34699 x7 (idle copies)
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 34699 AND `guid` IN (231193,231286,231287,231288,231292,231664,231768));
DELETE FROM `waypoint_data` WHERE `id` IN (231193,231286,231287,231288,231292,231664,231768) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 34699 AND `guid` IN (231193,231286,231287,231288,231292,231664,231768);
-- F10 Frightened Miner 35810
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `id` = 35810 AND `guid` IN (230902,230903,230905,230906,230908,230963,230965);
UPDATE `creature` SET `unit_flags` = 33536 WHERE `id` = 35810 AND `guid` IN (230902,230903,230906,230963);
-- F10 the eighth miner, no retail spot
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 35810 AND `guid` IN (230907));
DELETE FROM `waypoint_data` WHERE `id` IN (230907) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 35810 AND `guid` IN (230907);

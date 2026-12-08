-- The Lost Isles: stacked copies of quest-owned mobs (LS hand-off tmp\LS\handoff-doubles.tsv, re-judged by LI-P).
-- Rule (ours): a row goes only when it stands within 3 yd of a kept row of the same entry that shares a phase with it - two
-- mobs on one point - and it is not on a waypoint path. The hand-off's 3-5 yd "stacks" (retail spacing for pack mobs) and its
-- "thinning" rows (5-12 yd apart; fewer kill targets) are NOT applied; the Oomlot Warriors 38531 keep all their rows (their
-- TDB rows are sniffed attack waves on shared points, 398 of 425 within 5 yd of another). Smart Mining Monkeys / Bomb-Throwing
-- Monkeys are L1's own list in 2026_12_12_18.
-- Sourced: positions against TDB 12.1.0. Ours: the 3 yd rule and which of two stacked rows stays.
-- Idempotent: every DELETE names guid AND id.

-- 36103 SI:7 Operative: 1.1 yd from 232564 (172)
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 36103 AND `guid` IN (232503));
DELETE FROM `waypoint_data` WHERE `id` IN (232503) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 36103 AND `guid` IN (232503);
-- 36681 Ravenous Lurker: 2.3 yd from 233123
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 36681 AND `guid` IN (232912));
DELETE FROM `waypoint_data` WHERE `id` IN (232912) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 36681 AND `guid` IN (232912);
-- 38111 Wild Clucker (24671): 0.2-1.7 yd from a kept clucker; 145 -> 140 against 129 TDB rows
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 38111 AND `guid` IN (232777,232799,232860,233185,234497));
DELETE FROM `waypoint_data` WHERE `id` IN (232777,232799,232860,233185,234497) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 38111 AND `guid` IN (232777,232799,232860,233185,234497);
-- 38187 Spiny Raptor: 0.2 and 2.4 yd from a kept raptor
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 38187 AND `guid` IN (232823,232877));
DELETE FROM `waypoint_data` WHERE `id` IN (232823,232877) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 38187 AND `guid` IN (232823,232877);
-- 38409 Goblin Survivor at the volcano camp: 1.0 yd from 234420 (182)
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 38409 AND `guid` IN (234425));
DELETE FROM `waypoint_data` WHERE `id` IN (234425) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 38409 AND `guid` IN (234425);
-- 38745 Kezan Citizen: 234424 at the volcano camp, 2.6 yd from 234465 (182); 232810 on the B.C. Eliminator 232725 in town, 0.6 yd from
-- the other rider 232726 (both mask 1 today; 232726 gets 8192 in 2026_12_12_02)
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 38745 AND `guid` IN (232810,234424));
DELETE FROM `waypoint_data` WHERE `id` IN (232810,234424) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 38745 AND `guid` IN (232810,234424);
-- 38643 Goblin Captive (24925): the 26th captive, walking a waypoint path with no Oomlot Shaman of its own (nearest 10.2 yd,
-- every other captive has one at 4.0 yd); TDB 25. Pairs the doubled shaman 233832 deleted in 2026_12_12_09
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 38643 AND `guid` IN (233186));
DELETE FROM `waypoint_data` WHERE `id` IN (233186) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 38643 AND `guid` IN (233186);

-- Kezan phasing KP-6 / KP-7: roaches, rabbots and worms stay for their chapters; each supermodel stands once.
--
-- KP-6 (sourced, TDB 12.1/4.4.2): Roach 4076 and Rabbot 49772 are in retail 378, 383 and 384; ours were chapter 1 only
-- (mask 1) -> 255. Tunneling Worm 34865: Wowhead comment 2011-12-15 [+4] "the worms phase out after the pirates attack" and
-- the retail 379 sniff has 5 -> 378..380 = 7 (not 255). The static worms wander 10 yd as TDB 378 (26 of 31 are
-- MovementType 1); the 3 path worms (MovementType 2) are kept.
-- KP-7: each Goblin Supermodel 37054-37057 stands twice in 378 (a mask-1 copy and the mask-15 copy 0.5-4 yd away); retail
-- 378 has one each. The mask-1 copies 229369-229372 go; the 15 / 240 pair stays (it matches the 37046 photo-shoot bunnies).
-- Ours: nothing.
UPDATE `creature` SET `phaseMask`=255 WHERE `map`=648 AND `zoneId`=4737 AND `id` IN (4076,49772) AND `phaseMask`=1;
UPDATE `creature` SET `phaseMask`=7 WHERE `map`=648 AND `zoneId`=4737 AND `id`=34865 AND `phaseMask`=1;
UPDATE `creature` SET `MovementType`=1, `wander_distance`=10 WHERE `map`=648 AND `id`=34865 AND `MovementType`=0;
DELETE FROM `creature_addon` WHERE `guid` IN (229369,229370,229371,229372);
DELETE FROM `creature` WHERE `guid` IN (229369,229370,229371,229372) AND `id` IN (37054,37055,37056,37057);

-- Lost Isles (LI-Q2): 25058 Land Mine traps - WITHDRAWN (walk LW6 BLOCK B1).
-- This file first added 53 static traps 202463 on the Land Mines (guids 3152800-3152852). Walk LW6 traced an endless loop:
-- 42807 Detonate's effect 1 ACTIVATE_OBJECT hits the mine and the trap on the same spot (1 yd), each Use casts 42807 again,
-- and the map script queue runs same-tick commands with no depth cap - the world thread hangs on the first grenade or the
-- first player within 5 yd of a mine. The traps are not shipped: the mine just closes on a grenade, as before (dossier L5 F8
-- back to "not built"). Kept as a cleanup in case an earlier copy of this file was applied anywhere.
DELETE FROM `gameobject` WHERE `guid` BETWEEN 3152800 AND 3152852 AND `id` = 202463;

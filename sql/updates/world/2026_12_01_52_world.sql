-- Stonetalon Mountains (zone 406), scope F: Azure Iron Ore bunnies wander away from the peons who carry/mine them (F8).
-- Both TDBs: every 40995 and 40904 spawn idle, each peon 0.4-0.5 yd from its ore. Leaves the 3 ore and 3 peons on paths alone
-- (the ore at the Windshear balloon is part of the Alliance balloon set piece).
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `id` IN (40995, 40904) AND `map` = 1 AND `zoneId` = 406 AND `MovementType` = 1;

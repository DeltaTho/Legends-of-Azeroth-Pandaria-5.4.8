-- Lost Isles (LI-Q2, delta review M8): the caldera camp's brawls move off the service NPCs.
-- 2026_12_12_75 sends each Champion onto the closest Goblin Survivor within 20 yd; the camp's two Survivors (234425 is
-- deleted by LI-P 12_17) stood 1 yd from Sally / Doc / Gobber (234420) and on Izzy / Ace (234417), so the whole cluster fought on top of the vendor,
-- trainer and bank, and a click meant for them could land on a Champion and pull the cluster.
-- What the player sees: the Survivors fight the Champions 10-12 yd from the camp's NPCs, which the Champions leave to
-- join those fights; Doc, Sally, Gobber, Izzy and Ace stand clear.
-- Ours: the two spots (ground z from the 5.4.8 map tiles, port-sniffed-spawns ground.py: tmp\LI-Q2\ground_camp.py).
UPDATE `creature` SET `position_x` = 1446.0, `position_y` = 1295.0, `position_z` = 114.9 WHERE `guid` = 234420 AND `id` = 38409;
UPDATE `creature` SET `position_x` = 1472.0, `position_y` = 1228.0, `position_z` = 119.9 WHERE `guid` = 234417 AND `id` = 38409;

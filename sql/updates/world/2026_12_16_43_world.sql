-- Azshara, 14485 Ticker Required: the Runestone Bunnies 36843 stand still, as both TDBs (282716-282719, 283010-283014:
-- MovementType 0, wander 0). The 24 local spawns wandered 3 yd, so the three bunnies stacked up each Spitelash
-- Runestone and the one on the ground beside it drifted off the stone they mark. All 24 are kept (consistency.md
-- ruling 3): they are the explosion and the planting spot of the runestone event (zone_azshara_c2.cpp).
-- Sourced: both TDBs.
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `id` = 36843 AND `map` = 1;

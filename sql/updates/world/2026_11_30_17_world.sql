-- Ashenvale, 13805 Pierce Their Heart!: the invisible Forest Heart Bunny (33847, the Throw Blood target) stands still as both
-- TDBs (their spawn 270016 at the same spot: MovementType 0, wander 0); mop let it wander 3 yd.
UPDATE `creature` SET `MovementType`=0, `wander_distance`=0 WHERE `guid`=238153 AND `id`=33847;

-- Mulgore, 20441 Rite of Vision: the Wolf Spirit 36834 stood for good after its leap with the player seated on it (walk W3 B1).
-- Cause: the leap (SmartAI JUMP_TO_POS on WAYPOINT_REACHED 3) ran inside the point generator's MovementInform; SmartAI then queued
-- the move to point 4 under the jump, and the jump's EffectMovementGenerator::Finalize -> MotionMaster::Initialize dropped it.
-- Nothing moved the wolf again (infinite summon, no leave button on seat 6486).
-- Fix: the leap stays (points 3 -> 4 cross the lake east of Bloodhoof: terrain down to z -29.9 under water at -13.9, about 90 yd
-- wide; walking it would take the wolf through deep water). Path 36834 now ends at point 3; on its end (SmartAI::EndPath runs in
-- the AI update, outside the motion update) the wolf leaps to the old point 4 and a timed actionlist starts the rest of the ride,
-- old points 5-38 as path 3683401 points 1-34, 6 s later (the 121 yd leap at 25 yd/s takes about 4.8 s, after which the effect
-- generator has re-initialised to idle). The end of that path drops the rider and despawns the wolf, as before at point 38.
-- Sourced: nothing about the wolf's route or the leap (neither TDB has AI or a path for 36834; dossier A: the whole ride is mop's
-- own data). Ours: the split, the 6 s wait (about 1.2 s standing on the far shore). Coordinates unchanged.

DELETE FROM `waypoints` WHERE `entry` = 36834 AND `pointid` >= 4;
DELETE FROM `waypoints` WHERE `entry` = 3683401;
INSERT INTO `waypoints` (`entry`, `pointid`, `position_x`, `position_y`, `position_z`, `orientation`, `delay`, `point_comment`) VALUES
(3683401,1,-1926.57,-467.439,-6.96958,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,2,-1883.69,-469.655,-7.57699,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,3,-1834.27,-474.585,-3.4593,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,4,-1799.2,-482.113,-1.46407,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,5,-1763.01,-495.903,-9.01428,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,6,-1724.07,-513.012,-12.6481,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,7,-1684.8,-527.991,-18.0926,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,8,-1641.83,-540.264,-30.8554,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,9,-1601.83,-547.174,-45.7973,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,10,-1570.57,-553.269,-49.929,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,11,-1527.8,-559.512,-56.0819,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,12,-1493.84,-563.026,-56.1672,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,13,-1446.93,-578.818,-58.4184,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,14,-1412.99,-595.302,-55.1982,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,15,-1365.9,-609.021,-60.0143,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,16,-1324.53,-620.549,-59.1654,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,17,-1288.88,-630.616,-59.474,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,18,-1256.99,-636.825,-59.1763,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,19,-1217.26,-638.394,-57.4297,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,20,-1171.93,-638.448,-58.0467,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,21,-1134.29,-639.583,-55.9974,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,22,-1092.46,-642.073,-53.2336,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,23,-1063.88,-650.43,-53.2383,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,24,-1034.05,-642.391,-55.6904,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,25,-1016.25,-624.233,-58.99,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,26,-995.998,-603.297,-58.6085,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,27,-970.778,-575.835,-56.6421,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,28,-945.002,-548.418,-53.8678,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,29,-924.691,-526.733,-47.6164,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,30,-899.311,-501.106,-36.0967,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,31,-877.137,-490.043,-33.4259,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,32,-857.128,-490.049,-31.2665,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,33,-833.062,-487.068,-29.1206,NULL,0,'Wolf Spirit - Rite of Vision after the leap'),
(3683401,34,-804.26,-486.703,-32.1506,NULL,0,'Wolf Spirit - Rite of Vision after the leap');

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36834;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36834 AND `source_type` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (3683400, 3683401) AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(36834, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 80, 3683400, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wolf Spirit - On Summoned - Run Script'),
(36834, 0, 1, 4, 58, 0, 100, 0, 3, 36834, 0, 0, 97, 25, 25, 0, 0, 0, 0, 1, 0, 0, 0, -1974.44, -460.366, -8.1413, 0, 'Wolf Spirit - On Waypoint Ended 3 - Jump To Pos (across the lake)'),
(36834, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 80, 3683401, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wolf Spirit - Linked To Id 1 - Run Script (rest of the ride)'),
(36834, 0, 2, 3, 58, 0, 100, 0, 34, 3683401, 0, 0, 28, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wolf Spirit - On Waypoint Ended - Remove All Auras'),
(36834, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wolf Spirit - Linked To Id 2 - Despawn'),
(3683400, 9, 0, 0, 0, 0, 100, 0, 2000, 2000, 0, 0, 53, 1, 36834, 0, 20441, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wolf Spirit - On Script - Waypoint Start'),
(3683401, 9, 0, 0, 0, 0, 100, 0, 6000, 6000, 0, 0, 53, 1, 3683401, 0, 20441, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Wolf Spirit - On Script - Waypoint Start (after the leap)');

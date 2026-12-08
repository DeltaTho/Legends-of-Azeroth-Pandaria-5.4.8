-- Stonetalon Mountains (Horde), S1 fix round 2 (coverage 1.2): Queen Silith 41185 patrols Webwinder Hollow (26063).
-- Sourced: comments 2010-11-28 [+28] and 2010-11-27 [+10] ("keep circling") - she circles the hollow; both TDBs put her spawn at
-- (484.014, 567.974, 76.0935), standing (a sniff of one moment). No sniffed path exists anywhere.
-- Ours: the path - 12 points on the hollow floor through creeper / venomspitter spawn spots, clockwise in map view, about
-- 670 yd, starting at the sniffed spot; z from the 5.4.8 terrain (ground.py: no model surfaces at the points, steepest step
-- 3.4 yd per 4 yd on one leg). Her mop spot was (643, 592) with a 3 yd wander.
UPDATE `creature` SET `position_x`=484.014, `position_y`=567.974, `position_z`=76.0935, `MovementType`=2, `wander_distance`=0, `currentwaypoint`=0 WHERE `guid`=273551 AND `id`=41185;
DELETE FROM `creature_addon` WHERE `guid`=273551;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`StandState`,`AnimTier`,`VisFlags`,`SheathState`,`PvPFlags`,`emote`,`auras`) VALUES
(273551,273551,0,0,0,0,1,0,0,NULL);
DELETE FROM `waypoint_data` WHERE `id`=273551;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_flag`,`action`,`action_chance`,`wpguid`) VALUES
(273551,1,484.014,567.974,76.09,0,0,0,0,100,0),
(273551,2,468,602,74.89,0,0,0,0,100,0),
(273551,3,515,650,74.95,0,0,0,0,100,0),
(273551,4,574,661,74.57,0,0,0,0,100,0),
(273551,5,626,648,75.68,0,0,0,0,100,0),
(273551,6,684,581,77.83,0,0,0,0,100,0),
(273551,7,690,508,76.47,0,0,0,0,100,0),
(273551,8,648,480,82.57,0,0,0,0,100,0),
(273551,9,594,490,77.95,0,0,0,0,100,0),
(273551,10,561,473,78.04,0,0,0,0,100,0),
(273551,11,514,489,76.26,0,0,0,0,100,0),
(273551,12,479,520,75.86,0,0,0,0,100,0);

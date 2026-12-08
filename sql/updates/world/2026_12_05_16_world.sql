-- Northern Stranglethorn: crocolisks along the rivers, no doubled Snapjaws or Berserker, sleeping trolls lie still.
--
-- D-9 Supply and Demand 26343: River Crocolisk 1150 8 spawns on the camp's stretch, respawn 300 s; both TDBs 18 down the river to
--   (-11780,-394), respawn 120. Sourced: the 8 TDB spots that are not doubles of a mop spawn (3158100-3158107), every 1150 at 120 s.
-- D-10 Excelsior 26345: one Elder Snapjaw Crocolisk 2635 skin "to the south, near the border with the cape; follow the river south
--   from the lake" (2010-12-01 [+3]); mop 3 at the far south end, both TDBs 10 along the river: the 7 others (3158108-3158114),
--   respawn 300 as the TDBs.
-- D-11 Some Assembly Required 26344: six old-layout Snapjaw Crocolisks 1152 stood 1-4 yd from the sniffed set (mop 28, TDB 22).
-- D-12 Zul'Mamwe Mambo 26405 / 26779: Skullsplitter Berserker 34973 stood 1 yd from 183494; its pool 210 had no other member.
-- D-13 Six Skullsplitters with Cosmetic - Sleep Zzz (78677) wandered (MovementType 1); both TDBs have them idle on the same spots.
DELETE FROM `creature` WHERE `guid` BETWEEN 3158100 AND 3158107;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(3158100,1150,0,33,0,1,1,0,0,0,0,-11489.5,169.247,2.45145,0.639735,120,3,0,750,0,1),
(3158101,1150,0,33,0,1,1,0,0,0,0,-11549.0,141.666,14.0978,4.71239,120,3,0,750,0,1),
(3158102,1150,0,33,0,1,1,0,0,0,0,-11660.5,-324.972,14.5438,2.78565,120,3,0,750,0,1),
(3158103,1150,0,33,0,1,1,0,0,0,0,-11647.4,-250.066,5.52238,4.48317,120,3,0,750,0,1),
(3158104,1150,0,33,0,1,1,0,0,0,0,-11692.8,-358.381,12.8095,5.95278,120,3,0,750,0,1),
(3158105,1150,0,33,0,1,1,0,0,0,0,-11744.3,-352.99,5.55078,0.560392,120,3,0,750,0,1),
(3158106,1150,0,33,0,1,1,0,0,0,0,-11752.1,-394.389,15.8021,4.27153,120,3,0,750,0,1),
(3158107,1150,0,33,0,1,1,0,0,0,0,-11781.8,-324.926,12.7281,3.85278,120,3,0,750,0,1);
UPDATE `creature` SET `spawntimesecs`=120 WHERE `id`=1150;

DELETE FROM `creature` WHERE `guid` BETWEEN 3158108 AND 3158114;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`) VALUES
(3158108,2635,0,33,0,1,1,0,0,0,0,-12214.5,-377.464,15.2921,0.479595,300,3,0,853,100,1),
(3158109,2635,0,33,0,1,1,0,0,0,0,-12230.9,-295.632,15.1976,0.0445221,300,3,0,853,100,1),
(3158110,2635,0,33,0,1,1,0,0,0,0,-12326.0,-342.334,16.3745,2.01677,300,3,0,853,100,1),
(3158111,2635,0,33,0,1,1,0,0,0,0,-12378.2,-344.838,19.8321,4.48405,300,3,0,853,100,1),
(3158112,2635,0,33,0,1,1,0,0,0,0,-12377.5,-253.292,16.4478,6.22482,300,3,0,853,100,1),
(3158113,2635,0,33,0,1,1,0,0,0,0,-12422.5,-341.594,16.12,2.64433,300,3,0,853,100,1),
(3158114,2635,0,33,0,1,1,0,0,0,0,-12444.5,-242.357,13.6069,3.15608,300,3,0,853,100,1);

DELETE FROM `creature_addon` WHERE `guid` IN (183659,183762,183791,183795,183796,183840);
DELETE FROM `creature` WHERE `guid` IN (183659,183762,183791,183795,183796,183840);

DELETE FROM `pool_creature` WHERE `guid`=34973;
DELETE FROM `pool_template` WHERE `entry`=210 AND NOT EXISTS (SELECT 1 FROM (SELECT `pool_entry` FROM `pool_creature` WHERE `pool_entry`=210) x);
DELETE FROM `creature_addon` WHERE `guid`=34973;
DELETE FROM `creature` WHERE `guid`=34973;

UPDATE `creature` SET `MovementType`=0, `wander_distance`=0 WHERE `guid` IN (183667,183747,183668,183770,183693,183492);


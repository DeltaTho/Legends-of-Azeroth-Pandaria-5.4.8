-- Sunken Treasure (26051): the Calcified Elven Gems on the floor of The Drowned Reef respawn in 20 s, and the gem spot of both TDBs that mop lacked.
-- Sourced: spawntimesecs 20 on every 2712 spawn in the cove in TDB 4.4.2 and TDB 12.1.0 (mop had 180); Wowhead comments call the gems few
-- and slow to come back (2010-11-26 "too slow respawn rate", 2012-03-18 "quite spread out", 2025-07-29 "they only spawn one at a time").
-- Sourced: the spot at (-2144, -1674.24, -46.47) facing 3.77, TDB guid 30011 in both TDBs, about 70 yd from the nearest mop gem. mop's own two
-- spots that the TDBs lack (7053, 40805) are kept: 13 gems instead of the TDBs' 11, the less grindy choice.
UPDATE `gameobject` SET `spawntimesecs` = 20 WHERE `id` = 2712 AND `guid` IN (2700,4076,5405,7050,7053,40803,40804,40805,40806,40807,40808,40809);
DELETE FROM `gameobject` WHERE `guid` = 3141000;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`,`ScriptName`,`VerifiedBuild`) VALUES
(3141000,2712,0,45,328,1,1,0,0,-2144,-1674.24,-46.4712,3.76991,0,0,0.951057,-0.309016,20,255,1,'',0);
-- Ours: the rotation. The TDB row has the identity quaternion, which the client draws facing 0; it is set here from the orientation
-- (sin and cos of 3.76991 / 2), as mop's own copies of the other two identity-rotation TDB gems (40806, 40807) have real quaternions.

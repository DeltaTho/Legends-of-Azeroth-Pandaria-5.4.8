-- Stonetalon Mountains (zone 406), scope F: Pridewing wyvern/consort spots of TDB 12.1.0 with no local spawn (F7)
-- TDB 332913 / 332914 (4012), 332915 (4014); ground checked (terrain within 0.1 yd); values as the local siblings.
DELETE FROM `creature` WHERE `guid` BETWEEN 3149000 AND 3149002;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawntimesecs_max`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`npcflag2`,`unit_flags`,`unit_flags2`,`dynamicflags`,`ScriptName`,`walk_mode`,`VerifiedBuild`) VALUES
(3149000,4012,1,406,4942,1,1,0,0,0,0,1675.57,575.226,196.134,3.48002,60,0,3,0,923,0,1,0,0,0,0,0,'',0,0),
(3149001,4012,1,406,4942,1,1,0,0,0,0,1742.96,595.107,196.429,5.91234,60,0,3,0,923,0,1,0,0,0,0,0,'',0,0),
(3149002,4014,1,406,4942,1,1,0,0,0,0,1709.98,509.716,243.992,2.32131,300,0,3,0,923,0,1,0,0,0,0,0,'',0,0);

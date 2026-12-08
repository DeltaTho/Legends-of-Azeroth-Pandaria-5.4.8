-- Cape of Stranglethorn: Naga Explorers at the sniffed count (H-L2, E2's quests).
--
-- TDB 12.1.0 = 4.4.2 positions, H's method (see 2026_12_05_51): Naga Explorer 1907 24 -> 32 (26819 26487 26489; 32 TDB spots already lie
-- within 10 yd of a mop naga).
DELETE FROM `creature` WHERE `guid` BETWEEN 3159420 AND 3159427;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawntimesecs_max`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`npcflag2`,`unit_flags`,`unit_flags2`,`dynamicflags`,`ScriptName`,`walk_mode`,`VerifiedBuild`) VALUES
(3159420,1907,0,5287,0,1,1,0,0,0,0,-13690.4000,618.8260,10.3495,4.0379,60,0,3,0,0,0,1,0,0,0,0,0,'',0,0), -- TDB 1210+442 guid 335810
(3159421,1907,0,5287,0,1,1,0,0,0,0,-13821.8000,688.2490,2.5372,2.2572,60,0,3,0,0,0,1,0,0,0,0,0,'',0,0), -- TDB 1210+442 guid 335821
(3159422,1907,0,5287,0,1,1,0,0,0,0,-13879.1000,685.0600,7.9839,6.0873,60,0,3,0,0,0,1,0,0,0,0,0,'',0,0), -- TDB 1210+442 guid 335884
(3159423,1907,0,5287,0,1,1,0,0,0,0,-13924.5000,652.4510,8.2332,4.6655,60,0,3,0,0,0,1,0,0,0,0,0,'',0,0), -- TDB 1210+442 guid 335886
(3159424,1907,0,5287,0,1,1,0,0,0,0,-13923.4000,654.4490,8.5596,2.9687,60,0,3,0,0,0,1,0,0,0,0,0,'',0,0), -- TDB 1210+442 guid 336064
(3159425,1907,0,5287,0,1,1,0,0,0,0,-13858.1000,647.1320,12.9330,0.0999,60,0,3,0,0,0,1,0,0,0,0,0,'',0,0), -- TDB 1210+442 guid 336067
(3159426,1907,0,5287,0,1,1,0,0,0,0,-13883.0000,683.0290,9.2108,4.6999,60,0,3,0,0,0,1,0,0,0,0,0,'',0,0), -- TDB 1210+442 guid 336068
(3159427,1907,0,5287,0,1,1,0,0,0,0,-13819.1000,685.1900,3.7040,2.1707,60,0,3,0,0,0,1,0,0,0,0,0,'',0,0); -- TDB 1210+442 guid 336072

-- Ashenvale, Hellscream's Watch quest spawns as TDB 4.4.2 (less grindy; no source faults the counts):
-- Set Us Up the Bomb (13942) clay 195077 +4, Building Your Own Coffin (13983) plating 195138 +1 and bolts 195135 +2, Troll
-- Charm (6462) chests 178144 +7 (all TDB spots more than 15 yd from any mop spawn of the entry; TDB guids in the comments),
-- and respawn 120 s for the five quest objects as both TDBs (mop 300).
-- Breathing Room (13943): the two Astranaar Officer 34420 spots of TDB 4.4.2 that mop lacks (5 -> 7 of the TDB's 8); idle as
-- the TDB, respawn 60 and health as the existing officers.
DELETE FROM `gameobject` WHERE `guid` BETWEEN 3146950 AND 3146963;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`,`ScriptName`,`VerifiedBuild`) VALUES
(3146950,195138,1,331,1276,1,1,0,0,1992.53,-657.686,101.587,0,0,0,0,1,120,255,1,'',0) /* TDB 442 guid 206499 */,
(3146951,195135,1,331,1276,1,1,0,0,1984.56,-714.781,100.169,0,0,0,0,1,120,255,1,'',0) /* TDB 442 guid 206522 */,
(3146952,195135,1,331,1276,1,1,0,0,1935.64,-724.3,112.601,0,0,0,0,1,120,255,1,'',0) /* TDB 442 guid 206525 */,
(3146953,195077,1,331,415,1,1,0,0,2906.11,-462.446,108.077,0,0,0,0,1,120,255,1,'',0) /* TDB 442 guid 206538 */,
(3146954,195077,1,331,415,1,1,0,0,2902.09,-534.517,107.089,3.80482,0,0,0.945518,-0.325569,120,255,1,'',0) /* TDB 442 guid 206539 */,
(3146955,195077,1,331,415,1,1,0,0,2890.91,-423.629,107.089,4.27606,0,0,0.843391,-0.537301,120,255,1,'',0) /* TDB 442 guid 206542 */,
(3146956,195077,1,331,415,1,1,0,0,2875.86,-533.684,107.489,0,0,0,0,1,120,255,1,'',0) /* TDB 442 guid 206544 */,
(3146957,178144,1,331,4694,1,1,0,0,3436.19,-685.118,175.467,1.16937,0,0,0.551937,0.833886,120,255,1,'',0) /* TDB 442 guid 207231 */,
(3146958,178144,1,331,4694,1,1,0,0,3426.98,-604.053,183.848,0.436332,0,0,0.216439,0.976296,120,255,1,'',0) /* TDB 442 guid 207233 */,
(3146959,178144,1,331,4694,1,1,0,0,3406.52,-588.55,188.184,5.44543,0,0,0.406735,-0.913546,120,255,1,'',0) /* TDB 442 guid 207236 */,
(3146960,178144,1,331,4694,1,1,0,0,3401.35,-604.594,182.974,2.63544,0,0,0.968147,0.250383,120,255,1,'',0) /* TDB 442 guid 207237 */,
(3146961,178144,1,331,4694,1,1,0,0,3395.34,-629.416,179.277,5.09636,0,0,0.559193,-0.829037,120,255,1,'',0) /* TDB 442 guid 207238 */,
(3146962,178144,1,331,4694,1,1,0,0,3314.16,-676.172,163.504,2.30383,0,0,0.913544,0.406739,120,255,1,'',0) /* TDB 442 guid 207249 */,
(3146963,178144,1,331,4694,1,1,0,0,3301.66,-704.938,160.754,1.69297,0,0,0.748956,0.66262,120,255,1,'',0) /* TDB 442 guid 207250 */;
UPDATE `gameobject` SET `spawntimesecs`=120 WHERE `id` IN (195077,195135,195136,195138,178144) AND `map`=1;
DELETE FROM `creature` WHERE `guid` BETWEEN 3146990 AND 3146991;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawntimesecs_max`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`npcflag2`,`unit_flags`,`unit_flags2`,`dynamicflags`,`ScriptName`,`walk_mode`,`VerifiedBuild`) VALUES
(3146990,34420,1,331,415,1,1,0,0,0,0,2918.22,-311.962,107.178,5.08908,60,0,0,0,433,490,0,0,0,0,0,0,'',0,0) /* TDB 442 guid 269666 */,
(3146991,34420,1,331,415,1,1,0,0,0,0,2872.92,-567.127,107.214,4.20991,60,0,0,0,433,490,0,0,0,0,0,0,'',0,0) /* TDB 442 guid 269671 */;

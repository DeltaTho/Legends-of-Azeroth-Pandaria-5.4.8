-- Bael'dun Digsite (Mulgore) books of achievement 1244 (Well Read): mop spawned only 175750 The Battle of Grim Batol (guid
-- 216109); both TDBs (1210 and 442) also spawn Ironforge - the Awakening of the Dwarves 175736 (214671) and War of the Three
-- Hammers 175739 (214672) at the same table, and the comment of 2012-05-27 names all three. Positions, rotations and facings
-- are the TDB's; respawn 180 s as the neighbour 216109.
DELETE FROM `gameobject` WHERE `guid` IN (3169100,3169101);
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
  (3169100,175736,1,215,404,1,1,0,-1966.76,426.639,134.949,4.24115,0,0,0.85264,-0.522498,180,255,1), -- TDB 214671
  (3169101,175739,1,215,404,1,1,0,-1965.7,426.689,134.916,4.85202,0,0,0.656057,-0.754711,180,255,1); -- TDB 214672

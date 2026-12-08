-- Quest 744 Preparation for Ceremony: two of its map areas (blobs 1 and 6, the strip (-450,-16) to (-748,244) north of Thunder
-- Bluff, Windfury Ridge west end) lay over the Grimtotem / Thunder Bluff Brave camp with no Sorceress or Matriarch in them.
-- Sourced: Wowhead MoP Classic map pins of Windfury Sorceress 2964 (3 pins inside the two areas) and Windfury Matriarch 2965 (6 pins);
-- the quest_poi_points polygons are the 5.x ones (S1 owns quest_poi, untouched). 744 already completes from the other areas.
-- Ours: positions are the pin coordinates (+-10 yd in the source), z from the 5.4.8 terrain (ground.py) + 1; respawn 300 s,
-- random movement 3 yd as the other Sorceress / Matriarch spawns of the zone; facing 0.
DELETE FROM `creature` WHERE `guid` BETWEEN 3169110 AND 3169118;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
  (3169110,2964,1,215,215,1,1,0,-561,100,40.93,0,300,3,1),
  (3169111,2964,1,215,215,1,1,0,-576,46,18.91,0,300,3,1),
  (3169112,2964,1,215,215,1,1,0,-488,35,28.66,0,300,3,1),
  (3169113,2965,1,215,215,1,1,0,-605,111,30.77,0,300,3,1),
  (3169114,2965,1,215,215,1,1,0,-539,100,47.51,0,300,3,1),
  (3169115,2965,1,215,215,1,1,0,-605,100,26.36,0,300,3,1),
  (3169116,2965,1,215,215,1,1,0,-459,13,45.67,0,300,3,1),
  (3169117,2965,1,215,215,1,1,0,-510,13,18.66,0,300,3,1),
  (3169118,2965,1,215,215,1,1,0,-452,-30,57.49,0,300,3,1);

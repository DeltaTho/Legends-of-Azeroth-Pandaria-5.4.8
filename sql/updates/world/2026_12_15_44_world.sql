-- Azshara, Turning the Tables (14391): Kalec at the Northern Rocketway Terminus.
-- Kalec 35867 had one spawn, in Bilgewater Harbor (guid 194855), while the quest's map marker leads to the terminus.
-- Sourced: quest_poi_points of 14391 (turn-in marker) 4635 -7050, in mop_world and TDB 12.1; Wowhead pins of Kalec
-- 66.4/20.2 and 66.6/20.2 (= 4638.5 -7034.6 and 4638.5 -7045.6); Wowhead 14391 2010-11-25 "take the trip to the
-- Northern Rocketway Terminus"; 2011-09-26 "the Bilgewater Kalec takes it too" (that spawn stays). He starts Fade to
-- Black 24467 there as well (same entry).
-- The spot is between the two pins, 9 yd from Jellix; z is the terrain's. OURS: the orientation.
-- Phase: section E (2026_12_17) puts this spawn in phase 197, shown from Turning the Tables until Fade to Black is
-- rewarded ("Kalec phased out as I landed and Azuregos appeared", Wowhead 14392 2011-04-19). This file must apply
-- before E's: it re-creates the row in phase 0. Without E's row he simply stays visible beside Azuregos.
DELETE FROM `creature_addon` WHERE `guid` = 311490;
DELETE FROM `creature` WHERE `guid` = 311490;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`modelid`,`position_x`,`position_y`,
  `position_z`,`orientation`,`spawntimesecs`,`curhealth`) VALUES
(311490,35867,1,16,2497,1,1,0,4638.5,-7040.0,113.8,3.40,300,290400);

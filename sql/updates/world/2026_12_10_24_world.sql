-- Kyle's Gone Missing! 11129: Kyle the Frenzied's run round the village, the lunch objects, the map area (dossier B F6, F6b, F11).
-- Sourced: F6 path 188929 of both TDBs (12.1.0 = 4.4.2): 36 running points round Bloodhoof, replacing mop's 6 walking points
-- over 26 yd (Wowhead 2007-06-21 [+90] "runs fast in a wide circle past the mailbox, the bonfire, Mull Thunderhorn").
-- F6b: Kyle's Lunch 186265 is summoned by spell 42222 for 60 s; neither TDB spawns one; the two static copies are deleted.
-- F11: TDB 4.4.2 quest_poi index-0 area for Kyle at (-2459,-484), written in the 5.x format (objective 254209).
-- Ours: nothing. The Kyle script (C++, MoveIdle freeze after a feeding) is another section's; until it ships Kyle runs the loop
-- until the first feeding. quest_poi loads at startup and the client caches it: restart, then relog.
DELETE FROM `waypoint_data` WHERE `id`=261751;
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_flag`,`action`,`action_chance`,`wpguid`) VALUES
(261751,1,-2454.94,-482.136,-8.97948,0,0,1,0,100,0),
(261751,2,-2445.34,-476.395,-8.92086,0,0,1,0,100,0),
(261751,3,-2433.79,-468.785,-9.20522,0,0,1,0,100,0),
(261751,4,-2422.01,-460.858,-9.1759,0,0,1,0,100,0),
(261751,5,-2407.47,-451.07,-8.70993,0,0,1,0,100,0),
(261751,6,-2395.98,-443.42,-8.42222,0,0,1,0,100,0),
(261751,7,-2383.8,-436.212,-8.78844,0,0,1,0,100,0),
(261751,8,-2367.83,-425.967,-9.38671,0,0,1,0,100,0),
(261751,9,-2355.15,-413.835,-9.75652,0,0,1,0,100,0),
(261751,10,-2345.39,-403.032,-8.87064,0,0,1,0,100,0),
(261751,11,-2338.73,-387.213,-7.97681,0,0,1,0,100,0),
(261751,12,-2330.27,-374.08,-8.37519,0,0,1,0,100,0),
(261751,13,-2314.64,-365.663,-9.41672,0,0,1,0,100,0),
(261751,14,-2295.45,-360.874,-9.42468,0,0,1,0,100,0),
(261751,15,-2279.85,-357.148,-9.42468,0,0,1,0,100,0),
(261751,16,-2263.83,-363.376,-9.42468,0,0,1,0,100,0),
(261751,17,-2248.52,-370.238,-9.42468,0,0,1,0,100,0),
(261751,18,-2226.43,-386.156,-9.42468,0,0,1,0,100,0),
(261751,19,-2232.14,-416.578,-9.42205,0,0,1,0,100,0),
(261751,20,-2247.29,-439.615,-9.42475,0,0,1,0,100,0),
(261751,21,-2252.91,-448.416,-9.09973,0,0,1,0,100,0),
(261751,22,-2257.71,-455.921,-8.15442,0,0,1,0,100,0),
(261751,23,-2271.66,-475.713,-7.80418,0,0,1,0,100,0),
(261751,24,-2293.85,-483.264,-7.86093,0,0,1,0,100,0),
(261751,25,-2302.71,-490.694,-7.92982,0,0,1,0,100,0),
(261751,26,-2306.74,-494.585,-8.44247,0,0,1,0,100,0),
(261751,27,-2324.17,-516.494,-9.32393,0,0,1,0,100,0),
(261751,28,-2340.11,-535.209,-9.2326,0,0,1,0,100,0),
(261751,29,-2357.69,-538.25,-9.158,0,0,1,0,100,0),
(261751,30,-2372.68,-528.41,-9.15687,0,0,1,0,100,0),
(261751,31,-2391.28,-518.477,-8.4459,0,0,1,0,100,0),
(261751,32,-2404.81,-514.866,-7.4283,0,0,1,0,100,0),
(261751,33,-2418.06,-510.431,-6.09458,0,0,1,0,100,0),
(261751,34,-2431.22,-505.672,-6.06301,0,0,1,0,100,0),
(261751,35,-2443.9,-499.738,-7.60161,0,0,1,0,100,0),
(261751,36,-2462.4,-488.247,-9.27003,0,0,1,0,100,0);
UPDATE `creature` SET `MovementType`=2, `wander_distance`=0 WHERE `guid`=261751;
DELETE FROM `gameobject` WHERE `guid` IN (175043,175044) AND `id`=186265;
DELETE FROM `quest_poi` WHERE `QuestID`=11129 AND `Idx1`=3;
DELETE FROM `quest_poi_points` WHERE `QuestID`=11129 AND `Idx1`=3;
INSERT INTO `quest_poi` (`QuestID`,`Idx1`,`ObjectiveIndex`,`QuestObjectiveId`,`MapID`,`WorldMapAreaId`,`Floor`,`Priority`,`Flags`,`VerifiedBuild`) VALUES (11129,3,0,254209,1,9,0,0,3,0);
INSERT INTO `quest_poi_points` (`QuestID`,`BlobIndex`,`Idx1`,`Idx2`,`X`,`Y`,`VerifiedBuild`) VALUES (11129,0,3,0,-2459,-484,0);

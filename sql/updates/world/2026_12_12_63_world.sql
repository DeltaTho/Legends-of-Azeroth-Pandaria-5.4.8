-- Lost Isles (LI-Q2): 25122 Morale Boost map points as TDB 12.1.0 (dossier L5 F12).
-- Sourced: TDB 12.1.0 quest_poi / quest_poi_points 25122: turn-in at 1876,1878; Ace 1763,1809; Izzy 1827,1809; Gobber
-- 1913,1808 (their spawn spots); the other goblins' blob (TDB Idx1 4, ten points). Ours had Gobber's and Ace's points
-- swapped and none for Izzy (poi.md). Kept from mop: MapID 648, WorldMapAreaId 544 and the flag values this table uses.
-- The core keys points by Idx1 (ObjectMgr::LoadQuestPOI); BlobIndex = Idx1 here. Overturned: the L5 draft gave the
-- survivors' objective the points of TDB's ObjectiveIndex-26 blob (Idx1 5), not those of TDB Idx1 4.
DELETE FROM `quest_poi` WHERE `QuestID` = 25122;
DELETE FROM `quest_poi_points` WHERE `QuestID` = 25122;
INSERT INTO `quest_poi` (`QuestID`,`Idx1`,`ObjectiveIndex`,`QuestObjectiveId`,`MapID`,`WorldMapAreaId`,`Floor`,`Priority`,`Flags`,`VerifiedBuild`) VALUES
(25122,0,-1,0,648,544,0,0,7,0),
(25122,1,0,264649,648,544,0,0,1,0),
(25122,2,1,264650,648,544,0,0,1,0),
(25122,3,2,264651,648,544,0,0,1,0),
(25122,4,3,264652,648,544,0,0,1,0);
INSERT INTO `quest_poi_points` (`QuestID`,`BlobIndex`,`Idx1`,`Idx2`,`X`,`Y`,`VerifiedBuild`) VALUES
(25122,0,0,0,1876,1878,0),
(25122,1,1,0,1763,1809,0),
(25122,2,2,0,1827,1809,0),
(25122,3,3,0,1913,1808,0),
(25122,4,4,0,1759,1794,0),(25122,4,4,1,1785,1794,0),(25122,4,4,2,1934,1802,0),(25122,4,4,3,2067,1814,0),(25122,4,4,4,2048,1842,0),
(25122,4,4,5,1772,1989,0),(25122,4,4,6,1763,1981,0),(25122,4,4,7,1756,1963,0),(25122,4,4,8,1754,1948,0),(25122,4,4,9,1755,1803,0);

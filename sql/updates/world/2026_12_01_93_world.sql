-- Stonetalon Mountains (Horde), S6: Thal'darah Grove becomes a crater after the bomb of 26115 To Be Horde...
-- Sourced: the grove "obliterated, leaving a crater" (wiki To Be Horde...; comments 2011-02-25, 2011-05-18); terrain-swap map
-- 731 "Stonetalon Bomb" (Map.dbc, parent map 1). Verified in the extracted 5.4.8 client data (the server's maps /
-- vmaps, internal notes crater.py, extent.py, vm.py): map 731's terrain equals map 1's everywhere in its
-- four tiles except a bowl round Orthus' tree (1578,1560), up to 47 yd deeper, out to ~185 yd; the tree house WMO and the
-- moonwell are not in 731; the Cliffwalker Post dock is unchanged.
-- Ours: when (26115 complete or rewarded: the crater appears with the scene's credit, not at the explosion ~2.5 min earlier),
-- the swap as a map default with a quest condition (as Gilneas 638/655/656 and Hyjal 719 in this table), and hiding the
-- grove's spawns that would hang over the crater for those players (phase 241, a free id of a finished zone). Alliance players
-- never have 26115: Thal'darah Grove stays for them.
-- The worldserver keeps map 1's heights for these players (this core loads no child terrain): a crater player who walks down
-- into it is below the server's ground.

DELETE FROM `terrain_swap_defaults` WHERE `MapId` = 1 AND `TerrainSwapMap` = 731;
INSERT INTO `terrain_swap_defaults` (`MapId`,`TerrainSwapMap`,`Comment`) VALUES
(1,731,'Stonetalon Mountains - Thal''darah Grove crater after To Be Horde...');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 29 AND `SourceEntry` = 731;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(29,0,731,0,0,47,0,26115,66,0,0,0,0,'','Thal''darah Grove crater: To Be Horde... complete or rewarded');

-- The grove's spawns for everyone else: Orthus 42091 and his four dead druids 42101 in the tree house, the 23 Helpless Young
-- Druids 41528 (Alliance 25889) and the moonwell
DELETE FROM `phase_area` WHERE `AreaId` = 406 AND `PhaseId` = 241;
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(406,241,'Stonetalon Mountains - Thal''darah Grove standing (until 26115 is complete)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 26 AND `SourceEntry` = 406 AND `SourceGroup` = 241;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,241,406,0,0,47,0,26115,41,0,0,0,0,'','Thal''darah Grove standing: To Be Horde... not complete');

UPDATE `creature` SET `phaseId` = 241 WHERE `guid` = 273784 AND `id` = 42091;
UPDATE `creature` SET `phaseId` = 241 WHERE `id` = 42101 AND `areaId` = 4944;
UPDATE `creature` SET `phaseId` = 241 WHERE `id` = 41528 AND `areaId` = 4944;
UPDATE `gameobject` SET `phaseId` = 241 WHERE `guid` = 176950 AND `id` = 177280;

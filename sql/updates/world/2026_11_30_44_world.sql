-- Ashenvale: 13967 Thinning the... Herd? (dossier F, F-8).
-- Sourced: one Furbolg Ear from every Foulweald furbolg (comments 2010-11-24 [+4], 2010-11-26 [+20], 2010-12-26 [+5]; also the
-- less grindy value); the 14 Foulweald corpses north of Silverwind Refuge are scenery (comment 2010-12-30 [+17]; both TDBs:
-- 14 x 52161 Foulweald Pathfinder lying dead): mop had turned 13 of them into live furbolgs on the very same points, inside
-- the Horde camp. 12 go back to corpses in place, 239091 (stacked on the existing corpse 302659) goes, one corpse is added
-- for TDB spot 267045; the corpse 302659 lies still. With no live furbolg left among the Silverwind soldiers, IMMUNE_TO_NPC
-- comes off 3745 / 3750 as both TDBs. Result: 14 corpses and 26 live furbolgs, as both TDBs.
UPDATE `creature_loot_template` SET `ChanceOrQuestChance`=-100 WHERE `item`=46741 AND `entry` IN (3743,3745,3750);
DELETE FROM `creature` WHERE `guid`=239091 AND `id`=3745;
UPDATE `creature` SET `id`=52161,`modelid`=0,`MovementType`=0,`wander_distance`=0,`spawntimesecs`=300
 WHERE `guid` IN (239085,239086,239087,239088,239089,239090,239092,239093,239134,239135,239136,239137) AND `id` IN (3743,3750);
UPDATE `creature` SET `MovementType`=0,`wander_distance`=0 WHERE `guid`=302659 AND `id`=52161;
DELETE FROM `creature` WHERE `guid`=3147100;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(3147100,52161,1,331,2359,1,1,0,0,0,0,2217.12,-1351.43,83.0291,0.122173,300,0,0);
UPDATE `creature_template` SET `unit_flags`=`unit_flags`&~512 WHERE `entry` IN (3745,3750);

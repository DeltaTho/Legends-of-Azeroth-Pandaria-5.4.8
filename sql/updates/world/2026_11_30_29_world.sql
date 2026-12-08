-- Ashenvale (Horde) S3: Security! 13871 (dossier C 13871 event brief). Sourced: the assassin is not a standing spawn (in neither TDB:
-- comments describe hint emotes, then she leaps at you; broadcast 34412 34413 34414 34402 34415). The event is run by
-- npc_kargathia_assassin_controller (zone_ashenvale.cpp) on an invisible trigger in Kargathia Keep. OURS: the trigger and its
-- spot, the area (80 yd around the keep plus 35 yd on the north-east hill), hint count and cadence, the 60 s corpse window.
-- the static patrolling assassin, her path and addon
DELETE FROM `waypoint_data` WHERE `id`=311244;
DELETE FROM `creature_addon` WHERE `guid`=311244;
DELETE FROM `creature` WHERE `guid`=311244 AND `id`=34206;
-- the event controller (OLDWorld Trigger, invisible to players; per-spawn ScriptName)
DELETE FROM `creature` WHERE `guid`=3146510;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`unit_flags`,`unit_flags2`,`dynamicflags`,`ScriptName`) VALUES
(3146510,15384,1,331,2637,1,1,0,0,0,0,2432.0,-3535.0,98.4,0,300,0,0,0,0,0,0,0,0,0,'npc_kargathia_assassin_controller');

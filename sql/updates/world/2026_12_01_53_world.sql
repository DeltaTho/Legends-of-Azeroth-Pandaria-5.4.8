-- Stonetalon Mountains (zone 406), scope F: level-85 hub guards that no source places:
-- 51828 Windshear Hold Guardian x5, 51835 Thal'darah Guardian x5, 51837 Farwatcher Guardian x7 (neither TDB; Wowhead MoP
-- Classic knows the entries but has no location for any of them). Their level-35 counterparts 41039/41485/41627 stay.
-- User ruling 2026-11-22: approved; the user checked they are Cataclysm-era entries that neither TDB spawns, imported with
-- the repack DB (068b92329 / cbf188a8b).
-- Guard 272238 (Windshear Hold Guardian) has a creature_addon path_id and 46 waypoint_data rows (id 272238); removed too.
DELETE FROM `waypoint_data` WHERE `id` IN (SELECT `guid` FROM (SELECT `guid` FROM `creature` WHERE `id` IN (51828, 51835, 51837) AND `zoneId` = 406) t);
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM (SELECT `guid` FROM `creature` WHERE `id` IN (51828, 51835, 51837) AND `zoneId` = 406) t);
DELETE FROM `creature` WHERE `id` IN (51828, 51835, 51837) AND `map` = 1 AND `zoneId` = 406;

-- Mulgore (zone 215) doubled creature spawns: 134 same-entry copies standing within 8 yd of a copy that stays.
-- Sourced: doubles.md (stacked-copy scan, 3D 8 yd, coverage guard), dossier D item 1 / decisions.tsv; the two earlier lists
-- (scope C C-F6, scope B B-F10) were merged in (union) and every guid of theirs outside this list was re-tested here:
--   kept as the path walker: 261703 (Tanner), 262083 and 262089 (Venture Co. Workers) have waypoint paths, so the copies near
--   them go instead (listed below); 262172 and 262228 (path walkers of C-F6) stay for the same reason.
--   dropped (no same-entry spawn that stays within 8 yd, nearest 8.2-15.3 yd; with a 3 yd wander these are two mobs):
--   261934 (Wiry Swoop), 262122 (Flatland Prowler), 262260 (Taloned Swoop), 261170 (Venture Co. Worker),
--   261806 (Palemane Skinner), 262134 (Flatland Cougar).
-- Ours: the 8 yd rule (the Northern Barrens play test reported doubles at 2-8 yd).
-- Re-checked 2026-11-30 against mop_world: none of the 134 is in a formation, pool, game event, linked respawn, guid SmartAI,
-- movement override or has waypoint_data; none walks a path (MovementType 2); each keeps a same-entry survivor within 8 yd.
-- Four have path-less creature_addon rows (260576 261469 261789 261869), deleted with them.
DELETE FROM `creature_addon` WHERE `guid` IN (260576,261469,261789,261869);
-- 2620 Prairie Dog: 1
DELETE FROM `creature` WHERE `id`=2620 AND `guid` IN (261789);
-- 2949 Palemane Tanner: 13
DELETE FROM `creature` WHERE `id`=2949 AND `guid` IN (261424,261425,261785,261786,261814,261822,261866,261870,261885,261888,261889,261894,261896);
-- 2950 Palemane Skinner: 4
DELETE FROM `creature` WHERE `id`=2950 AND `guid` IN (261297,261426,261749,261868);
-- 2951 Palemane Poacher: 5
DELETE FROM `creature` WHERE `id`=2951 AND `guid` IN (261303,261869,261873,261887,261897);
-- 2956 Adult Plainstrider: 2
DELETE FROM `creature` WHERE `id`=2956 AND `guid` IN (261857,262063);
-- 2957 Elder Plainstrider: 2
DELETE FROM `creature` WHERE `id`=2957 AND `guid` IN (262232,262246);
-- 2958 Prairie Wolf: 8
DELETE FROM `creature` WHERE `id`=2958 AND `guid` IN (261386,261563,261766,261784,261787,261883,261979,262130);
-- 2959 Prairie Stalker: 6
DELETE FROM `creature` WHERE `id`=2959 AND `guid` IN (261797,261942,261957,262005,262069,262115);
-- 2960 Prairie Wolf Alpha: 19
DELETE FROM `creature` WHERE `id`=2960 AND `guid` IN (262178,262184,262193,262200,262202,262205,262210,262226,262229,262230,262233,262234,262235,262249,262256,262265,262272,262273,262278);
-- 2962 Windfury Harpy: 2
DELETE FROM `creature` WHERE `id`=2962 AND `guid` IN (261910,261919);
-- 2963 Windfury Wind Witch: 1
DELETE FROM `creature` WHERE `id`=2963 AND `guid` IN (261916);
-- 2964 Windfury Sorceress: 3
DELETE FROM `creature` WHERE `id`=2964 AND `guid` IN (262220,262222,262270);
-- 2965 Windfury Matriarch: 3
DELETE FROM `creature` WHERE `id`=2965 AND `guid` IN (262171,262217,262225);
-- 2969 Wiry Swoop: 1
DELETE FROM `creature` WHERE `id`=2969 AND `guid` IN (261273);
-- 2970 Swoop: 7
DELETE FROM `creature` WHERE `id`=2970 AND `guid` IN (260773,261829,261830,261898,261908,261969,261971);
-- 2971 Taloned Swoop: 6
DELETE FROM `creature` WHERE `id`=2971 AND `guid` IN (262170,262199,262204,262206,262231,262266);
-- 2976 Venture Co. Laborer: 7
DELETE FROM `creature` WHERE `id`=2976 AND `guid` IN (261591,261878,261879,262012,262036,262053,262058);
-- 2977 Venture Co. Taskmaster: 3
DELETE FROM `creature` WHERE `id`=2977 AND `guid` IN (261592,261876,262028);
-- 2978 Venture Co. Worker: 14
DELETE FROM `creature` WHERE `id`=2978 AND `guid` IN (260576,261362,261479,261612,261980,262007,262010,262014,262015,262016,262017,262018,262020,262076);
-- 2979 Venture Co. Supervisor: 8
DELETE FROM `creature` WHERE `id`=2979 AND `guid` IN (261166,261203,261987,262047,262048,262070,262072,262107);
-- 3035 Flatland Cougar: 4
DELETE FROM `creature` WHERE `id`=3035 AND `guid` IN (261204,261415,261985,262137);
-- 3232 Bristleback Interloper: 7
DELETE FROM `creature` WHERE `id`=3232 AND `guid` IN (262126,262243,262244,262247,262250,262253,262254);
-- 3566 Flatland Prowler: 5
DELETE FROM `creature` WHERE `id`=3566 AND `guid` IN (261469,262127,262177,262240,262252);
-- 36825 Grimtotem Straggler: 3
DELETE FROM `creature` WHERE `id`=36825 AND `guid` IN (261853,261858,261863);

-- Mulgore: one Mulgore Protector at Camp Sungraze (plan ruling R9; dossier D, D-3 / 3.3 optional part).
--
-- The eleven level-85 Mulgore Protectors 51515 patrolling Bloodhoof Village go in S3's file (2026_12_10_4x); this adds the one
-- the sources show. Its 4.1 anti-gank siblings (51508 Valormok Guard, 51519 Elwynn Guard, 51520, 51521, 51523) have one
-- spawn each.
-- Sourced: Wowhead MoP Classic map pin (49,18) on Mulgore = (-822.75,-466.33), the only pin; neither TDB spawns 51515.
-- z -30.46 is the 5.4.8 terrain there (ground.py, extracted map 1, no vmap surface). The spot is about 35 yd NW of the camp's
-- NPCs (Una Wildmane 32 yd, Eyahn Eagletalon 36 yd); areaId 4835 Camp Sungraze is taken from the nearest spawn tagged with it
-- (a Mouse 17 yd NE), not from the map's area data.
-- Ours: the exact spot (a whole-percent pin is good to about +-27 x +-18 yd), standing idle, the facing, respawn 300 s as
-- mop's old spawns. Template, its addon (aura 18950 stealth detection) and level 85 are mop's, unchanged.
DELETE FROM `creature` WHERE `guid`=3169900;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(3169900,51515,1,215,4835,1,1,0,0,-822.75,-466.33,-30.46,3.9,300,0,0);

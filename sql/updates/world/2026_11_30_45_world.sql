-- Ashenvale: 2 Sharptalon's Claw - one Sharptalon on the sniffed point (both TDBs: one, at 1856.8,-2440.71, respawn 120 s; mop
-- had three); the three Ashenvale hunt beasts respawn at 120 s as both TDBs (comments "1-2 min", "about a minute" for
-- Shadumbra). The patrol the comments mention is in neither TDB (MovementType 0) and is not built (dossier F, F-9).
DELETE FROM `creature` WHERE `guid` IN (238395,238540) AND `id`=12676;
UPDATE `creature` SET `position_x`=1856.8,`position_y`=-2440.71,`position_z`=78.5121,`orientation`=1.9445 WHERE `guid`=238524 AND `id`=12676;
UPDATE `creature` SET `spawntimesecs`=120 WHERE `id` IN (12676,12677,12678);

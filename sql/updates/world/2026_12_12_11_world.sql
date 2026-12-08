-- The Lost Isles, 24958 Volcanoth!: he stays dead for the player who killed him. L4 G1 + G2, plan R2.
-- 233411 had mask 24576 (182+183) and respawns in 60 s: a minute after the kill he stood alive and hostile again beside the
-- bomber for players waiting to hand in (the kill flips them to 183). Both TDBs: 393433 alive in phase 182, and 394118 in
-- phase 183 on the same spot with auras 65734 + 29266 (smoking, Permanent Feign Death) = the corpse.
-- What the player sees: Volcanoth alive in 182; the moment he dies (24958 complete -> 183) his smoking body lies there for
-- good, not selectable for attack, while Sassy's bomber waits.
-- Sourced: both spawns, the corpse auras, respawn 120 s (TDB 12.1.0 / 4.4.2). Ours: IMMUNE_TO_PC | IMMUNE_TO_NPC on the corpse
-- spawn (768 on top of the template's 32772) so that the feigned-dead copy can never be pulled.
-- Guid 3152600 is the one plan R2 and dossier L4 name for the corpse (L4's range), so that L4-draft.sql's own G2 block, if
-- LI-Q2 also ships it, rewrites the same row.
-- Idempotent: absolute UPDATE by guid AND id; DELETE + INSERT on the fixed guid.

UPDATE `creature` SET `phaseMask` = 8192 WHERE `guid` = 233411 AND `id` = 38855;
DELETE FROM `creature_addon` WHERE `guid` = 3152600;
DELETE FROM `creature` WHERE `guid` = 3152600;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`unit_flags`) VALUES
  (3152600,38855,648,4720,4911,1,16384,0,1216.54,1148.7,117.963,0.349066,120,0,0,33540); -- TDB 1210 394118
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`StandState`,`AnimTier`,`VisFlags`,`SheathState`,`PvPFlags`,`emote`,`auras`) VALUES
  (3152600,0,0,0,0,0,1,0,0,'65734 29266');

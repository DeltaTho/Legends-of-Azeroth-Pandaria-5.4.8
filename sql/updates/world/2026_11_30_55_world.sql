-- Ashenvale (Horde), S6: template flags against both TDBs (dossier G P4, draft G_05; Northern Barrens hand-off for 33569).
-- Sourced (both TDBs): Elder Ashenvale Bear 3810 unit_flags 0 (mop STUNNED|0x10|0x20000000: all 83 bears stood frozen);
--   Warsong Vanguard 34366 unit_flags 0 (mop 0x20000000); Ashenvale Assailant 33569 unit_flags IMMUNE_TO_PC (256).
-- 33569: the Northern Barrens 13653 ride (zone_northern_barrens_morshan.cpp) uses free, alive, out-of-combat static Assailants
--   only as Talk() speakers; IMMUNE_TO_PC keeps them free to talk (no player can pull them into combat). 33394 Ashenvale
--   Ambusher is unit_flags 0 in both TDBs: not changed.
-- Elder Ashenvale Bear 3810 (83 spawns, all in zone 331): unit_flags 0x20040010 = STUNNED | 0x10 | 0x20000000 - every
-- bear in the zone stands stunned. Both TDBs: 0. No spawn of it carries a corpse aura or own unit_flags (checked).
UPDATE `creature_template` SET `unit_flags`=0 WHERE `entry`=3810 AND `unit_flags`=537133072;
-- Warsong Vanguard 34366 (69, zone 331 only): 0x20000000 that neither TDB has.
UPDATE `creature_template` SET `unit_flags`=0 WHERE `entry`=34366 AND `unit_flags`=536870912;
UPDATE `creature_template` SET `unit_flags`=`unit_flags`|256 WHERE `entry`=33569;

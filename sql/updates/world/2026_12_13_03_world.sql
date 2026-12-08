-- Lost Isles: a used naga banner is back after 120 s, as both TDBs (walk LW4 minor; softens 2026_12_12_42).
--
-- Since 2026_12_12_42 (ours, against both TDBs) a used Naga Banner 202133 despawns for its respawn time, for every player. mop
-- had 300 s; both TDBs spawn their banners with 120 s. Sourced: TDB 12.1.0 / 4.4.2 gameobject spawntimesecs 120.
UPDATE `gameobject` SET `spawntimesecs` = 120 WHERE `id` = 202133 AND `map` = 648;

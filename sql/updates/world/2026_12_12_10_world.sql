-- The Lost Isles, 14236 Weed Whacker (100 plants) and 14238 Infrared = Infradead (10 assassins): respawn 300 s -> 120 s.
-- L2 hand-off H4 to LS (dossier LS 8 row 11). Both TDBs spawn Poison Spitter 35896, Freezya 35897 and SI:7 Assassin 36092 with
-- 120 s; Wowhead: "100 plant kills goes by pretty fast". mop has fewer plants than retail on the same spots (247 + 113 after
-- 2026_12_12_09 against 491 TDB rows), so the faster respawn is also the less grindy value.
-- Sourced: TDB 12.1.0 / 4.4.2 spawntimesecs. Idempotent: absolute, guarded by the old value.

UPDATE `creature` SET `spawntimesecs` = 120 WHERE `map` = 648 AND `zoneId` = 4720 AND `id` IN (35896,35897,36092) AND `spawntimesecs` = 300;

-- Azshara: Foreman Fisk and Horzak Zignibble are Bilgewater Cartel. Section A1, dossier A3 (14197 claim 3).
-- Sourced: both TDBs faction 2159 (Bilgewater Cartel: friendly to Horde, hostile to Alliance) for 35085 and 35091, as
-- for Grabbit 35086 (2026_12_14_25). mop had 35, friendly to everyone. Horde players see no change; the nearest
-- hostile NPC of faction 84 is 344 yd from the camp. Custer Clubnik 35088 is section A2's.
-- Idempotent: absolute UPDATE.
UPDATE `creature_template` SET `faction` = 2159 WHERE `entry` IN (35085, 35091);

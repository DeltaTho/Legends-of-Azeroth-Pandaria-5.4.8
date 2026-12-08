-- Azshara: 14118 Venison for the Troops, a stag drops one or two Slabs of Venison. Section A1, dossier A1 (14118 claim 2).
-- Sourced: Wowhead MoP Classic npc 35096 loot (16952 drops in 49581 kills, stack sizes 1: 52.4 %, 2: 47.6 %); both TDBs
-- MinCount 1 MaxCount 2. The quest-only chance stays as it is (-57.5479): no source gives a quest holder's rate, and
-- TDB's 90 is not a sniffed value. About 18 stags for the 15 slabs instead of about 26.
-- Idempotent: absolute UPDATE.
UPDATE `creature_loot_template` SET `maxcount` = 2 WHERE `entry` = 35096 AND `item` = 47038;

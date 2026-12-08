-- The Lost Isles, 14473 It's Our Problem Now: Teraptor Hatchlings 36740 only in the crash-site phases. Coverage audit (walk LW1-M3).
-- All 27 had mask 65535 (every phase 170-184). TDB 12.1.0: 24 rows in phase 170 and 2 in 171, none later.
-- What the player sees: hatchlings on the crash-site beach while 14473 can be done; two remain after Back to Aggra (171);
-- none from the cliffs on.
-- Sourced: TDB phases; the two 171 rows are the mop rows nearest the TDB's two 171 spots (4.0 and 7.1 yd).
-- Idempotent: absolute, guarded by the old or the new mask.

UPDATE `creature` SET `phaseMask` = 2 WHERE `map` = 648 AND `id` = 36740 AND `guid` NOT IN (231661, 231772) AND `phaseMask` IN (65535, 2);
UPDATE `creature` SET `phaseMask` = 6 WHERE `id` = 36740 AND `guid` IN (231661, 231772) AND `phaseMask` IN (65535, 6);

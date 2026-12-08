-- Feed of Evil 14461: a torched trough burns with the sniffed flame patch for 35 s.
--
-- Sourced: TDB 4.4.2 and TDB 12.1.0 smart_scripts 36727/37155/37156 id 1: on Throw Torch hit the trough casts 42345 "Cosmetic -
-- Flame Patch" (35 s, DBC duration 125). Mop casts 71597 "Low Poly Fire (with Sound)" (10 s). The trough markers stand still
-- since 2026_12_09_07, so the fire stays on the trough.
UPDATE `smart_scripts` SET `action_param1` = 42345 WHERE `entryorguid` IN (36727, 37155, 37156) AND `source_type` = 0 AND `id` = 1 AND `action_type` = 11;

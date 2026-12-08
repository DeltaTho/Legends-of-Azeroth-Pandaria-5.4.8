-- The Lost Isles: ten Jungle Panthers 40064 that 2026_12_12_02 showed in all seven phases 179-185 (mask 130048). Review round 1, W1.
-- Rule [RW] of that file is "every TDB phase of the entry within 30 yd"; these ten have NO TDB panther within 30 yd, so they
-- fell through to the entry's phases together - LP's rule R2b, which that file's header and commit message wrongly say is
-- not applied to any row. Corrected here the way the file treats every other entry:
--   * a TDB 12.1.0 panther within 60 yd (33-52 yd): the PhaseId of that nearest spot only (rule R2, sourced, loose);
--   * none within 60 yd (64-79 yd): a stray, deleted (as the unsourced copies in 2026_12_12_16).
-- What the player sees: no panthers on unsourced spots in the victory phase 185 (ten of the twenty there were these); seven
-- of them remain in the one phase their nearest retail panther has.
-- Also for the record (no SQL): GO 203266 guid 217205 in 2026_12_12_02 is labelled [R2b]; it is right by entry (all nine TDB
-- 203266 rows are phase 185). The seven fireworks / launchers of 2026_12_12_03 with no same-entry TDB row within 60 yd
-- (217166 217181 217187 217197 217210 217220 217234) are KEPT in 185: every TDB row of 202664 / 203266-203277 is phase 185
-- and they stand among the others on Gallywix's platform, so only the phase was wrong, not the spot's purpose.
-- Idempotent: absolute UPDATEs guarded by the old or the new mask; DELETE names guid AND id.

UPDATE `creature` SET `phaseMask` = 1024 WHERE `id` = 40064 AND `guid` IN (232646,233075,234602,235263) AND `phaseMask` IN (130048, 1024); -- nearest TDB panther 38.6 / 42.0 / 51.9 / 35.5 yd, phase 179
UPDATE `creature` SET `phaseMask` = 8192 WHERE `id` = 40064 AND `guid` = 234668 AND `phaseMask` IN (130048, 8192); -- 36.2 yd, phase 182
UPDATE `creature` SET `phaseMask` = 16384 WHERE `id` = 40064 AND `guid` = 235333 AND `phaseMask` IN (130048, 16384); -- 47.5 yd, phase 183
UPDATE `creature` SET `phaseMask` = 32768 WHERE `id` = 40064 AND `guid` = 235342 AND `phaseMask` IN (130048, 32768); -- 33.2 yd, phase 184
-- strays: nearest TDB panther 64.4 / 79.0 / 75.9 yd
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 40064 AND `guid` IN (232936,234643,235347));
DELETE FROM `waypoint_data` WHERE `id` IN (232936,234643,235347) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 40064 AND `guid` IN (232936,234643,235347);

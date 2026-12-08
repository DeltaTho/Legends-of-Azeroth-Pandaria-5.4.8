-- Azshara, 14422 Raptor Raptor Rocket: opening a Specimen Cage gives the baby raptor.
--
-- Smoke test 2026-12-07: six cages opened, each Experimental Raptor 36509 left, but no Babysitting Raptors 69704 and no
-- Nine's Baby Raptor 36984: 0/5 and the quest could not be done. Not the headless click: the first use opened the cage
-- and ran go_azshara_specimen_cage (the raptor was released). The chain broke one step later, on line of sight.
--   The raptor stands in the middle of its cage and casts 69707 Unleash the Raptor on the opener. The cage (display 676,
--   G_Cage.m2, scale 0.6) has a collision model that is a closed box, 0.93 yd to each side and 1.61 yd high
--   (vmaps\G_Cage.m2.vmo: 8 vertices, 12 triangles), and a goober's collision is always on (GameObject::UpdateCollision).
--   The raptor's line starts inside the box (collision height 0.41 yd, combat reach 0.3) and ends outside it, so
--   Spell::CheckCast refused the cast (triggered: SPELL_FAILED_DONT_REPORT, nothing shown).
--   69704, which the opener then casts, puts the baby on the raptor's spot: a destination inside the same box, tested
--   from the opener's own height (blocked for the short races, clear for the tall ones).
-- Every other spell of the chain is exempt from line of sight in the DBC (AttributesEx2 0x4: 68796, 68801, 68822, 68823,
-- 68836, 46598); these two are not. Sourced: the chain itself (DBC, header of zone_azshara_b5.cpp). Ours: the exemption,
-- by the disables table as for other quest spells (flags 64 = SPELL_DISABLE_LOS: only the line-of-sight test is
-- skipped, the spells are not disabled).
DELETE FROM `disables` WHERE `sourceType` = 0 AND `entry` IN (69707, 69704);
INSERT INTO `disables` (`sourceType`, `entry`, `flags`, `params_0`, `params_1`, `comment`) VALUES
(0, 69707, 64, '', '', 'Ignore LOS - Unleash the Raptor (14422): cast from inside a Specimen Cage'),
(0, 69704, 64, '', '', 'Ignore LOS - Babysitting Raptors (14422): the baby appears inside a Specimen Cage');

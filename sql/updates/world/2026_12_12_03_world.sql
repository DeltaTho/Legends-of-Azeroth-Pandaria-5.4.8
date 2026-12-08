-- The Lost Isles: spawns shown in the wrong quest phases (not mask 1: a wrong sum of phases). LI-P / dossier LP 3.2 + 4.3
-- (LP-narrow-draft.sql), the fireworks of LP-state-draft.sql, and the hand-offs L3 H2 (The Hammer) and L5 H-LP3 (Scout Brax).
-- Every spawn below stands on a TDB 12.1.0 spot of the same entry (<= 2 yd, re-checked); the new mask is the PhaseId of that
-- spot (sourced) except where the line says "kept" (ours: a quest still needs the NPC there in that phase).
-- Bits: 2=170 4=171 8=172 1024=179 2048=180 4096=181 8192=182 16384=183 32768=184 65536=185.
-- Idempotent: every UPDATE is absolute and guarded by the old or the new mask.

-- Geargrinder Gizmo: 232918 stands on the phase-182 spot (Hobart's place once Hobart is up the volcano) but was also shown in 180,
-- on top of Hobart 232716; his phase-180 spot (902.1 2338.2) is 1.5 yd from the phase-181 copy 232809.
UPDATE `creature` SET `phaseMask` = 8192 WHERE `guid` = 232918 AND `id` = 36600 AND `phaseMask` = 10240;
UPDATE `creature` SET `phaseMask` = 6144 WHERE `guid` = 232809 AND `id` = 36600 AND `phaseMask` = 4096;
-- Doc Zapnozzle: town copy 232709 was also shown in 182, where he is at the volcano camp (234423).
UPDATE `creature` SET `phaseMask` = 2048 WHERE `guid` = 232709 AND `id` = 36615 AND `phaseMask` = 10240;
-- Brett "Coins" McQuid: 232607 is the phase-180 spot beside Megs (naga coast), 232786 the phase-182 spot in town where Sally
-- (232710, mask 1 -> 180+181 in LP-masks-draft) stands in 180/181. Both were 180+181+182: two Bretts, and Brett inside Sally.
UPDATE `creature` SET `phaseMask` = 6144 WHERE `guid` = 232607 AND `id` = 38381 AND `phaseMask` = 14336; -- 181 kept (ours): Naga Hide 24859 can still be handed in after 24868
UPDATE `creature` SET `phaseMask` = 8192 WHERE `guid` = 232786 AND `id` = 38381 AND `phaseMask` = 14336;
-- Izzy 232620 (Oomlot Village) stays 181+182 although she is also at the volcano camp in 182 (234422, 1 km away): 24925 Free the
-- Captives is still handed in to her after 24929 has switched the phase, and she offers 24937. Not changed.
-- Gobber: town copy 232713 was also shown in 182, where he is at the volcano (234416). 181 kept on this copy (TDB's 181 spot is 18 yd off).
UPDATE `creature` SET `phaseMask` = 6144 WHERE `guid` = 232713 AND `id` = 38746 AND `phaseMask` = 14336;
-- KTC Train-a-Tron Deluxe: the copies at the three later camps had the town's mask (180+181+182): seen at the wrong sites early,
-- missing at their own camp. TDB: 1805 1986 = 183, 2042 2588 = 184, 2388 2448 = 185.
UPDATE `creature` SET `phaseMask` = 16384 WHERE `guid` = 375822 AND `id` = 45286 AND `phaseMask` = 14336;
UPDATE `creature` SET `phaseMask` = 32768 WHERE `guid` = 375914 AND `id` = 45286 AND `phaseMask` = 14336;
UPDATE `creature` SET `phaseMask` = 65536 WHERE `guid` = 375898 AND `id` = 45286 AND `phaseMask` = 14336;
-- Spirit Healer 6491 (retail: default phase 169, every state): 65535 misses 185 and the mask-1 fallback.
UPDATE `creature` SET `phaseMask` = 4294967295 WHERE `id` = 6491 AND `map` = 648 AND `zoneId` = 4720 AND `phaseMask` = 65535;
-- "Falling Rocks - Phase 8 9 10" (GO 202546): the name gives its phases (183+184+185); it was in every phase but 185.
UPDATE `gameobject` SET `phaseMask` = 114688 WHERE `id` = 202546 AND `map` = 648 AND `phaseMask` = 65535;

-- The victory fireworks 203266-203277 and the Firework Launchers 202664 (retail PhaseId 185 only, both TDBs; 203266 "G_Firework01Red
-- - Quest Phase 10") stood on Gallywix's platform in every phase BUT 185 (mask 65535). 82 objects.
UPDATE `gameobject` SET `phaseMask` = 65536 WHERE `map` = 648 AND `phaseMask` = 65535 AND `id` IN (202664,203266,203267,203268,203269,203270,203271,203272,203273,203274,203275,203276,203277);
-- L3 H2: The Hammer 36682 (the shark of 24817 Mechashark X-Steam) swam the strait in every phase to the end (65535). Both TDBs:
-- phases 170, 171, 179 and 180 only; Wowhead comment 2013-12-20: he is gone once the quest is done. 172 is not filled in: the
-- player is on the cliffs and the Alliance ship then.
UPDATE `creature` SET `phaseMask` = 3078 WHERE `guid` = 232634 AND `id` = 36682 AND `phaseMask` IN (65535, 3078);
-- L5 H-LP3: Scout Brax 39067 had two spawns in 183: 234427 at the Warchief's Lookout (kept 183: 25023 ends and 25024 / 25058
-- start there) and 375863 on Gallywix's platform, which is exactly the TDB's phase-185 spot (395035): the victory cast.
UPDATE `creature` SET `phaseMask` = 65536 WHERE `guid` = 375863 AND `id` = 39067 AND `phaseMask` IN (16384, 65536);

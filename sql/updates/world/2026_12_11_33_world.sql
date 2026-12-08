-- Kezan phasing KP-4 / KP-5 / KP-14: citizens cower from chapter 5, dead trolls only after the heist, one patroller per chapter.
--
-- KP-4. Kezan Citizens 35063/35075 switched to the cowering layer (aura 78087; ours mask 252 = 380 on) at 380 here and at
-- 382 in retail: retail 380/381 citizens have no aura, retail 382 partygoers cower and the "Phase 5 6 7" fires start at 382.
-- Normal layer 3 -> 15 (378..381), cowering layer 252 -> 240 (382..384). 382 for citizens is inferred (retail town creatures
-- unsniffed in 382). The 90636-invisible copies keep their invisibility, only the mask widens.
-- KP-5. Rebellious Troll 35294 corpse-posed copies (aura 29266) stand on living ones in 383. Retail: alive in 383, dead
-- in 384 at the same spots. The six dead copies -> 192 (384 and the 447 span after it). KB sets their unit_flags (other column).
-- KP-14. Villa Mook 35609 path walkers 230325 / 230512 (4-point paths) stood in chapter 1, where retail uses 35623 and has no
-- 35609; retail 383 has a patroller by the pool (TDB 253250). -> 32.
-- Ours: 382 start for citizens (see KP-4).
UPDATE `creature` SET `phaseMask`=15  WHERE `map`=648 AND `zoneId`=4737 AND `id` IN (35063,35075) AND `phaseMask`=3;
UPDATE `creature` SET `phaseMask`=240 WHERE `map`=648 AND `zoneId`=4737 AND `id` IN (35063,35075) AND `phaseMask`=252;
UPDATE `creature` SET `phaseMask`=192 WHERE `id`=35294 AND `guid` IN (230538,230539,230636,230637,230663,230664);
UPDATE `creature` SET `phaseMask`=32 WHERE `guid` IN (230325,230512) AND `id`=35609 AND `phaseMask`=1;

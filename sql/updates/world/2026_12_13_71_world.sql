-- The Lost Isles: Wild Cluckers 38111 at the retail layout. Coverage audit list 6.
-- mop: 140 cluckers, each in 179+180+181+182 (140 per phase), 11 pairs / triples on one point (0.1-0.6 yd). TDB 12.1.0: 129
-- rows on 114 spots: 28 / 46 / 32 / 27 in 179 / 180 / 181 / 182.
-- What the player sees (24671 Cluster Cluck, 10 cluckers, phase 180): 46 cluckers around the town instead of 140, wandering
-- 10 yd as in the sniff, respawn 120 s instead of 300 s. Guids 3153276-3153308.
-- Method (as 2026_12_12_05..07): TDB 12.1.0 rows clustered into spots (<= 3 yd, phases ORed); the mop row nearest each spot
-- (<= 8 yd, one each) is kept and takes the spot's phases, movement and 120 s respawn; spots without a row are inserted;
-- the other rows go. A spot sniffed in two eras is also shown in the eras between (ours, as rule RW of 2026_12_12_02).
-- Sourced: TDB 12.1.0 positions, phases, movement, respawn. Ours: the 8 yd match and the gap fill.
-- Idempotent: DELETE / UPDATE name guid AND id; inserts are DELETE + INSERT on fixed guids of the LI-P range.

-- ===== 38111 Wild Clucker: mop 140 -> kept 81 + inserted 33 = 114 (TDB 12.1.0: 129 rows, 114 spots); deleted 59
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 38111 AND `guid` IN (232666,232667,232670,232673,232674,232678,232692,232693,232694,232697,232766,232768,232775,232778,232779,232780,232781,232795,232797,232837,232841,232843,232844,232846,232848,232859,232863,232865,233108,233139,233140,233141,233158,233159,233161,233183,233184,233215,233303,233390,233391,233393,233397,233422,233424,233431,234443,234444,234451,234478,234479,234482,234483,234484,234498,234499,234502,234503,234710));
DELETE FROM `waypoint_data` WHERE `id` IN (232666,232667,232670,232673,232674,232678,232692,232693,232694,232697,232766,232768,232775,232778,232779,232780,232781,232795,232797,232837,232841,232843,232844,232846,232848,232859,232863,232865,233108,233139,233140,233141,233158,233159,233161,233183,233184,233215,233303,233390,233391,233393,233397,233422,233424,233431,234443,234444,234451,234478,234479,234482,234483,234484,234498,234499,234502,234503,234710) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 38111 AND `guid` IN (232666,232667,232670,232673,232674,232678,232692,232693,232694,232697,232766,232768,232775,232778,232779,232780,232781,232795,232797,232837,232841,232843,232844,232846,232848,232859,232863,232865,233108,233139,233140,233141,233158,233159,233161,233183,233184,233215,233303,233390,233391,233393,233397,233422,233424,233431,234443,234444,234451,234478,234479,234482,234483,234484,234498,234499,234502,234503,234710);
UPDATE `creature` SET `phaseMask` = 12288, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232663 AND `id` = 38111; -- = TDB 393027 (2.0 yd), phase 181+182
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232664 AND `id` = 38111; -- = TDB 392658 (1.2 yd), phase 180
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232665 AND `id` = 38111; -- = TDB 391500 (1.6 yd), phase 179
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232668 AND `id` = 38111; -- = TDB 392569 (1.3 yd), phase 180
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232669 AND `id` = 38111; -- = TDB 391487 (0.8 yd), phase 179
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232671 AND `id` = 38111; -- = TDB 391494 (1.6 yd), phase 179
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232672 AND `id` = 38111; -- = TDB 392279 (2.5 yd), phase 180
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232675 AND `id` = 38111; -- = TDB 392328 (1.3 yd), phase 180
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232676 AND `id` = 38111; -- = TDB 392645 (2.7 yd), phase 180
UPDATE `creature` SET `phaseMask` = 4096, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 232677 AND `id` = 38111; -- = TDB 393128 (2.6 yd), phase 181
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232679 AND `id` = 38111; -- = TDB 391505 (5.4 yd), phase 179
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232695 AND `id` = 38111; -- = TDB 392291 (6.8 yd), phase 180
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 232696 AND `id` = 38111; -- = TDB 392331 (7.3 yd), phase 180
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232698 AND `id` = 38111; -- = TDB 391511 (1.7 yd), phase 179
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232699 AND `id` = 38111; -- = TDB 391481 (5.6 yd), phase 179
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 232700 AND `id` = 38111; -- = TDB 393658 (1.6 yd), phase 182
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 232701 AND `id` = 38111; -- = TDB 392321 (4.2 yd), phase 180
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 232767 AND `id` = 38111; -- = TDB 392301 (7.2 yd), phase 180
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232769 AND `id` = 38111; -- = TDB 392317 (1.2 yd), phase 180
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232770 AND `id` = 38111; -- = TDB 392668 (1.4 yd), phase 180
UPDATE `creature` SET `phaseMask` = 12288, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232771 AND `id` = 38111; -- = TDB 392961 (1.4 yd), phase 181+182
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 232772 AND `id` = 38111; -- = TDB 393657 (3.7 yd), phase 182
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 232773 AND `id` = 38111; -- = TDB 392272 (3.3 yd), phase 179
UPDATE `creature` SET `phaseMask` = 4096, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232774 AND `id` = 38111; -- = TDB 392985 (6.7 yd), phase 181
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232776 AND `id` = 38111; -- = TDB 392334 (6.3 yd), phase 180
UPDATE `creature` SET `phaseMask` = 4096, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232792 AND `id` = 38111; -- = TDB 392980 (4.7 yd), phase 181
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232793 AND `id` = 38111; -- = TDB 391495 (6.5 yd), phase 179
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232794 AND `id` = 38111; -- = TDB 393564 (3.7 yd), phase 182
UPDATE `creature` SET `phaseMask` = 14336, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232796 AND `id` = 38111; -- = TDB 392318 (5.9 yd), phase 180+181+182
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 232798 AND `id` = 38111; -- = TDB 392270 (2.3 yd), phase 179
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232800 AND `id` = 38111; -- = TDB 391484 (5.2 yd), phase 179
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232801 AND `id` = 38111; -- = TDB 391507 (2.6 yd), phase 179
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232836 AND `id` = 38111; -- = TDB 393521 (5.2 yd), phase 182
UPDATE `creature` SET `phaseMask` = 14336, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232838 AND `id` = 38111; -- = TDB 392643 (3.9 yd), phase 180+181+182
UPDATE `creature` SET `phaseMask` = 3072, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232839 AND `id` = 38111; -- = TDB 391512 (3.3 yd), phase 179+180
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232840 AND `id` = 38111; -- = TDB 392641 (3.1 yd), phase 180
UPDATE `creature` SET `phaseMask` = 6144, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232842 AND `id` = 38111; -- = TDB 392283 (7.1 yd), phase 180+181
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232845 AND `id` = 38111; -- = TDB 392651 (4.2 yd), phase 180
UPDATE `creature` SET `phaseMask` = 7168, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232847 AND `id` = 38111; -- = TDB 391485 (5.7 yd), phase 179+180+181
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232849 AND `id` = 38111; -- = TDB 391492 (2.0 yd), phase 179
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 232850 AND `id` = 38111; -- = TDB 393654 (2.9 yd), phase 182
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232858 AND `id` = 38111; -- = TDB 393511 (3.4 yd), phase 182
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232861 AND `id` = 38111; -- = TDB 391508 (2.1 yd), phase 179
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232862 AND `id` = 38111; -- = TDB 392344 (5.4 yd), phase 180
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232864 AND `id` = 38111; -- = TDB 392280 (5.5 yd), phase 180
UPDATE `creature` SET `phaseMask` = 4096, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 232866 AND `id` = 38111; -- = TDB 393097 (0.8 yd), phase 181
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233182 AND `id` = 38111; -- = TDB 393582 (3.9 yd), phase 182
UPDATE `creature` SET `phaseMask` = 4096, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233188 AND `id` = 38111; -- = TDB 393129 (5.1 yd), phase 181
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233219 AND `id` = 38111; -- = TDB 392326 (0.9 yd), phase 180
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233300 AND `id` = 38111; -- = TDB 393523 (4.0 yd), phase 182
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233301 AND `id` = 38111; -- = TDB 391499 (1.9 yd), phase 179
UPDATE `creature` SET `phaseMask` = 4096, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233302 AND `id` = 38111; -- = TDB 393104 (2.5 yd), phase 181
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233304 AND `id` = 38111; -- = TDB 391504 (6.6 yd), phase 179
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233308 AND `id` = 38111; -- = TDB 391490 (2.0 yd), phase 179
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233388 AND `id` = 38111; -- = TDB 393524 (4.2 yd), phase 182
UPDATE `creature` SET `phaseMask` = 14336, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233389 AND `id` = 38111; -- = TDB 392324 (7.2 yd), phase 180+181+182
UPDATE `creature` SET `phaseMask` = 12288, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233392 AND `id` = 38111; -- = TDB 393124 (1.7 yd), phase 181+182
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233395 AND `id` = 38111; -- = TDB 392657 (3.7 yd), phase 180
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233396 AND `id` = 38111; -- = TDB 392299 (5.2 yd), phase 180
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233398 AND `id` = 38111; -- = TDB 392563 (0.0 yd), phase 180
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233420 AND `id` = 38111; -- = TDB 391491 (5.8 yd), phase 179
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233425 AND `id` = 38111; -- = TDB 392644 (4.1 yd), phase 180
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233426 AND `id` = 38111; -- = TDB 392320 (1.3 yd), phase 180
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233427 AND `id` = 38111; -- = TDB 392273 (2.6 yd), phase 179
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233428 AND `id` = 38111; -- = TDB 391524 (6.7 yd), phase 179
UPDATE `creature` SET `phaseMask` = 6144, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233430 AND `id` = 38111; -- = TDB 392340 (1.9 yd), phase 180+181
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233432 AND `id` = 38111; -- = TDB 392271 (3.6 yd), phase 179
UPDATE `creature` SET `phaseMask` = 14336, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234445 AND `id` = 38111; -- = TDB 392659 (1.5 yd), phase 180+181+182
UPDATE `creature` SET `phaseMask` = 4096, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234446 AND `id` = 38111; -- = TDB 393112 (7.2 yd), phase 181
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234447 AND `id` = 38111; -- = TDB 392315 (1.0 yd), phase 180
UPDATE `creature` SET `phaseMask` = 4096, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234448 AND `id` = 38111; -- = TDB 393021 (6.6 yd), phase 181
UPDATE `creature` SET `phaseMask` = 12288, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234449 AND `id` = 38111; -- = TDB 393133 (2.2 yd), phase 181+182
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234450 AND `id` = 38111; -- = TDB 392335 (4.8 yd), phase 180
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234477 AND `id` = 38111; -- = TDB 391510 (5.2 yd), phase 179
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234480 AND `id` = 38111; -- = TDB 391501 (6.2 yd), phase 179
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234481 AND `id` = 38111; -- = TDB 392566 (2.1 yd), phase 180
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234485 AND `id` = 38111; -- = TDB 392330 (1.9 yd), phase 180
UPDATE `creature` SET `phaseMask` = 4096, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234500 AND `id` = 38111; -- = TDB 393132 (5.2 yd), phase 181
UPDATE `creature` SET `phaseMask` = 4096, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234501 AND `id` = 38111; -- = TDB 393103 (4.8 yd), phase 181
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234747 AND `id` = 38111; -- = TDB 393536 (7.0 yd), phase 182
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234748 AND `id` = 38111; -- = TDB 392640 (2.5 yd), phase 180
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 3153276 AND 3153308;
DELETE FROM `creature` WHERE `guid` BETWEEN 3153276 AND 3153308;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
  (3153276,38111,648,4720,4816,1,1024,0,957.876,2367.91,4.87726,0.279105,120,10,1), -- TDB 1210 391483, phase 179
  (3153277,38111,648,4720,4816,1,1024,0,876.655,2366.69,4.66319,1.75248,120,10,1), -- TDB 1210 391488, phase 179
  (3153278,38111,648,4720,4816,1,1024,0,881.981,2345.61,6.35525,0.615991,120,10,1), -- TDB 1210 391493, phase 179
  (3153279,38111,648,4720,4874,1,1024,0,1034.38,2332.27,2.53957,2.73594,120,0,0), -- TDB 1210 392269, phase 179
  (3153280,38111,648,4720,4870,1,2048,0,935.091,2280.97,12.9774,1.09492,120,0,0), -- TDB 1210 392284, phase 180
  (3153281,38111,648,4720,4870,1,2048,0,906.463,2253.43,18.6682,5.17516,120,10,1), -- TDB 1210 392305, phase 180
  (3153282,38111,648,4720,4870,1,2048,0,905.192,2236.45,25.1509,2.18616,120,10,1), -- TDB 1210 392319, phase 180
  (3153283,38111,648,4720,4870,1,2048,0,979.328,2346.83,5.30069,1.77832,120,10,1), -- TDB 1210 392322, phase 180
  (3153284,38111,648,4720,4870,1,6144,0,972.75,2295.58,8.90739,2.40704,120,10,1), -- TDB 1210 392327, phase 180+181
  (3153285,38111,648,4720,4871,1,6144,0,1026.32,2334.16,2.77108,5.8026,120,10,1), -- TDB 1210 392338, phase 180+181
  (3153286,38111,648,4720,4871,1,2048,0,1013.08,2264.74,11.1351,6.20791,120,10,1), -- TDB 1210 392341, phase 180
  (3153287,38111,648,4720,4871,1,2048,0,1013.41,2241.44,12.5049,0.618887,120,10,1), -- TDB 1210 392343, phase 180
  (3153288,38111,648,4720,4871,1,2048,0,956.326,2347.31,6.12092,4.02193,120,10,1), -- TDB 1210 392564, phase 180
  (3153289,38111,648,4720,4871,1,2048,0,870.59,2266.25,17.5449,3.47663,120,10,1), -- TDB 1210 392565, phase 180
  (3153290,38111,648,4720,4871,1,2048,0,937.014,2288.04,11.942,0,120,10,1), -- TDB 1210 392568, phase 180
  (3153291,38111,648,4720,4873,1,4096,0,914.596,2250.16,19.3593,6.20516,120,10,1), -- TDB 1210 392947, phase 181
  (3153292,38111,648,4720,4873,1,4096,0,915.814,2243.64,21.2505,1.4278,120,10,1), -- TDB 1210 392951, phase 181
  (3153293,38111,648,4720,4873,1,4096,0,872.637,2249.73,20.6292,5.14023,120,10,1), -- TDB 1210 392969, phase 181
  (3153294,38111,648,4720,4873,1,4096,0,932.075,2292.67,10.6054,0.589357,120,10,1), -- TDB 1210 392983, phase 181
  (3153295,38111,648,4720,4871,1,4096,0,1016.33,2254.52,12.0344,5.31324,120,10,1), -- TDB 1210 393125, phase 181
  (3153296,38111,648,4720,4871,1,4096,0,870.787,2375.05,2.45847,1.58222,120,0,0), -- TDB 1210 393126, phase 181
  (3153297,38111,648,4720,4871,1,4096,0,1018.39,2244.75,12.2931,0.251974,120,10,1), -- TDB 1210 393134, phase 181
  (3153298,38111,648,4720,4871,1,4096,0,1025.48,2295.6,8.97964,4.79448,120,10,1), -- TDB 1210 393135, phase 181
  (3153299,38111,648,4720,4871,1,4096,0,851.265,2380.88,2.14397,5.17385,120,0,0), -- TDB 1210 393143, phase 181
  (3153300,38111,648,4720,4873,1,8192,0,914.516,2268.43,15.5468,2.16232,120,10,1), -- TDB 1210 393520, phase 182
  (3153301,38111,648,4720,4873,1,8192,0,992.269,2264.99,12.0432,4.16125,120,10,1), -- TDB 1210 393528, phase 182
  (3153302,38111,648,4720,4873,1,8192,0,1006.64,2238.46,12.8586,4.30557,120,10,1), -- TDB 1210 393535, phase 182
  (3153303,38111,648,4720,4873,1,8192,0,979.133,2291.52,10.2901,2.55711,120,10,1), -- TDB 1210 393542, phase 182
  (3153304,38111,648,4720,4873,1,8192,0,989.359,2304.54,8.39984,0.218457,120,10,1), -- TDB 1210 393556, phase 182
  (3153305,38111,648,4720,4873,1,8192,0,1009.26,2259.11,12.0501,1.16655,120,10,1), -- TDB 1210 393557, phase 182
  (3153306,38111,648,4720,4871,1,8192,0,1017.81,2308.94,7.41358,6.04058,120,10,1), -- TDB 1210 393581, phase 182
  (3153307,38111,648,4720,4871,1,8192,0,1021.72,2337.09,2.99303,5.62308,120,10,1), -- TDB 1210 393585, phase 182
  (3153308,38111,648,4720,4871,1,8192,0,1032.2,2281.33,10.7358,5.30019,120,10,1); -- TDB 1210 393586, phase 182

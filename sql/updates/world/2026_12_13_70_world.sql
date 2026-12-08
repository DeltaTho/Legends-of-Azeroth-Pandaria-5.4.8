-- The Lost Isles: Spiny Raptors 38187 at the retail layout. Coverage audit list 6.
-- mop: 85 raptors, each in all of 180+181+182 (85 per phase), none in 179, several on one point. TDB 12.1.0: 145 rows on 119
-- spots - 57 in phase 179 (the wilds before the town), 41 / 32 / 20 in 180 / 181 / 182. Only 33 mop rows stood near a spot.
-- What the player sees: raptors already in the wilds when he lands on the second island (179); in the town phases about
-- half as many as before. 24741 Trading Up: every one of the 24 Raptor Traps still has 1-4 raptors within 40 yd in 180
-- (before 1-11), respawn 120 s instead of 300 s. Guids 3153200-3153275.
-- Method (as 2026_12_12_05..07): TDB 12.1.0 rows clustered into spots (<= 3 yd, phases ORed); the mop row nearest each spot
-- (<= 8 yd, one each) is kept and takes the spot's phases, movement and 120 s respawn; spots without a row are inserted;
-- the other rows go. A spot sniffed in two eras is also shown in the eras between (ours, as rule RW of 2026_12_12_02).
-- Sourced: TDB 12.1.0 positions, phases, movement, respawn. Ours: the 8 yd match and the gap fill.
-- Idempotent: DELETE / UPDATE name guid AND id; inserts are DELETE + INSERT on fixed guids of the LI-P range.

-- ===== 38187 Spiny Raptor: mop 85 -> kept 43 + inserted 76 = 119 (TDB 12.1.0: 145 rows, 119 spots); deleted 42
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 38187 AND `guid` IN (232602,232605,232623,232624,232626,232628,232734,232740,232742,232744,232812,232813,232819,232875,232878,232880,232881,233035,233081,233090,233092,233094,233101,233142,233146,233147,233175,233176,233179,233189,233200,233204,233216,233217,233223,233224,233265,233295,233298,233305,233306,233309));
DELETE FROM `waypoint_data` WHERE `id` IN (232602,232605,232623,232624,232626,232628,232734,232740,232742,232744,232812,232813,232819,232875,232878,232880,232881,233035,233081,233090,233092,233094,233101,233142,233146,233147,233175,233176,233179,233189,233200,233204,233216,233217,233223,233224,233265,233295,233298,233305,233306,233309) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 38187 AND `guid` IN (232602,232605,232623,232624,232626,232628,232734,232740,232742,232744,232812,232813,232819,232875,232878,232880,232881,233035,233081,233090,233092,233094,233101,233142,233146,233147,233175,233176,233179,233189,233200,233204,233216,233217,233223,233224,233265,233295,233298,233305,233306,233309);
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232601 AND `id` = 38187; -- = TDB 391549 (2.7 yd), phase 179
UPDATE `creature` SET `phaseMask` = 14336, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232603 AND `id` = 38187; -- = TDB 392678 (5.3 yd), phase 180+181+182
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232604 AND `id` = 38187; -- = TDB 391568 (6.8 yd), phase 179
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 232627 AND `id` = 38187; -- = TDB 391544 (1.8 yd), phase 179
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 232741 AND `id` = 38187; -- = TDB 391545 (7.1 yd), phase 179
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 232743 AND `id` = 38187; -- = TDB 392555 (4.3 yd), phase 180
UPDATE `creature` SET `phaseMask` = 4096, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 232820 AND `id` = 38187; -- = TDB 392874 (6.6 yd), phase 181
UPDATE `creature` SET `phaseMask` = 4096, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 232821 AND `id` = 38187; -- = TDB 392864 (5.7 yd), phase 181
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 232822 AND `id` = 38187; -- = TDB 393458 (4.1 yd), phase 182
UPDATE `creature` SET `phaseMask` = 4096, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 232876 AND `id` = 38187; -- = TDB 392888 (5.4 yd), phase 181
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 232882 AND `id` = 38187; -- = TDB 391543 (2.8 yd), phase 179
UPDATE `creature` SET `phaseMask` = 4096, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 232883 AND `id` = 38187; -- = TDB 392889 (1.0 yd), phase 181
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232884 AND `id` = 38187; -- = TDB 391503 (2.0 yd), phase 179
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233079 AND `id` = 38187; -- = TDB 393479 (2.2 yd), phase 182
UPDATE `creature` SET `phaseMask` = 4096, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233093 AND `id` = 38187; -- = TDB 393018 (3.5 yd), phase 181
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233095 AND `id` = 38187; -- = TDB 393451 (5.0 yd), phase 182
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233100 AND `id` = 38187; -- = TDB 391509 (7.2 yd), phase 179
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233132 AND `id` = 38187; -- = TDB 391528 (3.7 yd), phase 179
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233143 AND `id` = 38187; -- = TDB 391540 (3.2 yd), phase 179
UPDATE `creature` SET `phaseMask` = 3072, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233144 AND `id` = 38187; -- = TDB 391555 (3.0 yd), phase 179+180
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233145 AND `id` = 38187; -- = TDB 391562 (4.7 yd), phase 179
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233160 AND `id` = 38187; -- = TDB 392571 (6.2 yd), phase 180
UPDATE `creature` SET `phaseMask` = 15360, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233174 AND `id` = 38187; -- = TDB 391580 (7.1 yd), phase 179+180+181+182
UPDATE `creature` SET `phaseMask` = 7168, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233203 AND `id` = 38187; -- = TDB 391536 (5.2 yd), phase 179+180+181
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233218 AND `id` = 38187; -- = TDB 391522 (0.2 yd), phase 179
UPDATE `creature` SET `phaseMask` = 3072, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233220 AND `id` = 38187; -- = TDB 391575 (3.2 yd), phase 179+180
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233221 AND `id` = 38187; -- = TDB 391526 (0.9 yd), phase 179
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233222 AND `id` = 38187; -- = TDB 393469 (1.3 yd), phase 182
UPDATE `creature` SET `phaseMask` = 4096, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233225 AND `id` = 38187; -- = TDB 392881 (7.1 yd), phase 181
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233256 AND `id` = 38187; -- = TDB 392614 (0.9 yd), phase 180
UPDATE `creature` SET `phaseMask` = 3072, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233258 AND `id` = 38187; -- = TDB 391521 (0.7 yd), phase 179+180
UPDATE `creature` SET `phaseMask` = 4096, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233260 AND `id` = 38187; -- = TDB 392879 (7.1 yd), phase 181
UPDATE `creature` SET `phaseMask` = 15360, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233262 AND `id` = 38187; -- = TDB 391572 (5.7 yd), phase 179+180+181+182
UPDATE `creature` SET `phaseMask` = 4096, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233263 AND `id` = 38187; -- = TDB 393002 (3.4 yd), phase 181
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233271 AND `id` = 38187; -- = TDB 391583 (3.0 yd), phase 179
UPDATE `creature` SET `phaseMask` = 4096, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233296 AND `id` = 38187; -- = TDB 392887 (4.0 yd), phase 181
UPDATE `creature` SET `phaseMask` = 1024, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233307 AND `id` = 38187; -- = TDB 391535 (1.2 yd), phase 179
UPDATE `creature` SET `phaseMask` = 3072, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233311 AND `id` = 38187; -- = TDB 391517 (1.2 yd), phase 179+180
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233312 AND `id` = 38187; -- = TDB 392558 (1.8 yd), phase 180
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233429 AND `id` = 38187; -- = TDB 393476 (3.0 yd), phase 182
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233434 AND `id` = 38187; -- = TDB 392674 (2.0 yd), phase 180
UPDATE `creature` SET `phaseMask` = 2048, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233438 AND `id` = 38187; -- = TDB 392552 (0.8 yd), phase 180
UPDATE `creature` SET `phaseMask` = 3072, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233439 AND `id` = 38187; -- = TDB 391538 (2.2 yd), phase 179+180
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 3153200 AND 3153275;
DELETE FROM `creature` WHERE `guid` BETWEEN 3153200 AND 3153275;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
  (3153200,38187,648,4720,4870,1,15360,0,856.94,2214.52,61.0381,5.43076,120,10,1), -- TDB 1210 391513, phase 179+180+181+182
  (3153201,38187,648,4720,0,1,1024,0,970.127,2188.99,63.342,2.20649,120,10,1), -- TDB 1210 391519, phase 179
  (3153202,38187,648,4720,0,1,3072,0,880.654,2112.23,84.0943,1.19502,120,10,1), -- TDB 1210 391527, phase 179+180
  (3153203,38187,648,4720,4873,1,1024,0,946.512,2086.32,97.6642,0,120,10,1), -- TDB 1210 391529, phase 179
  (3153204,38187,648,4720,4873,1,15360,0,835.52,2117.55,85.4624,5.58007,120,10,1), -- TDB 1210 391530, phase 179+180+181+182
  (3153205,38187,648,4720,4873,1,1024,0,853.065,2070.98,93.1639,0.336715,120,10,1), -- TDB 1210 391531, phase 179
  (3153206,38187,648,4720,4873,1,3072,0,639.453,2215.36,62.9337,2.64816,120,0,0), -- TDB 1210 391548, phase 179+180
  (3153207,38187,648,4720,4873,1,1024,0,602.033,2229.44,56.0511,2.15176,120,0,0), -- TDB 1210 391550, phase 179
  (3153208,38187,648,4720,4873,1,1024,0,580.92,2163.89,57.0812,2.84746,120,0,0), -- TDB 1210 391554, phase 179
  (3153209,38187,648,4720,4873,1,1024,0,610.253,2086.95,61.3315,2.33201,120,10,1), -- TDB 1210 391558, phase 179
  (3153210,38187,648,4720,4873,1,1024,0,698.914,2134.75,68.4035,1.48279,120,10,1), -- TDB 1210 391563, phase 179
  (3153211,38187,648,4720,4873,1,7168,0,688.02,1946.03,93.054,5.64613,120,10,1), -- TDB 1210 391569, phase 179+180+181
  (3153212,38187,648,4720,4873,1,7168,0,852.286,1986.54,109.552,0.699308,120,10,1), -- TDB 1210 391579, phase 179+180+181
  (3153213,38187,648,4720,4873,1,1024,0,961.868,1998.93,161.493,2.41284,120,10,1), -- TDB 1210 391582, phase 179
  (3153214,38187,648,4720,4886,1,1024,0,926.766,1806.41,178.238,0.929362,120,10,1), -- TDB 1210 391757, phase 179
  (3153215,38187,648,4720,4886,1,1024,0,951.681,1847.19,189.953,3.75344,120,10,1), -- TDB 1210 391758, phase 179
  (3153216,38187,648,4720,4886,1,1024,0,973.875,1795.29,199.389,5.85271,120,10,1), -- TDB 1210 391759, phase 179
  (3153217,38187,648,4720,4886,1,1024,0,957.128,1741.42,195.445,0.608325,120,10,1), -- TDB 1210 391760, phase 179
  (3153218,38187,648,4720,4886,1,1024,0,1008.95,1802.37,209.618,5.68246,120,10,1), -- TDB 1210 391761, phase 179
  (3153219,38187,648,4720,4886,1,1024,0,994.443,1840.49,202.933,1.54693,120,0,0), -- TDB 1210 391762, phase 179
  (3153220,38187,648,4720,4886,1,1024,0,1007.57,1754.26,211.498,2.10604,120,10,1), -- TDB 1210 391763, phase 179
  (3153221,38187,648,4720,0,1,1024,0,972.061,1891.17,189.889,5.65238,120,10,1), -- TDB 1210 391764, phase 179
  (3153222,38187,648,4720,0,1,1024,0,1023.27,1873.15,205.562,5.66214,120,0,0), -- TDB 1210 391767, phase 179
  (3153223,38187,648,4720,0,1,1024,0,1020.98,1945.53,190.394,0.354197,120,0,0), -- TDB 1210 391772, phase 179
  (3153224,38187,648,4720,0,1,1024,0,974.114,1950.15,180.331,2.82386,120,10,1), -- TDB 1210 391775, phase 179
  (3153225,38187,648,4720,0,1,1024,0,1004.67,1995.94,172.322,2.39695,120,10,1), -- TDB 1210 391776, phase 179
  (3153226,38187,648,4720,0,1,1024,0,1028.34,2040.41,158.742,1.67746,120,10,1), -- TDB 1210 391779, phase 179
  (3153227,38187,648,4720,4899,1,1024,0,1033.07,1728.94,231.746,1.21568,120,10,1), -- TDB 1210 391801, phase 179
  (3153228,38187,648,4720,4899,1,1024,0,1007.25,1687.29,226.382,3.60087,120,10,1), -- TDB 1210 391803, phase 179
  (3153229,38187,648,4720,4899,1,1024,0,1028.02,1607.26,254.066,1.79328,120,0,0), -- TDB 1210 391804, phase 179
  (3153230,38187,648,4720,4899,1,1024,0,1014.17,1639.78,238.69,1.46316,120,0,0), -- TDB 1210 391805, phase 179
  (3153231,38187,648,4720,4899,1,1024,0,977.015,1586.61,242.444,2.40733,120,0,0), -- TDB 1210 391806, phase 179
  (3153232,38187,648,4720,4899,1,1024,0,955.827,1667.57,211.637,3.96918,120,0,0), -- TDB 1210 391807, phase 179
  (3153233,38187,648,4720,0,1,3072,0,985.27,2099.05,91.6501,0.0644897,120,0,0), -- TDB 1210 391808, phase 179+180
  (3153234,38187,648,4720,4873,1,1024,0,1009.22,2157.67,76.047,3.07292,120,0,0), -- TDB 1210 391811, phase 179
  (3153235,38187,648,4720,0,1,2048,0,967.528,2149.06,79.0924,4.68993,120,10,1), -- TDB 1210 392572, phase 180
  (3153236,38187,648,4720,0,1,2048,0,923.536,2135.56,81.858,2.1588,120,10,1), -- TDB 1210 392574, phase 180
  (3153237,38187,648,4720,0,1,2048,0,874.048,2118.67,81.9527,2.54871,120,0,0), -- TDB 1210 392577, phase 180
  (3153238,38187,648,4720,0,1,2048,0,849.934,2133.51,78.8794,1.11419,120,0,0), -- TDB 1210 392578, phase 180
  (3153239,38187,648,4720,0,1,2048,0,944.385,2089.23,96.6474,5.48674,120,10,1), -- TDB 1210 392579, phase 180
  (3153240,38187,648,4720,0,1,2048,0,913.895,2081.42,96.8936,5.3975,120,0,0), -- TDB 1210 392580, phase 180
  (3153241,38187,648,4720,4873,1,2048,0,855.023,2068.39,93.6954,4.25747,120,10,1), -- TDB 1210 392581, phase 180
  (3153242,38187,648,4720,4873,1,2048,0,862.231,1993.26,109.762,3.95323,120,0,0), -- TDB 1210 392596, phase 180
  (3153243,38187,648,4720,4873,1,6144,0,822.82,2029.02,98.7234,1.09623,120,10,1), -- TDB 1210 392597, phase 180+181
  (3153244,38187,648,4720,4873,1,2048,0,966.112,1992.79,164.924,5.50055,120,0,0), -- TDB 1210 392598, phase 180
  (3153245,38187,648,4720,4873,1,2048,0,783.881,1956.67,101.623,1.58935,120,0,0), -- TDB 1210 392602, phase 180
  (3153246,38187,648,4720,4873,1,2048,0,716.927,1979.12,92.48,2.8916,120,10,1), -- TDB 1210 392606, phase 180
  (3153247,38187,648,4720,4873,1,2048,0,679.598,2092.86,67.3066,0.233128,120,10,1), -- TDB 1210 392615, phase 180
  (3153248,38187,648,4720,4873,1,2048,0,682.575,2199.28,67.3783,0.86217,120,10,1), -- TDB 1210 392622, phase 180
  (3153249,38187,648,4720,4873,1,2048,0,717.855,2311.91,55.3039,2.67762,120,10,1), -- TDB 1210 392624, phase 180
  (3153250,38187,648,4720,4873,1,2048,0,598.085,2231.41,54.9793,4.78474,120,0,0), -- TDB 1210 392630, phase 180
  (3153251,38187,648,4720,4873,1,2048,0,574.688,2152.45,55.3583,4.20245,120,0,0), -- TDB 1210 392633, phase 180
  (3153252,38187,648,4720,4873,1,2048,0,605.311,2097.81,63.9643,2.62644,120,10,1), -- TDB 1210 392635, phase 180
  (3153253,38187,648,4720,0,1,2048,0,835.181,2121.37,84.3145,1.09187,120,0,0), -- TDB 1210 392672, phase 180
  (3153254,38187,648,4720,4876,1,12288,0,716.433,1970.73,94.2949,3.70261,120,10,1), -- TDB 1210 392868, phase 181+182
  (3153255,38187,648,4720,4876,1,4096,0,793.141,2003.65,97.8902,0.765972,120,10,1), -- TDB 1210 392871, phase 181
  (3153256,38187,648,4720,4876,1,4096,0,690.29,2140.06,68.1899,2.24542,120,0,0), -- TDB 1210 392873, phase 181
  (3153257,38187,648,4720,4873,1,4096,0,636.306,2127.88,65.2585,2.78657,120,0,0), -- TDB 1210 392875, phase 181
  (3153258,38187,648,4720,4873,1,4096,0,757.337,2248.27,62.7144,5.85376,120,0,0), -- TDB 1210 392890, phase 181
  (3153259,38187,648,4720,4873,1,4096,0,869.719,2114.02,82.9818,1.32108,120,10,1), -- TDB 1210 392896, phase 181
  (3153260,38187,648,4720,4873,1,4096,0,806.74,2265.82,55.1041,2.73734,120,0,0), -- TDB 1210 392927, phase 181
  (3153261,38187,648,4720,4873,1,4096,0,911.401,2140.89,78.9417,5.84007,120,10,1), -- TDB 1210 392952, phase 181
  (3153262,38187,648,4720,4873,1,4096,0,901.791,2084.93,94.2959,3.86896,120,10,1), -- TDB 1210 393001, phase 181
  (3153263,38187,648,4720,4873,1,12288,0,935.417,2096.88,93.8625,1.71039,120,10,1), -- TDB 1210 393009, phase 181+182
  (3153264,38187,648,4720,4873,1,4096,0,962.068,2143.94,81.0908,2.5563,120,10,1), -- TDB 1210 393011, phase 181
  (3153265,38187,648,4720,4873,1,4096,0,1005.75,2162.59,74.266,5.59395,120,0,0), -- TDB 1210 393019, phase 181
  (3153266,38187,648,4720,4873,1,4096,0,894.797,2046.57,101.719,1.34334,120,10,1), -- TDB 1210 393057, phase 181
  (3153267,38187,648,4720,4873,1,4096,0,789.743,1965.12,101.185,3.85859,120,0,0), -- TDB 1210 393073, phase 181
  (3153268,38187,648,4720,4886,1,8192,0,785.545,1952.33,102.351,5.20223,120,0,0), -- TDB 1210 393446, phase 182
  (3153269,38187,648,4720,4873,1,8192,0,849.435,2070.92,92.9458,0.651586,120,0,0), -- TDB 1210 393460, phase 182
  (3153270,38187,648,4720,4873,1,8192,0,885.284,2050.08,99.8513,3.1797,120,0,0), -- TDB 1210 393462, phase 182
  (3153271,38187,648,4720,4873,1,8192,0,916.296,2087.14,95.7,6.22162,120,0,0), -- TDB 1210 393472, phase 182
  (3153272,38187,648,4720,4873,1,8192,0,781.75,2139.19,78.7616,3.56507,120,0,0), -- TDB 1210 393478, phase 182
  (3153273,38187,648,4720,4873,1,8192,0,965.787,2181.9,66.0329,4.02672,120,10,1), -- TDB 1210 393518, phase 182
  (3153274,38187,648,4720,4873,1,8192,0,812.997,2254.28,55.6091,2.3659,120,0,0), -- TDB 1210 393534, phase 182
  (3153275,38187,648,4720,0,1,8192,0,1016.36,2155.92,76.5663,5.27275,120,10,1); -- TDB 1210 393649, phase 182
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`StandState`,`AnimTier`,`VisFlags`,`SheathState`,`PvPFlags`,`emote`,`auras`) VALUES
  (3153238,0,0,0,0,0,1,0,0,'');

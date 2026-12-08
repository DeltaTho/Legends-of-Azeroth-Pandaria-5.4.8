-- The Lost Isles: three more layouts at retail density.
-- 39193 Brute Overseer (phase 183, Gallywix Labor Mine): 49 -> 29 (TDB 37 rows on 29 spots).
-- 36344 Frightened Miner (phase 171 copy of the Kaja'mite Cavern; the 14021 escort is 35813 and its dressing 35810, not this
--   entry): 42 rows, all phaseMask 1 -> 21 in phase 171 (TDB 21). Nobody is sent into the cave in 171.
-- 36383 Jumping Monkey (jungle north of the crash site): 40 -> 20 (TDB 20); mask 65535 kept, as the rest of the wildlife.
-- Layout port (LS dossier 3; tmp\LS\port.py, re-checked by tmp\LI-P\check_ports.py): keep the mop row nearest each TDB 12.1.0 spot
-- (<= 8 yd, one each; it takes the spot's phase, MovementType / wander and 120 s respawn and loses its waypoint path), insert the
-- retail spots that have no row (TDB addon auras / StandState copied), delete the rest with their addon and waypoint rows.
-- Sourced: TDB 12.1.0 positions, phases, movement, respawn, addons. Ours: which mop row counts as "on" a retail spot (8 yd).
-- Idempotent: DELETE / UPDATE name guid AND id; inserts are DELETE + INSERT on fixed guids of the LI-P range.

-- ===== 39193 Brute Overseer: mop 49 -> kept 12 + inserted 17 = 29 (TDB 1210: 37 rows, 29 spots); deleted 37
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 39193 AND `guid` IN (371985,372010,372011,372012,372013,372015,372016,372017,372019,372020,372021,372023,372024,372025,372026,372027,372028,372029,372030,372031,372034,372035,372036,372037,372038,372039,372041,372042,372044,372045,372047,372048,372051,372052,372053,372054,372055));
DELETE FROM `creature` WHERE `id` = 39193 AND `guid` IN (371985,372010,372011,372012,372013,372015,372016,372017,372019,372020,372021,372023,372024,372025,372026,372027,372028,372029,372030,372031,372034,372035,372036,372037,372038,372039,372041,372042,372044,372045,372047,372048,372051,372052,372053,372054,372055);
UPDATE `creature` SET `phaseMask` = 16384, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 372009 AND `id` = 39193; -- = TDB 394413 (1.0 yd)
UPDATE `creature` SET `phaseMask` = 16384, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 372046 AND `id` = 39193; -- = TDB 394409 (1.5 yd)
UPDATE `creature` SET `phaseMask` = 16384, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 372022 AND `id` = 39193; -- = TDB 394461 (1.8 yd)
UPDATE `creature` SET `phaseMask` = 16384, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 372040 AND `id` = 39193; -- = TDB 394416 (3.0 yd)
UPDATE `creature` SET `phaseMask` = 16384, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 372033 AND `id` = 39193; -- = TDB 394446 (3.2 yd)
UPDATE `creature` SET `phaseMask` = 16384, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 372049 AND `id` = 39193; -- = TDB 394460 (3.6 yd)
UPDATE `creature` SET `phaseMask` = 16384, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 372008 AND `id` = 39193; -- = TDB 394503 (3.9 yd)
UPDATE `creature` SET `phaseMask` = 16384, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 372018 AND `id` = 39193; -- = TDB 394432 (5.0 yd)
UPDATE `creature` SET `phaseMask` = 16384, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 372043 AND `id` = 39193; -- = TDB 394405 (5.1 yd)
UPDATE `creature` SET `phaseMask` = 16384, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 372032 AND `id` = 39193; -- = TDB 394444 (5.7 yd)
UPDATE `creature` SET `phaseMask` = 16384, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 372050 AND `id` = 39193; -- = TDB 394408 (5.9 yd)
UPDATE `creature` SET `phaseMask` = 16384, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 372014 AND `id` = 39193; -- = TDB 394417 (6.6 yd)
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 3153711 AND 3153727;
DELETE FROM `creature` WHERE `guid` BETWEEN 3153711 AND 3153727;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
  (3153711,39193,648,4720,4923,1,16384,0,1817,1924.35,210.305,0.224165,120,0,0), -- TDB 1210 394414
  (3153712,39193,648,4720,4923,1,16384,0,1768.45,1977.24,172.856,0.942478,120,0,0), -- TDB 1210 394419
  (3153713,39193,648,4720,4923,1,16384,0,1838.04,1881.55,175.492,1.06465,120,0,0), -- TDB 1210 394424
  (3153714,39193,648,4720,4923,1,16384,0,1800.49,1870.47,173.456,1.0821,120,0,0), -- TDB 1210 394427
  (3153715,39193,648,4720,4923,1,16384,0,1783.24,1895.2,173.895,3.90954,120,0,0), -- TDB 1210 394429
  (3153716,39193,648,4720,4924,1,16384,0,1784.99,1840.99,171.456,3.57792,120,0,0), -- TDB 1210 394438
  (3153717,39193,648,4720,4924,1,16384,0,1815.57,1824.84,171.831,6.26573,120,0,0), -- TDB 1210 394442
  (3153718,39193,648,4720,4924,1,16384,0,1891.1,1828.73,173.342,4.88692,120,0,0), -- TDB 1210 394458
  (3153719,39193,648,4720,4924,1,16384,0,1932.82,1815.97,166.461,3.54302,120,0,0), -- TDB 1210 394470
  (3153720,39193,648,4720,4924,1,16384,0,1967.81,1811.91,157.694,3.09134,120,10,1), -- TDB 1210 394472
  (3153721,39193,648,4720,4924,1,16384,0,1960.89,1809.35,159.073,1.25664,120,0,0), -- TDB 1210 394474
  (3153722,39193,648,4720,4924,1,16384,0,1990.71,1816.09,150.999,4.67748,120,0,0), -- TDB 1210 394479
  (3153723,39193,648,4720,4924,1,16384,0,2020.27,1828.12,142.419,3.61283,120,0,0), -- TDB 1210 394485
  (3153724,39193,648,4720,4924,1,16384,0,1777.02,1795.18,171.767,1.48353,120,0,0), -- TDB 1210 394491
  (3153725,39193,648,4720,4924,1,16384,0,1758.94,1818.96,172.563,5.84685,120,0,0), -- TDB 1210 394495
  (3153726,39193,648,4720,4924,1,16384,0,2055.51,1844.5,139.863,3.735,120,0,0), -- TDB 1210 394519
  (3153727,39193,648,4720,4924,1,16384,0,2064.88,1806.77,141,2.25148,120,0,0); -- TDB 1210 394522
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`StandState`,`AnimTier`,`VisFlags`,`SheathState`,`PvPFlags`,`emote`,`auras`) VALUES
  (3153711,0,0,0,0,0,1,0,0,'76136'),
  (3153712,0,0,0,0,0,1,0,0,'76136'),
  (3153713,0,0,0,0,0,1,0,0,'76136'),
  (3153714,0,0,0,0,0,1,0,0,'76136'),
  (3153715,0,0,0,0,0,1,0,0,'76136'),
  (3153716,0,0,0,0,0,1,0,0,'76136'),
  (3153717,0,0,0,0,0,1,0,0,'76136'),
  (3153718,0,0,0,0,0,1,0,0,'76136'),
  (3153719,0,0,0,0,0,1,0,0,'76136'),
  (3153720,0,0,0,0,0,1,0,0,'76136'),
  (3153721,0,0,0,0,0,1,0,0,'76136'),
  (3153722,0,0,0,0,0,1,0,0,'76136'),
  (3153723,0,0,0,0,0,1,0,0,'76136'),
  (3153724,0,0,0,0,0,1,0,0,'76136'),
  (3153725,0,0,0,0,0,1,0,0,'76136'),
  (3153726,0,0,0,0,0,1,0,0,'76136'),
  (3153727,0,0,0,0,0,1,0,0,'76136');
-- kept rows whose addon auras differ from their retail spot's (TDB creature_addon)
DELETE FROM `creature_addon` WHERE `guid` IN (372008,372009,372014,372018,372022,372032,372033,372040,372043,372046,372049,372050);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`StandState`,`AnimTier`,`VisFlags`,`SheathState`,`PvPFlags`,`emote`,`auras`) VALUES
  (372008,0,0,0,0,0,1,0,0,'76136'),
  (372009,0,0,0,0,0,1,0,0,'76136'),
  (372014,0,0,0,0,0,1,0,0,'76136'),
  (372018,0,0,0,0,0,1,0,0,'76136'),
  (372022,0,0,0,0,0,1,0,0,'76136'),
  (372032,0,0,0,0,0,1,0,0,'76136'),
  (372033,0,0,0,0,0,1,0,0,'76136'),
  (372040,0,0,0,0,0,1,0,0,'76136'),
  (372043,0,0,0,0,0,1,0,0,'76136'),
  (372046,0,0,0,0,0,1,0,0,'76136'),
  (372049,0,0,0,0,0,1,0,0,'76136'),
  (372050,0,0,0,0,0,1,0,0,'76136');

-- ===== 36344 Frightened Miner: mop 42 -> kept 8 + inserted 13 = 21 (TDB 1210: 21 rows, 21 spots); deleted 34
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 36344 AND `guid` IN (371860,371861,371862,371863,371864,371865,371866,372090,372091,372092,372093,372095,372096,372097,372098,372099,372101,372102,372103,372105,372106,372108,372109,372110,372111,372113,372114,372115,372117,372118,372121,372122,372123,372124));
DELETE FROM `creature` WHERE `id` = 36344 AND `guid` IN (371860,371861,371862,371863,371864,371865,371866,372090,372091,372092,372093,372095,372096,372097,372098,372099,372101,372102,372103,372105,372106,372108,372109,372110,372111,372113,372114,372115,372117,372118,372121,372122,372123,372124);
UPDATE `creature` SET `phaseMask` = 4, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 372116 AND `id` = 36344; -- = TDB 390693 (1.6 yd)
UPDATE `creature` SET `phaseMask` = 4, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 372112 AND `id` = 36344; -- = TDB 390502 (2.6 yd)
UPDATE `creature` SET `phaseMask` = 4, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 372120 AND `id` = 36344; -- = TDB 390664 (3.4 yd)
UPDATE `creature` SET `phaseMask` = 4, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 372100 AND `id` = 36344; -- = TDB 390707 (3.6 yd)
UPDATE `creature` SET `phaseMask` = 4, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 372107 AND `id` = 36344; -- = TDB 390492 (4.1 yd)
UPDATE `creature` SET `phaseMask` = 4, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 372094 AND `id` = 36344; -- = TDB 390641 (4.3 yd)
UPDATE `creature` SET `phaseMask` = 4, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 372104 AND `id` = 36344; -- = TDB 390479 (5.6 yd)
UPDATE `creature` SET `phaseMask` = 4, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 372119 AND `id` = 36344; -- = TDB 390640 (6.4 yd)
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 3153728 AND 3153740;
DELETE FROM `creature` WHERE `guid` BETWEEN 3153728 AND 3153740;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
  (3153728,36344,648,4720,4779,1,4,0,608.519,2857.31,-7.04389,4.71239,120,0,0), -- TDB 1210 390444
  (3153729,36344,648,4720,4779,1,4,0,582.634,2869.89,-7.37827,4.29351,120,0,0), -- TDB 1210 390467
  (3153730,36344,648,4720,4780,1,4,0,613.003,2895.66,-3.08638,4.11898,120,0,0), -- TDB 1210 390527
  (3153731,36344,648,4720,4780,1,4,0,575.804,2904.49,-7.2526,0.279253,120,0,0), -- TDB 1210 390543
  (3153732,36344,648,4720,4780,1,4,0,552.93,2943.85,1.25053,1.02974,120,0,0), -- TDB 1210 390625
  (3153733,36344,648,4720,4780,1,4,0,611.724,2914.08,-0.896027,1.15192,120,0,0), -- TDB 1210 390645
  (3153734,36344,648,4720,4780,1,4,0,590.076,2964.45,-2.43238,1.91986,120,0,0), -- TDB 1210 390656
  (3153735,36344,648,4720,4780,1,4,0,638.29,2936.23,0.672818,1.65806,120,0,0), -- TDB 1210 390665
  (3153736,36344,648,4720,4780,1,4,0,661.049,2927.34,-0.317064,5.67232,120,0,0), -- TDB 1210 390678
  (3153737,36344,648,4720,4780,1,4,0,521.106,2963.46,8.40697,3.82227,120,0,0), -- TDB 1210 390680
  (3153738,36344,648,4720,4780,1,4,0,654.411,2952.66,1.80393,3.71755,120,0,0), -- TDB 1210 390686
  (3153739,36344,648,4720,4780,1,4,0,649.146,2964.71,2.07071,3.52556,120,0,0), -- TDB 1210 390690
  (3153740,36344,648,4720,4780,1,4,0,668.825,2969.58,-1.0264,6.26573,120,0,0); -- TDB 1210 390694
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`StandState`,`AnimTier`,`VisFlags`,`SheathState`,`PvPFlags`,`emote`,`auras`) VALUES
  (3153728,0,0,0,0,0,1,0,0,'68327'),
  (3153729,0,0,0,0,0,1,0,0,'68327'),
  (3153730,0,0,0,0,0,1,0,0,'68327'),
  (3153731,0,0,0,0,0,1,0,0,'68327'),
  (3153732,0,0,0,0,0,1,0,0,'68327'),
  (3153733,0,0,0,0,0,1,0,0,'68327'),
  (3153734,0,0,0,0,0,1,0,0,'68327'),
  (3153735,0,0,0,0,0,1,0,0,'68327'),
  (3153736,0,0,0,0,0,1,0,0,'68327'),
  (3153737,0,0,0,0,0,1,0,0,'68327'),
  (3153738,0,0,0,0,0,1,0,0,'68327'),
  (3153739,0,0,0,0,0,1,0,0,'68327'),
  (3153740,0,0,0,0,0,1,0,0,'68327');
-- kept rows whose addon auras differ from their retail spot's (TDB creature_addon)
DELETE FROM `creature_addon` WHERE `guid` IN (372094,372100,372104,372107,372112,372116,372119,372120);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`StandState`,`AnimTier`,`VisFlags`,`SheathState`,`PvPFlags`,`emote`,`auras`) VALUES
  (372094,0,0,0,0,0,1,0,0,'68327'),
  (372100,0,0,0,0,0,1,0,0,'68327'),
  (372104,0,0,0,0,0,1,0,0,'68327'),
  (372107,0,0,0,0,0,1,0,0,'68327'),
  (372112,0,0,0,0,0,1,0,0,'68327'),
  (372116,0,0,0,0,0,1,0,0,'68327'),
  (372119,0,0,0,0,0,1,0,0,'68327'),
  (372120,0,0,0,0,0,1,0,0,'68327');

-- ===== 36383 Jumping Monkey: mop 40 -> kept 7 + inserted 13 = 20 (TDB 1210: 20 rows, 20 spots); deleted 33
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 36383 AND `guid` IN (230931,230932,230933,230934,230971,230972,230974,231318,231319,231320,231322,231323,231324,231325,231326,231351,231353,231354,231355,231356,232047,232048,232049,232050,232051,232052,232053,232108,232109,232111,232631,232632,232633));
DELETE FROM `waypoint_data` WHERE `id` IN (230933,230971,231322,231323,231326,231351,232048,232051,232053,232109,232631,232632,232633) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 36383 AND `guid` IN (230931,230932,230933,230934,230971,230972,230974,231318,231319,231320,231322,231323,231324,231325,231326,231351,231353,231354,231355,231356,232047,232048,232049,232050,232051,232052,232053,232108,232109,232111,232631,232632,232633);
UPDATE `creature` SET `phaseMask` = 65535, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 230930 AND `id` = 36383; -- = TDB 389518 (0.0 yd)
UPDATE `creature` SET `phaseMask` = 65535, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 230973 AND `id` = 36383; -- = TDB 389551 (0.0 yd)
UPDATE `creature` SET `phaseMask` = 65535, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 231321 AND `id` = 36383; -- = TDB 389935 (0.0 yd)
UPDATE `creature` SET `phaseMask` = 65535, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 231350 AND `id` = 36383; -- = TDB 389916 (0.0 yd)
UPDATE `creature` SET `phaseMask` = 65535, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 231352 AND `id` = 36383; -- = TDB 389488 (0.0 yd)
UPDATE `creature` SET `phaseMask` = 65535, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232110 AND `id` = 36383; -- = TDB 389934 (0.0 yd)
UPDATE `creature` SET `phaseMask` = 65535, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 232046 AND `id` = 36383; -- = TDB 389862 (3.5 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 232046;
DELETE FROM `waypoint_data` WHERE `id` = 232046 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 3153741 AND 3153753;
DELETE FROM `creature` WHERE `guid` BETWEEN 3153741 AND 3153753;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
  (3153741,36383,648,4720,4721,1,65535,0,680.111,2922.44,117.665,2.32071,120,10,1), -- TDB 1210 389446
  (3153742,36383,648,4720,4721,1,65535,0,590.246,2904.88,149.421,1.83122,120,10,1), -- TDB 1210 389447
  (3153743,36383,648,4720,4720,1,65535,0,571.043,2666.75,144.36,0.143425,120,10,1), -- TDB 1210 389586
  (3153744,36383,648,4720,4780,1,65535,0,676.201,2786.11,171.775,2.35168,120,10,1), -- TDB 1210 389618
  (3153745,36383,648,4720,4779,1,65535,0,792.568,2757.29,144.152,4.90445,120,10,1), -- TDB 1210 389718
  (3153746,36383,648,4720,4779,1,65535,0,769.108,2847.29,160.222,4.72255,120,10,1), -- TDB 1210 389728
  (3153747,36383,648,4720,4782,1,65535,0,811.372,2912.49,141.473,3.89673,120,10,1), -- TDB 1210 389806
  (3153748,36383,648,4720,4781,1,65535,0,920.903,2736.9,132.322,4.74956,120,10,1), -- TDB 1210 389827
  (3153749,36383,648,4720,4782,1,65535,0,809.505,2937.26,190.251,2.03684,120,10,1), -- TDB 1210 389831
  (3153750,36383,648,4720,4780,1,65535,0,960.255,2972.66,132.448,3.04324,120,10,1), -- TDB 1210 389903
  (3153751,36383,648,4720,4782,1,65535,0,1061.48,3146.25,163.62,2.4643,120,10,1), -- TDB 1210 389931
  (3153752,36383,648,4720,4782,1,65535,0,1162.28,3046.58,148.317,2.29884,120,10,1), -- TDB 1210 389936
  (3153753,36383,648,4720,4782,1,65535,0,943.372,3306.53,52.7936,2.17275,120,10,1); -- TDB 1210 389969
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`StandState`,`AnimTier`,`VisFlags`,`SheathState`,`PvPFlags`,`emote`,`auras`) VALUES
  (3153741,0,0,0,3,0,1,0,0,'76354'),
  (3153742,0,0,0,3,0,1,0,0,'76354'),
  (3153743,0,0,0,3,0,1,0,0,'76354'),
  (3153744,0,0,0,3,0,1,0,0,'76354'),
  (3153745,0,0,0,3,0,1,0,0,'76354'),
  (3153746,0,0,0,3,0,1,0,0,'76354'),
  (3153747,0,0,0,3,0,1,0,0,'76354'),
  (3153748,0,0,0,3,0,1,0,0,'76354'),
  (3153749,0,0,0,3,0,1,0,0,'76354'),
  (3153750,0,0,0,3,0,1,0,0,'76354'),
  (3153751,0,0,0,3,0,1,0,0,'76354'),
  (3153752,0,0,0,3,0,1,0,0,'76354'),
  (3153753,0,0,0,3,0,1,0,0,'76354');

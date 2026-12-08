-- The Lost Isles, Oostan / the volcano road (phase 182): the Goblin Zombie field at retail density.
-- 735 Goblin Zombies 38753 (129 on waypoint paths) where both TDBs have 296 rows on 279 spots (173 wander 10 yd, 123 stand):
-- three times retail, in the wrong areas (Oostan 174 after the doubles go vs 103; area 4899 none vs 31). 24942 Zombies vs.
-- Super Booster Rocket Boots (50 kills) runs through it.
-- What the player sees: a zombie field about a third as dense, zombies standing or shuffling within 10 yd, none walking long
-- tracks; respawn 120 s instead of 300 s.
-- Layout port (LS dossier 3; tmp\LS\port.py, re-checked by tmp\LI-P\check_ports.py): keep the mop row nearest each TDB 12.1.0 spot
-- (<= 8 yd, one each; it takes the spot's phase, MovementType / wander and 120 s respawn and loses its waypoint path), insert the
-- retail spots that have no row (TDB addon auras / StandState copied), delete the rest with their addon and waypoint rows.
-- Sourced: TDB 12.1.0 positions, phases, movement, respawn, addons. Ours: which mop row counts as "on" a retail spot (8 yd).
-- Idempotent: DELETE / UPDATE name guid AND id; inserts are DELETE + INSERT on fixed guids of the LI-P range.

-- ===== 38753 Goblin Zombie: mop 735 -> kept 222 + inserted 57 = 279 (TDB 1210: 296 rows, 279 spots); deleted 513
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 38753 AND `guid` IN (233130,233138,233212,233213,233214,233401,233404,233405,233406,233407,233410,233783,233784,233785,233786,233789,233790,233792,233794,233796,233801,233802,233804,233805,233807,233814,233817,233818,233823,233826,233827,233828,233830,233831,233834,233838,233842,233846,233848,233849,233854,233857,233860,233863,233867,233868,233990,233996,233997,234000,234012,234013,234015,234016,234017,234018,234021,234024,234026,234027,234028,234029,234030,234031,234032,234033,234035,234036,234040,234042,234043,234044,234047,234049,234050,234051,234053,234054,234056,234057,234058,234060,234062,234064,234065,234067,234069,234070,234071,234073,234075,234077,234078,234079,234080,234081,234083,234084,234088,234090,234091,234093,234095,234097,234099,234100,234101,234104,234105,234107,234108,234110,234111,234112,234113,234114,234116,234117,234120,234121,234123,234125,234127,234131,234133,234135,234139,234142,234143,234144,234145,234146,234151,234152,234153,234154,234155,234156,234161,234162,234163,234164,234165,234166,234167,234169,234170,234174,234176,234177,234178,234179,234183,234184,234185,234186,234187,234190,234192,234196,234198,234200,234201,234202,234206,234207,234209,234210,234211,234213,234215,234216,234218,234219,234221,234222,234223,234225,234226,234227,234228,234229,234230,234231,234232,234236,234239,234240,234267,234287,234288,234289,234290,234291,234296,234298,234299,234303,234305,234306,234307,234309,234310,234311,234312,234313,234315,234318,234319,234320,234322,234325,234326,234328,234329,234330,234331,234333,234336,234338,234340,234341,234342,234343,234344,234347,234348,234352,234353,234355,234357,234360,234362,234363,234364,234365,234366,234368,234369,234370,234371,234372,234373,234374,234375,234377,234379,234382,234388,234389,234391,234392,234393,234394,234396,234398,234399,234441,234475,234511,234540,234698,234699,234711,234712,234713,234714,234716,234718,234719,234720,234724,234727,234729,234731,234734,234735,234736,234737,234739,234741,234742,234743,234744,234746,234756,234757,234758,234759,234760,234762,234763,234764,234765,234767,234770,234773,234774,234775,234776,234777,234788,234791,234792,234793,234794,234795,234796,234798,234799,234801,234802,234804,234805,234806,234807,234808,234811,234814,234823,234824,234828,234830,234831,234835,234836,234839,234840,234841,234842,234843,234844,234845,234846,234847,234848,234852,234858,234859,234861,234862,234863,234864,234866,234869,234870,234871,234872,234873,234874,234875,234876,234877,234878,234879,234880,234882,234884,234886,234887,234888,234889,234891,234893,234895,234897,234898,234901,234902,234904,234906,234907,234909,234910,234911,234912,234913,234914,234917,234918,234919,234920,234921,234922,234923,234924,234925,234926,234928,234929,234930,234931,234932,234933,234934,234935,234936,234938,234939,234940,234941,234942,234943,234945,234946,234947,234949,234950,234951,234952,234953,234955,234956,234957,234958,234959,234960,234961,234962,234964,234971,234975,235005,235017,235034,235038,235040,235042,235043,235045,235046,235050,235052,235055,235056,235058,235059,235062,235065,235066,235069,235070,235071,235074,235083,235085,235086,235093,235096,235097,235099,235103,235105,235146,235168,235171,235172,235174,235176,235178,235181,235183,235184,235185,235186,235187,235189,235190,235191,235192,235193,235194,235195,235196,235198,235199,235201,235202,235203,235204,235205,235206,235207,235208,235209,235210,235211,235212,235213,235214,235215,235216,235218,235220,235223,235225,235229,235230,235231,235233,235234,235236,235237,235238,235239,235243,235244,235245,235246,235247,235252,235253,235254));
DELETE FROM `waypoint_data` WHERE `id` IN (233783,233784,233785,233786,233792,233794,233801,233802,233805,233807,233814,233817,233818,233827,233830,233831,233834,233838,233842,233846,233848,233849,233854,233860,233863,233867,233868,233990,233997,234000,234013,234017,234018,234030,234049,234050,234090,234100,234133,234190,234201,234211,234291,234303,234313,234320,234328,234330,234336,234341,234344,234353,234360,234731,234737,234742,234744,234765,234806,234814,234828,234901,234938,235040,235042,235043,235050,235052,235058,235071,235074,235093,235096,235218,235230,235231,235237,235238,235243,235244,235246,235252,235253,235254) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 38753 AND `guid` IN (233130,233138,233212,233213,233214,233401,233404,233405,233406,233407,233410,233783,233784,233785,233786,233789,233790,233792,233794,233796,233801,233802,233804,233805,233807,233814,233817,233818,233823,233826,233827,233828,233830,233831,233834,233838,233842,233846,233848,233849,233854,233857,233860,233863,233867,233868,233990,233996,233997,234000,234012,234013,234015,234016,234017,234018,234021,234024,234026,234027,234028,234029,234030,234031,234032,234033,234035,234036,234040,234042,234043,234044,234047,234049,234050,234051,234053,234054,234056,234057,234058,234060,234062,234064,234065,234067,234069,234070,234071,234073,234075,234077,234078,234079,234080,234081,234083,234084,234088,234090,234091,234093,234095,234097,234099,234100,234101,234104,234105,234107,234108,234110,234111,234112,234113,234114,234116,234117,234120,234121,234123,234125,234127,234131,234133,234135,234139,234142,234143,234144,234145,234146,234151,234152,234153,234154,234155,234156,234161,234162,234163,234164,234165,234166,234167,234169,234170,234174,234176,234177,234178,234179,234183,234184,234185,234186,234187,234190,234192,234196,234198,234200,234201,234202,234206,234207,234209,234210,234211,234213,234215,234216,234218,234219,234221,234222,234223,234225,234226,234227,234228,234229,234230,234231,234232,234236,234239,234240,234267,234287,234288,234289,234290,234291,234296,234298,234299,234303,234305,234306,234307,234309,234310,234311,234312,234313,234315,234318,234319,234320,234322,234325,234326,234328,234329,234330,234331,234333,234336,234338,234340,234341,234342,234343,234344,234347,234348,234352,234353,234355,234357,234360,234362,234363,234364,234365,234366,234368,234369,234370,234371,234372,234373,234374,234375,234377,234379,234382,234388,234389,234391,234392,234393,234394,234396,234398,234399,234441,234475,234511,234540,234698,234699,234711,234712,234713,234714,234716,234718,234719,234720,234724,234727,234729,234731,234734,234735,234736,234737,234739,234741,234742,234743,234744,234746,234756,234757,234758,234759,234760,234762,234763,234764,234765,234767,234770,234773,234774,234775,234776,234777,234788,234791,234792,234793,234794,234795,234796,234798,234799,234801,234802,234804,234805,234806,234807,234808,234811,234814,234823,234824,234828,234830,234831,234835,234836,234839,234840,234841,234842,234843,234844,234845,234846,234847,234848,234852,234858,234859,234861,234862,234863,234864,234866,234869,234870,234871,234872,234873,234874,234875,234876,234877,234878,234879,234880,234882,234884,234886,234887,234888,234889,234891,234893,234895,234897,234898,234901,234902,234904,234906,234907,234909,234910,234911,234912,234913,234914,234917,234918,234919,234920,234921,234922,234923,234924,234925,234926,234928,234929,234930,234931,234932,234933,234934,234935,234936,234938,234939,234940,234941,234942,234943,234945,234946,234947,234949,234950,234951,234952,234953,234955,234956,234957,234958,234959,234960,234961,234962,234964,234971,234975,235005,235017,235034,235038,235040,235042,235043,235045,235046,235050,235052,235055,235056,235058,235059,235062,235065,235066,235069,235070,235071,235074,235083,235085,235086,235093,235096,235097,235099,235103,235105,235146,235168,235171,235172,235174,235176,235178,235181,235183,235184,235185,235186,235187,235189,235190,235191,235192,235193,235194,235195,235196,235198,235199,235201,235202,235203,235204,235205,235206,235207,235208,235209,235210,235211,235212,235213,235214,235215,235216,235218,235220,235223,235225,235229,235230,235231,235233,235234,235236,235237,235238,235239,235243,235244,235245,235246,235247,235252,235253,235254);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234273 AND `id` = 38753; -- = TDB 393987 (0.0 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 235047 AND `id` = 38753; -- = TDB 393546 (0.1 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 235047;
DELETE FROM `waypoint_data` WHERE `id` = 235047 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 235249 AND `id` = 38753; -- = TDB 393618 (0.3 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 235249;
DELETE FROM `waypoint_data` WHERE `id` = 235249 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234730 AND `id` = 38753; -- = TDB 393732 (0.4 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233409 AND `id` = 38753; -- = TDB 393986 (0.4 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 235228 AND `id` = 38753; -- = TDB 393593 (0.4 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234168 AND `id` = 38753; -- = TDB 393984 (0.4 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234233 AND `id` = 38753; -- = TDB 393909 (0.4 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234905 AND `id` = 38753; -- = TDB 393722 (0.5 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 235182 AND `id` = 38753; -- = TDB 393720 (0.6 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234147 AND `id` = 38753; -- = TDB 393727 (0.6 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234203 AND `id` = 38753; -- = TDB 393914 (0.8 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233402 AND `id` = 38753; -- = TDB 393700 (0.8 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234159 AND `id` = 38753; -- = TDB 393692 (0.9 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234401 AND `id` = 38753; -- = TDB 393993 (0.9 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234948 AND `id` = 38753; -- = TDB 393679 (1.0 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 235082 AND `id` = 38753; -- = TDB 393661 (1.0 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 235082;
DELETE FROM `waypoint_data` WHERE `id` = 235082 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234380 AND `id` = 38753; -- = TDB 393752 (1.0 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234915 AND `id` = 38753; -- = TDB 393724 (1.1 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234726 AND `id` = 38753; -- = TDB 393906 (1.1 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234238 AND `id` = 38753; -- = TDB 393992 (1.1 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234890 AND `id` = 38753; -- = TDB 393872 (1.1 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234395 AND `id` = 38753; -- = TDB 393753 (1.1 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234294 AND `id` = 38753; -- = TDB 393998 (1.2 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234354 AND `id` = 38753; -- = TDB 393985 (1.2 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234916 AND `id` = 38753; -- = TDB 393994 (1.3 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234378 AND `id` = 38753; -- = TDB 393733 (1.4 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234378;
DELETE FROM `waypoint_data` WHERE `id` = 234378 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233793 AND `id` = 38753; -- = TDB 393580 (1.4 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 233793;
DELETE FROM `waypoint_data` WHERE `id` = 233793 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234066 AND `id` = 38753; -- = TDB 393896 (1.5 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234732 AND `id` = 38753; -- = TDB 393852 (1.5 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234732;
DELETE FROM `waypoint_data` WHERE `id` = 234732 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234829 AND `id` = 38753; -- = TDB 393868 (1.5 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233799 AND `id` = 38753; -- = TDB 393583 (1.6 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 233799;
DELETE FROM `waypoint_data` WHERE `id` = 233799 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234137 AND `id` = 38753; -- = TDB 393912 (1.6 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234214 AND `id` = 38753; -- = TDB 393701 (1.6 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234034 AND `id` = 38753; -- = TDB 393711 (1.6 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234295 AND `id` = 38753; -- = TDB 393991 (1.6 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 235077 AND `id` = 38753; -- = TDB 393602 (1.6 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 235077;
DELETE FROM `waypoint_data` WHERE `id` = 235077 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 235054 AND `id` = 38753; -- = TDB 393591 (1.7 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 235054;
DELETE FROM `waypoint_data` WHERE `id` = 235054 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234400 AND `id` = 38753; -- = TDB 393802 (1.7 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234195 AND `id` = 38753; -- = TDB 393845 (1.8 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234881 AND `id` = 38753; -- = TDB 393840 (1.8 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234115 AND `id` = 38753; -- = TDB 393801 (1.8 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234894 AND `id` = 38753; -- = TDB 393798 (1.9 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234833 AND `id` = 38753; -- = TDB 393854 (1.9 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234833;
DELETE FROM `waypoint_data` WHERE `id` = 234833 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 235248 AND `id` = 38753; -- = TDB 393625 (1.9 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 235248;
DELETE FROM `waypoint_data` WHERE `id` = 235248 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 235037 AND `id` = 38753; -- = TDB 393530 (1.9 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234089 AND `id` = 38753; -- = TDB 393750 (2.0 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234089;
DELETE FROM `waypoint_data` WHERE `id` = 234089 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234334 AND `id` = 38753; -- = TDB 393794 (2.0 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234334;
DELETE FROM `waypoint_data` WHERE `id` = 234334 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234193 AND `id` = 38753; -- = TDB 393862 (2.0 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233131 AND `id` = 38753; -- = TDB 393982 (2.1 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234337 AND `id` = 38753; -- = TDB 393762 (2.1 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234337;
DELETE FROM `waypoint_data` WHERE `id` = 234337 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234797 AND `id` = 38753; -- = TDB 393880 (2.1 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234797;
DELETE FROM `waypoint_data` WHERE `id` = 234797 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234140 AND `id` = 38753; -- = TDB 393894 (2.1 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234052 AND `id` = 38753; -- = TDB 393775 (2.1 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234052;
DELETE FROM `waypoint_data` WHERE `id` = 234052 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234124 AND `id` = 38753; -- = TDB 393913 (2.2 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 235090 AND `id` = 38753; -- = TDB 393613 (2.2 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234082 AND `id` = 38753; -- = TDB 393893 (2.2 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234745 AND `id` = 38753; -- = TDB 393920 (2.2 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234094 AND `id` = 38753; -- = TDB 393693 (2.2 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234094;
DELETE FROM `waypoint_data` WHERE `id` = 234094 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233865 AND `id` = 38753; -- = TDB 393621 (2.3 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 233865;
DELETE FROM `waypoint_data` WHERE `id` = 233865 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 235173 AND `id` = 38753; -- = TDB 393729 (2.3 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234771 AND `id` = 38753; -- = TDB 393922 (2.3 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234316 AND `id` = 38753; -- = TDB 393715 (2.3 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234316;
DELETE FROM `waypoint_data` WHERE `id` = 234316 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 235048 AND `id` = 38753; -- = TDB 393559 (2.3 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 235048;
DELETE FROM `waypoint_data` WHERE `id` = 235048 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234212 AND `id` = 38753; -- = TDB 393747 (2.3 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234157 AND `id` = 38753; -- = TDB 393757 (2.3 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234205 AND `id` = 38753; -- = TDB 393905 (2.3 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234022 AND `id` = 38753; -- = TDB 393811 (2.3 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234022;
DELETE FROM `waypoint_data` WHERE `id` = 234022 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234317 AND `id` = 38753; -- = TDB 393980 (2.5 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234381 AND `id` = 38753; -- = TDB 393703 (2.5 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233859 AND `id` = 38753; -- = TDB 393640 (2.5 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 233859;
DELETE FROM `waypoint_data` WHERE `id` = 233859 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234350 AND `id` = 38753; -- = TDB 393870 (2.5 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234076 AND `id` = 38753; -- = TDB 393765 (2.5 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234896 AND `id` = 38753; -- = TDB 393830 (2.5 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234896;
DELETE FROM `waypoint_data` WHERE `id` = 234896 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234023 AND `id` = 38753; -- = TDB 393804 (2.6 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 235094 AND `id` = 38753; -- = TDB 393635 (2.6 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 235094;
DELETE FROM `waypoint_data` WHERE `id` = 235094 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234132 AND `id` = 38753; -- = TDB 393910 (2.6 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234358 AND `id` = 38753; -- = TDB 393875 (2.6 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234837 AND `id` = 38753; -- = TDB 393878 (2.6 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234837;
DELETE FROM `waypoint_data` WHERE `id` = 234837 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 235078 AND `id` = 38753; -- = TDB 393599 (2.6 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 235078;
DELETE FROM `waypoint_data` WHERE `id` = 235078 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234723 AND `id` = 38753; -- = TDB 393814 (2.6 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234738 AND `id` = 38753; -- = TDB 393772 (2.7 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234809 AND `id` = 38753; -- = TDB 393903 (2.7 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234892 AND `id` = 38753; -- = TDB 393699 (2.7 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234883 AND `id` = 38753; -- = TDB 393837 (2.9 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234182 AND `id` = 38753; -- = TDB 393888 (2.9 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234293 AND `id` = 38753; -- = TDB 393760 (2.9 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234324 AND `id` = 38753; -- = TDB 393709 (3.0 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234129 AND `id` = 38753; -- = TDB 393800 (3.0 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 235197 AND `id` = 38753; -- = TDB 393688 (3.0 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234740 AND `id` = 38753; -- = TDB 393867 (3.0 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234954 AND `id` = 38753; -- = TDB 393780 (3.1 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233845 AND `id` = 38753; -- = TDB 393610 (3.1 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234715 AND `id` = 38753; -- = TDB 393881 (3.1 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 235251 AND `id` = 38753; -- = TDB 393615 (3.1 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 235251;
DELETE FROM `waypoint_data` WHERE `id` = 235251 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234224 AND `id` = 38753; -- = TDB 393787 (3.1 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234339 AND `id` = 38753; -- = TDB 393726 (3.2 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 235240 AND `id` = 38753; -- = TDB 393662 (3.2 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234385 AND `id` = 38753; -- = TDB 393795 (3.2 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 235091 AND `id` = 38753; -- = TDB 393608 (3.2 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 235091;
DELETE FROM `waypoint_data` WHERE `id` = 235091 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233851 AND `id` = 38753; -- = TDB 393646 (3.3 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 235051 AND `id` = 38753; -- = TDB 393554 (3.3 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234237 AND `id` = 38753; -- = TDB 393708 (3.3 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234721 AND `id` = 38753; -- = TDB 393805 (3.3 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 235232 AND `id` = 38753; -- = TDB 393592 (3.3 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 235232;
DELETE FROM `waypoint_data` WHERE `id` = 235232 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234059 AND `id` = 38753; -- = TDB 393883 (3.3 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233210 AND `id` = 38753; -- = TDB 393695 (3.4 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234175 AND `id` = 38753; -- = TDB 393683 (3.4 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234868 AND `id` = 38753; -- = TDB 393702 (3.4 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234755 AND `id` = 38753; -- = TDB 393921 (3.4 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233806 AND `id` = 38753; -- = TDB 393590 (3.4 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 235049 AND `id` = 38753; -- = TDB 393579 (3.5 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234768 AND `id` = 38753; -- = TDB 393744 (3.5 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234055 AND `id` = 38753; -- = TDB 393849 (3.5 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234189 AND `id` = 38753; -- = TDB 393835 (3.5 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234197 AND `id` = 38753; -- = TDB 393842 (3.5 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 235175 AND `id` = 38753; -- = TDB 393977 (3.6 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234300 AND `id` = 38753; -- = TDB 393779 (3.7 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234300;
DELETE FROM `waypoint_data` WHERE `id` = 234300 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 235073 AND `id` = 38753; -- = TDB 393611 (3.7 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234118 AND `id` = 38753; -- = TDB 393807 (3.7 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 235076 AND `id` = 38753; -- = TDB 393576 (3.8 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234937 AND `id` = 38753; -- = TDB 393721 (3.8 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234199 AND `id` = 38753; -- = TDB 393871 (3.8 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234349 AND `id` = 38753; -- = TDB 393793 (3.8 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234349;
DELETE FROM `waypoint_data` WHERE `id` = 234349 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234390 AND `id` = 38753; -- = TDB 393764 (3.8 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234335 AND `id` = 38753; -- = TDB 393823 (3.8 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234335;
DELETE FROM `waypoint_data` WHERE `id` = 234335 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 235235 AND `id` = 38753; -- = TDB 393609 (3.8 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 235235;
DELETE FROM `waypoint_data` WHERE `id` = 235235 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234019 AND `id` = 38753; -- = TDB 393978 (3.9 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234019;
DELETE FROM `waypoint_data` WHERE `id` = 234019 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233403 AND `id` = 38753; -- = TDB 393983 (3.9 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234834 AND `id` = 38753; -- = TDB 393843 (3.9 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234834;
DELETE FROM `waypoint_data` WHERE `id` = 234834 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234234 AND `id` = 38753; -- = TDB 393737 (3.9 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234769 AND `id` = 38753; -- = TDB 393838 (4.0 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234927 AND `id` = 38753; -- = TDB 393745 (4.0 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234106 AND `id` = 38753; -- = TDB 393689 (4.0 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 235226 AND `id` = 38753; -- = TDB 393799 (4.1 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234072 AND `id` = 38753; -- = TDB 393844 (4.1 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234865 AND `id` = 38753; -- = TDB 393694 (4.1 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234900 AND `id` = 38753; -- = TDB 393869 (4.1 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234717 AND `id` = 38753; -- = TDB 393865 (4.1 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234717;
DELETE FROM `waypoint_data` WHERE `id` = 234717 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234149 AND `id` = 38753; -- = TDB 393770 (4.1 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 235063 AND `id` = 38753; -- = TDB 393604 (4.1 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 235063;
DELETE FROM `waypoint_data` WHERE `id` = 235063 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 235067 AND `id` = 38753; -- = TDB 393588 (4.2 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234827 AND `id` = 38753; -- = TDB 393887 (4.2 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234860 AND `id` = 38753; -- = TDB 393788 (4.3 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234096 AND `id` = 38753; -- = TDB 393682 (4.4 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234851 AND `id` = 38753; -- = TDB 393918 (4.4 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234138 AND `id` = 38753; -- = TDB 393857 (4.4 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234045 AND `id` = 38753; -- = TDB 393850 (4.4 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234761 AND `id` = 38753; -- = TDB 393907 (4.4 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233811 AND `id` = 38753; -- = TDB 393594 (4.5 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 233811;
DELETE FROM `waypoint_data` WHERE `id` = 233811 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233408 AND `id` = 38753; -- = TDB 393680 (4.5 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234220 AND `id` = 38753; -- = TDB 393836 (4.5 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234387 AND `id` = 38753; -- = TDB 393763 (4.5 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234063 AND `id` = 38753; -- = TDB 393908 (4.6 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233822 AND `id` = 38753; -- = TDB 393598 (4.6 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233795 AND `id` = 38753; -- = TDB 393529 (4.7 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234126 AND `id` = 38753; -- = TDB 393866 (4.7 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 235080 AND `id` = 38753; -- = TDB 393597 (4.8 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 235080;
DELETE FROM `waypoint_data` WHERE `id` = 235080 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234384 AND `id` = 38753; -- = TDB 393741 (4.8 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234977 AND `id` = 38753; -- = TDB 393766 (4.8 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234356 AND `id` = 38753; -- = TDB 393746 (4.8 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234235 AND `id` = 38753; -- = TDB 393999 (4.9 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234085 AND `id` = 38753; -- = TDB 393898 (4.9 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234172 AND `id` = 38753; -- = TDB 393989 (5.0 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 235102 AND `id` = 38753; -- = TDB 393667 (5.0 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 235102;
DELETE FROM `waypoint_data` WHERE `id` = 235102 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234402 AND `id` = 38753; -- = TDB 393818 (5.1 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234733 AND `id` = 38753; -- = TDB 393851 (5.1 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234119 AND `id` = 38753; -- = TDB 393809 (5.2 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234103 AND `id` = 38753; -- = TDB 393769 (5.2 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 235008 AND `id` = 38753; -- = TDB 393773 (5.2 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234130 AND `id` = 38753; -- = TDB 393911 (5.2 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234838 AND `id` = 38753; -- = TDB 393833 (5.3 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234838;
DELETE FROM `waypoint_data` WHERE `id` = 234838 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234899 AND `id` = 38753; -- = TDB 393712 (5.3 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234102 AND `id` = 38753; -- = TDB 393812 (5.4 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234812 AND `id` = 38753; -- = TDB 393884 (5.4 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233791 AND `id` = 38753; -- = TDB 393567 (5.4 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234725 AND `id` = 38753; -- = TDB 393858 (5.5 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234068 AND `id` = 38753; -- = TDB 393897 (5.6 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233833 AND `id` = 38753; -- = TDB 393595 (5.7 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 233833;
DELETE FROM `waypoint_data` WHERE `id` = 233833 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234098 AND `id` = 38753; -- = TDB 393697 (5.7 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234908 AND `id` = 38753; -- = TDB 393738 (5.8 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234020 AND `id` = 38753; -- = TDB 393808 (5.9 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234885 AND `id` = 38753; -- = TDB 393704 (5.9 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234148 AND `id` = 38753; -- = TDB 393755 (6.0 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234041 AND `id` = 38753; -- = TDB 393735 (6.0 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234041;
DELETE FROM `waypoint_data` WHERE `id` = 234041 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234822 AND `id` = 38753; -- = TDB 393698 (6.0 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234944 AND `id` = 38753; -- = TDB 393736 (6.0 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234046 AND `id` = 38753; -- = TDB 393856 (6.0 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234173 AND `id` = 38753; -- = TDB 393719 (6.2 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234092 AND `id` = 38753; -- = TDB 393731 (6.2 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233211 AND `id` = 38753; -- = TDB 393684 (6.3 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234903 AND `id` = 38753; -- = TDB 393716 (6.3 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234191 AND `id` = 38753; -- = TDB 393889 (6.3 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 233209 AND `id` = 38753; -- = TDB 393690 (6.3 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234086 AND `id` = 38753; -- = TDB 393916 (6.4 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234217 AND `id` = 38753; -- = TDB 393820 (6.5 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 235179 AND `id` = 38753; -- = TDB 393981 (6.6 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234321 AND `id` = 38753; -- = TDB 393825 (6.6 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234981 AND `id` = 38753; -- = TDB 393832 (6.6 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234048 AND `id` = 38753; -- = TDB 393860 (6.7 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 233825 AND `id` = 38753; -- = TDB 393587 (6.7 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234109 AND `id` = 38753; -- = TDB 393792 (6.7 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 235222 AND `id` = 38753; -- = TDB 393600 (6.8 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 235106 AND `id` = 38753; -- = TDB 393645 (6.9 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 235180 AND `id` = 38753; -- = TDB 393796 (6.9 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234025 AND `id` = 38753; -- = TDB 393810 (7.0 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234141 AND `id` = 38753; -- = TDB 393904 (7.2 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234327 AND `id` = 38753; -- = TDB 393839 (7.3 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 234327;
DELETE FROM `waypoint_data` WHERE `id` = 234327 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234772 AND `id` = 38753; -- = TDB 393841 (7.4 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 235241 AND `id` = 38753; -- = TDB 393660 (7.4 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234383 AND `id` = 38753; -- = TDB 393758 (7.5 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234061 AND `id` = 38753; -- = TDB 393892 (7.6 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234722 AND `id` = 38753; -- = TDB 393975 (7.6 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 235087 AND `id` = 38753; -- = TDB 393612 (7.7 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 235092 AND `id` = 38753; -- = TDB 393659 (7.7 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234476 AND `id` = 38753; -- = TDB 393723 (7.8 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234397 AND `id` = 38753; -- = TDB 393756 (7.8 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234800 AND `id` = 38753; -- = TDB 393917 (7.8 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 235242 AND `id` = 38753; -- = TDB 393663 (7.9 yd)
UPDATE `creature_addon` SET `path_id` = 0 WHERE `guid` = 235242;
DELETE FROM `waypoint_data` WHERE `id` = 235242 AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234087 AND `id` = 38753; -- = TDB 393861 (7.9 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 234346 AND `id` = 38753; -- = TDB 393707 (7.9 yd)
UPDATE `creature` SET `phaseMask` = 8192, `wander_distance` = 10, `MovementType` = 1, `spawntimesecs` = 120 WHERE `guid` = 234867 AND `id` = 38753; -- = TDB 393713 (8.0 yd)
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 3153605 AND 3153661;
DELETE FROM `creature` WHERE `guid` BETWEEN 3153605 AND 3153661;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
  (3153605,38753,648,4720,4873,1,8192,0,962.102,2299.19,7.75091,2.29192,120,0,0), -- TDB 1210 393525
  (3153606,38753,648,4720,4873,1,8192,0,991.753,2302.06,8.58876,2.68974,120,0,0), -- TDB 1210 393550
  (3153607,38753,648,4720,4720,1,8192,0,1218.73,2229.26,43.9039,2.52543,120,10,1), -- TDB 1210 393607
  (3153608,38753,648,4720,4720,1,8192,0,1245.99,2203.2,61.7864,2.67046,120,10,1), -- TDB 1210 393616
  (3153609,38753,648,4720,4720,1,8192,0,1270.83,2192.31,74.5183,2.67008,120,10,1), -- TDB 1210 393622
  (3153610,38753,648,4720,4720,1,8192,0,1316.6,2165.8,98.9874,2.62681,120,10,1), -- TDB 1210 393628
  (3153611,38753,648,4720,4720,1,8192,0,1344.09,2156.2,113.467,2.54871,120,10,1), -- TDB 1210 393639
  (3153612,38753,648,4720,4720,1,8192,0,1237.63,2201.5,61.4043,2.28921,120,10,1), -- TDB 1210 393641
  (3153613,38753,648,4720,4720,1,8192,0,1241.82,2198.41,63.6211,2.65698,120,0,0), -- TDB 1210 393664
  (3153614,38753,648,4720,4720,1,8192,0,1330.96,2166.42,104.569,3.18287,120,0,0), -- TDB 1210 393669
  (3153615,38753,648,4720,4899,1,8192,0,1501.15,1961.8,241.49,3.67163,120,10,1), -- TDB 1210 393678
  (3153616,38753,648,4720,4899,1,8192,0,1489.05,1917.29,244.732,4.00789,120,0,0), -- TDB 1210 393686
  (3153617,38753,648,4720,4899,1,8192,0,1485.28,1925.04,242.678,2.31406,120,0,0), -- TDB 1210 393691
  (3153618,38753,648,4720,4903,1,8192,0,1525.27,1905.98,248.163,5.49779,120,0,0), -- TDB 1210 393706
  (3153619,38753,648,4720,4903,1,8192,0,1558.39,1876.93,257.915,0.810688,120,10,1), -- TDB 1210 393710
  (3153620,38753,648,4720,4903,1,8192,0,1445.22,1854.68,285.617,4.05717,120,10,1), -- TDB 1210 393717
  (3153621,38753,648,4720,4903,1,8192,0,1433.33,1833.33,268.35,3.14159,120,0,0), -- TDB 1210 393728
  (3153622,38753,648,4720,4903,1,8192,0,1588.23,1889.77,270.59,4.48391,120,10,1), -- TDB 1210 393739
  (3153623,38753,648,4720,4903,1,8192,0,1604.67,1910.07,284.179,4.42819,120,10,1), -- TDB 1210 393742
  (3153624,38753,648,4720,4903,1,8192,0,1613.63,1883.29,288.72,3.67297,120,10,1), -- TDB 1210 393743
  (3153625,38753,648,4720,4903,1,8192,0,1511.01,1802.95,270.118,5.46532,120,0,0), -- TDB 1210 393748
  (3153626,38753,648,4720,4903,1,8192,0,1512.51,1795.98,271.354,3.91042,120,0,0), -- TDB 1210 393749
  (3153627,38753,648,4720,4903,1,8192,0,1487.2,1786.31,280.048,4.57089,120,10,1), -- TDB 1210 393751
  (3153628,38753,648,4720,4903,1,8192,0,1407.75,1825.35,315.345,4.68244,120,10,1), -- TDB 1210 393754
  (3153629,38753,648,4720,4901,1,8192,0,1539.11,1716.84,277.485,3.02802,120,10,1), -- TDB 1210 393790
  (3153630,38753,648,4720,4901,1,8192,0,1605.18,1830.07,269.766,2.3813,120,10,1), -- TDB 1210 393803
  (3153631,38753,648,4720,4901,1,8192,0,1628.28,1783.92,281.616,3.11426,120,10,1), -- TDB 1210 393806
  (3153632,38753,648,4720,4903,1,8192,0,1642.33,1751.75,284.109,6.10648,120,10,1), -- TDB 1210 393815
  (3153633,38753,648,4720,4903,1,8192,0,1566.27,1690.12,283.209,3.63157,120,10,1), -- TDB 1210 393816
  (3153634,38753,648,4720,4903,1,8192,0,1660.09,1787.86,293.954,4.66648,120,10,1), -- TDB 1210 393817
  (3153635,38753,648,4720,4903,1,8192,0,1550.77,1673.46,282.226,4.71894,120,10,1), -- TDB 1210 393821
  (3153636,38753,648,4720,4903,1,8192,0,1516.7,1682.84,281.398,0.117813,120,0,0), -- TDB 1210 393822
  (3153637,38753,648,4720,4903,1,8192,0,1504.17,1670.83,281.253,4.23814,120,0,0), -- TDB 1210 393824
  (3153638,38753,648,4720,4903,1,8192,0,1477.04,1673.15,280.15,2.40246,120,0,0), -- TDB 1210 393827
  (3153639,38753,648,4720,4901,1,8192,0,1425.83,1693.32,288.737,1.61768,120,10,1), -- TDB 1210 393829
  (3153640,38753,648,4720,4901,1,8192,0,1402.34,1755.25,298.77,0.667725,120,10,1), -- TDB 1210 393834
  (3153641,38753,648,4720,4901,1,8192,0,1401.15,1675.14,296.048,5.16822,120,10,1), -- TDB 1210 393846
  (3153642,38753,648,4720,4901,1,8192,0,1415.55,1654.03,286.57,1.8224,120,10,1), -- TDB 1210 393848
  (3153643,38753,648,4720,4901,1,8192,0,1367.21,1708.72,309.017,3.61834,120,10,1), -- TDB 1210 393853
  (3153644,38753,648,4720,4901,1,8192,0,1381.89,1776.25,319.431,4.07289,120,10,1), -- TDB 1210 393855
  (3153645,38753,648,4720,4901,1,8192,0,1365.6,1699.91,310.032,3.1289,120,10,1), -- TDB 1210 393859
  (3153646,38753,648,4720,4901,1,8192,0,1414.31,1601.66,288.161,0.924563,120,10,1), -- TDB 1210 393864
  (3153647,38753,648,4720,4901,1,8192,0,1450,1600,280.575,3.12282,120,0,0), -- TDB 1210 393873
  (3153648,38753,648,4720,4901,1,8192,0,1555.05,1650.75,277.877,5.34808,120,10,1), -- TDB 1210 393874
  (3153649,38753,648,4720,4901,1,8192,0,1460.56,1572.03,279.61,5.72417,120,10,1), -- TDB 1210 393879
  (3153650,38753,648,4720,4901,1,8192,0,1350.01,1654.5,302.873,1.94169,120,10,1), -- TDB 1210 393882
  (3153651,38753,648,4720,4901,1,8192,0,1405.3,1574.47,292.886,5.44876,120,10,1), -- TDB 1210 393891
  (3153652,38753,648,4720,4901,1,8192,0,1370.99,1586.14,295.981,0.154876,120,10,1), -- TDB 1210 393895
  (3153653,38753,648,4720,4901,1,8192,0,1333.94,1665.72,308.422,2.22465,120,10,1), -- TDB 1210 393899
  (3153654,38753,648,4720,4901,1,8192,0,1320.91,1582.12,306.55,0,120,0,0), -- TDB 1210 393915
  (3153655,38753,648,4720,4901,1,8192,0,1309.2,1620.15,314.484,2.1764,120,10,1), -- TDB 1210 393919
  (3153656,38753,648,4720,4903,1,8192,0,1350.64,1526.62,306.391,1.55771,120,0,0), -- TDB 1210 393923
  (3153657,38753,648,4720,4903,1,8192,0,1324.05,1547.6,314.004,5.29118,120,0,0), -- TDB 1210 393924
  (3153658,38753,648,4720,4903,1,8192,0,1349.46,1519.19,307.042,1.4789,120,0,0), -- TDB 1210 393928
  (3153659,38753,648,4720,4903,1,8192,0,1358.07,1503.56,306.692,5.25164,120,0,0), -- TDB 1210 393933
  (3153660,38753,648,4720,4899,1,8192,0,1514.29,1752.49,280.423,3.93804,120,0,0), -- TDB 1210 393996
  (3153661,38753,648,4720,4899,1,8192,0,1493.17,1754.23,286.088,5.62582,120,0,0); -- TDB 1210 393997
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`StandState`,`AnimTier`,`VisFlags`,`SheathState`,`PvPFlags`,`emote`,`auras`) VALUES
  (3153605,0,0,0,0,0,1,0,0,'71333'),
  (3153606,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153607,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153608,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153609,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153610,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153611,0,0,0,0,0,1,0,0,'72866'),
  (3153612,0,0,0,0,0,1,0,0,'72866'),
  (3153613,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153614,0,0,0,0,0,1,0,0,'72866'),
  (3153615,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153616,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153617,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153618,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153619,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153620,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153621,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153622,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153623,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153624,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153625,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153626,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153627,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153628,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153629,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153630,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153631,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153632,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153633,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153634,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153635,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153636,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153637,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153638,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153639,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153640,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153641,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153642,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153643,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153644,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153645,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153646,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153647,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153648,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153649,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153650,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153651,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153652,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153653,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153654,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153655,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153656,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153657,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153658,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153659,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153660,0,0,0,0,0,1,0,0,'72866 72778'),
  (3153661,0,0,0,0,0,1,0,0,'72866 72778');
-- kept rows whose addon auras differ from their retail spot's (TDB creature_addon)
UPDATE `creature_addon` SET `auras` = '72778 72866' WHERE `guid` IN (234294,234295,234354,234356,234380,234381,234384,234390,234397,234401,234402,234881);
UPDATE `creature_addon` SET `auras` = '72866' WHERE `guid` IN (233851,233859,234168,234273,234317,235094,235106);
DELETE FROM `creature_addon` WHERE `guid` IN (235051);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`StandState`,`AnimTier`,`VisFlags`,`SheathState`,`PvPFlags`,`emote`,`auras`) VALUES
  (235051,0,0,0,0,0,1,0,0,'72778 72866');

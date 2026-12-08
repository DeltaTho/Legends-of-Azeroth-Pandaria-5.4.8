-- Azshara (zone 16): doubled creature spawns. 584 spawns deleted, 2 moved.
-- The zone carries stacked copies of one layout (the same mob 0-16 yd from its twin). Sourced: zone-quest-pass
-- doubles.py against the TDB 12.1.0 and 4.4.2 creature rows of the zone (635 delete and 2 move proposals), each judged
-- per guid in internal notes F-duplicate-dispositions.md: a copy is deleted unless it walks a patrol route
-- its twin does not, holds a retail spot or herd place nobody else holds, is a scripted actor, or is needed for the
-- kill count of a zone quest. 579 proposals are deleted here; 56 are kept (22 herd, 14 quest density, 5 patrol,
-- 2 scripted actors, the 12 Runestone Bunnies 36843 of 14485 and the parked Velocistar 243938 of 14422). Ours: of the
-- Velocistar pair the bobbing launch fragment 243824 (path 243824) is the one deleted.
-- Not doubles.py proposals (it compares spawn points): the eight Skychaser Hippogryphs 36852 are four routes imported
-- twice. Paths 237230/241660 (27 points), 237232/241662 (25), 237234/241656 (21) and 237236/241658 (17) are the same
-- points, delays and flags, and the two copies only start at different places of the loop, each a few yards off the
-- route like a sniff snapshot, not spaced on purpose. Both TDBs have four. The later import 241656, 241658, 241660 and
-- 241662 goes with its creature_addon rows and paths; 237230, 237232, 237234 and 237236 stay.
-- Kept for a quest until the summons exist: Talrendis Raider 35177 x30 (14146 needs 20), Talrendis Sniper 35149 x8.
-- Deleted, by entry:
--  6827 Strand Crab x41; 8761 Mosshoof Courser x41; 6375 Thunderhead Hippogryph x40; 6196 Spitelash Myrmidon x33;
--  35177 Talrendis Raider x25; 35245 Greystone Basilisk x21; 37741 Bilgewater Seal x21;
--  35096 Weakened Mosshoof Stag x20; 35312 Talrendis Saboteur x20; 6352 Coralshell Lurker x17;
--  36015 Blackmaw Pathfinder x16; 35466 Restless Spirit x14; 42646 AWOL Grunt x14; 7885 Spitelash Battlemaster x13;
--  36816 Talrendis Defender x13; 36131 Vile Splash x12; 36936 Mountainfoot Grunt x12;
--  36147 Static-Charged Hippogryph x11; 36295 Arcane Detonation x11; 721 Rabbit x10; 6370 Makrinni Scrabbler x10;
--  35111 Runaway Shredder x9; 6350 Makrinni Razorclaw x8; 7886 Spitelash Enchantress x8;
--  36592 Apprentice Investigator x8; 1412 Squirrel x7; 49773 Robo-Chick x7; 36012 Blackmaw Shaman x6;
--  36611 Talrendis Biologist x6; 6200 Legashi Satyr x5; 8764 Mistwing Ravager x5; 36593 Apprentice Illuminator x5;
--  42775 Bilgewater Dockworker x5; 17467 Skunk x4; 35095 Talrendis Scout x4; 35831 Spitelash Stormfury x4;
--  36304 Mistwing Cliffdweller x4; 36868 Enslaved Son of Arkkoroc x4; 36914 Talrendis Sentinel x4;
--  42777 Bilgewater Foreman x4; 6201 Legashi Rogue x3; 35134 Azshara Land Mine Bunny x3;
--  35190 Orgrimmar Gatekeeper x3; 35257 Mountainfoot Miner x3; 35832 Spitelash Seacaller x3; 36437 Rocketway Rat x3;
--  36815 Valormok Grunt x3; 42836 Bilgewater Mechanic x3; 36013 Blackmaw Warrior x2; 36025 Secret Lab Fires x2;
--  36849 Talrendis Lorekeeper x2; 42647 Axebite Warrior x2; 43091 Totally Generic Bunny (Phase 2) x2;
--  49774 Rabid Nut Varmint 5000 x2; 52018 Palace Mook x2; 4075 Rat x1; 4076 Roach x1; 6193 Spitelash Screamer x1;
--  6372 Makrinni Snapclaw x1; 35149 Talrendis Sniper x1; 35563 Mennar Defender x1; 35584 Imp Desecrator x1;
--  35833 Spitelash Priestess x1; 36061 Research Intern x1; 36157 Mutant Tentacle x1; 36527 The Velocistar x1;
--  36654 Dave's Big Giant Industrial Light and Magic Bunny x1; 36660 Talrendis Marksman x1; 36800 Cover Bunny x1;
--  36850 Talrendis Skychaser x1; 36852 Skychaser Hippogryph x4; 36937 Airborne Priest x1; 37002 Cliff Crasher x1; 37010 Artillery Technician x1;
--  37140 Airborne Priest x1; 48341 Goblin Cocktail x1
-- Rows that go with them (100 creature_addon rows, 67 waypoint paths); the other deletes are guards.
DROP TEMPORARY TABLE IF EXISTS `tmp_az_f_dbl`;
CREATE TEMPORARY TABLE `tmp_az_f_dbl` (`guid` INT UNSIGNED NOT NULL PRIMARY KEY, `id` INT UNSIGNED NOT NULL);
INSERT INTO `tmp_az_f_dbl` (`guid`,`id`) VALUES
  (194742,42836),(194745,42836),(194898,42647),(194903,42647),(194904,42775),(194909,42775),(194913,42775),(195169,42775),
  (195467,37741),(195548,37741),(195557,37741),(195567,37741),(195580,6827),(195620,36304),(195651,6352),(195652,37741),
  (195655,6350),(195665,37741),(195702,42777),(195709,42646),(195710,36304),(195718,36437),(195722,42777),(195730,42646),
  (195732,42646),(195735,42646),(195736,42646),(195737,42777),(195738,42646),(195799,6352),(195801,6827),(195802,6827),
  (195829,37741),(195837,35111),(195856,35111),(195872,35096),(195873,35096),(195876,35096),(195877,35096),(195878,35096),
  (195880,35096),(195890,35096),(237157,36654),(237637,36816),(237701,36816),(237703,36914),(237704,36816),(237739,36914),
  (237854,36849),(237855,36849),(237875,36914),(237907,36914),(241610,37002),(241613,36816),(241654,36815),(241655,36815),
  (241656,36852),(241658,36852),(241659,36850),(241660,36852),(241662,36852),(241664,6827),(241701,36815),(241705,8761),(241775,8761),(241792,6375),(241793,8761),(241794,8761),
  (241803,36816),(241811,8761),(241814,6827),(241820,6352),(241822,6827),(241823,6352),(241833,49773),(241848,721),
  (241854,6827),(241857,6827),(241867,6827),(241868,6827),(241869,6827),(241872,6827),(241873,6827),(241893,6827),
  (241904,17467),(241906,6827),(241914,1412),(241915,6827),(241918,6827),(241924,6375),(241936,36816),(241937,721),
  (241943,36015),(241954,35257),(241959,17467),(241964,8761),(241986,7886),(241993,36015),(242002,35312),(242004,35312),
  (242010,35257),(242041,35190),(242043,6196),(242044,6196),(242054,36012),(242056,36015),(242058,7886),(242106,35190),
  (242116,35096),(242131,35111),(242136,36936),(242143,36015),(242152,6196),(242153,6196),(242173,35245),(242184,35466),
  (242192,35190),(242209,6196),(242234,35096),(242236,35111),(242238,35111),(242240,35245),(242246,35245),(242249,35312),
  (242250,35312),(242254,35312),(242259,35312),(242266,35312),(242268,35245),(242269,35312),(242272,35245),(242275,35245),
  (242278,35257),(242289,35096),(242293,35177),(242295,35177),(242296,35177),(242297,35177),(242298,35177),(242299,35177),
  (242300,35177),(242301,35177),(242302,35177),(242303,35177),(242304,35177),(242306,35177),(242309,35177),(242321,35096),
  (242322,35096),(242334,35245),(242336,35245),(242339,35245),(242345,35245),(242355,1412),(242360,36936),(242369,35149),
  (242380,35111),(242386,36936),(242391,35177),(242392,35177),(242402,35177),(242409,35177),(242410,35177),(242411,35177),
  (242414,35177),(242418,35177),(242419,35177),(242420,35095),(242422,35177),(242424,35177),(242426,36936),(242429,35177),
  (242431,35095),(242438,7885),(242450,35111),(242456,36816),(242457,36816),(242458,35095),(242479,7886),(242482,7885),
  (242501,35096),(242519,35096),(242522,35245),(242527,35245),(242530,35245),(242532,35245),(242533,35245),(242535,35245),
  (242537,35096),(242546,36936),(242559,35245),(242562,36936),(242563,36936),(242564,35312),(242567,36936),(242569,35312),
  (242571,35312),(242574,35245),(242576,35312),(242578,36936),(242583,35312),(242585,35312),(242586,35312),(242592,36936),
  (242597,36936),(242598,36936),(242600,35312),(242605,35312),(242606,35245),(242609,35312),(242631,6196),(242634,6196),
  (242657,35245),(242659,35245),(242667,35312),(242669,35312),(242673,36868),(242686,35134),(242688,35134),(242705,7886),
  (242707,35134),(242711,36015),(242714,36015),(242726,6196),(242727,6196),(242728,6196),(242729,6196),(242731,6196),
  (242734,6196),(242736,6196),(242737,6196),(242738,6196),(242739,6196),(242741,6196),(242742,6196),(242743,6196),
  (242744,6196),(242748,6196),(242755,6196),(242756,6196),(242758,6196),(242760,6196),(242761,6196),(242762,6196),
  (242763,6196),(242764,6196),(242765,6196),(242794,36816),(242795,36816),(242796,36816),(242798,36816),(242803,6193),
  (242809,36816),(242811,36868),(242814,7886),(242817,7885),(242843,52018),(242857,6352),(242885,6827),(242912,36800),
  (242914,6827),(242923,6827),(242925,6827),(242926,6827),(242932,6827),(242940,6827),(242941,6827),(242944,6827),
  (242955,7885),(242956,6352),(242965,7885),(242974,7885),(242975,7885),(242978,7885),(242989,7885),(242990,7885),
  (243019,7886),(243023,7886),(243024,7885),(243025,7885),(243028,7886),(243035,6375),(243036,8761),(243087,48341),
  (243121,8764),(243122,36025),(243127,35563),(243133,36437),(243143,721),(243144,49773),(243166,36025),(243175,36437),
  (243181,35831),(243208,1412),(243237,49774),(243261,6827),(243411,6827),(243480,17467),(243516,49773),(243570,1412),
  (243618,52018),(243641,35096),(243644,36147),(243679,721),(243725,36147),(243732,35466),(243745,36147),(243747,36304),
  (243755,35831),(243757,35832),(243768,36147),(243777,35111),(243778,35111),(243780,8761),(243781,36868),(243782,36868),
  (243783,721),(243784,35466),(243794,35096),(243814,6196),(243815,6196),(243824,36527),(243837,35584),(243845,35466),
  (243860,35466),(243864,35466),(243868,35466),(243872,35095),(243873,35466),(243875,35466),(243876,35466),(243879,35096),
  (243881,35096),(243884,35466),(243887,35466),(243888,35466),(243889,35466),(243897,36147),(243901,43091),(243903,43091),
  (243907,36304),(243925,36157),(243937,36147),(243941,36147),(243945,36061),(243957,36147),(243959,36147),(243964,36147),
  (243965,36147),(243978,35832),(243981,35831),(243989,35833),(243991,35831),(243992,35832),(243995,6370),(244009,6370),
  (244012,6352),(244023,37741),(244026,6350),(244029,6352),(244031,6350),(244049,6350),(244052,37741),(244062,37741),
  (244067,37741),(244113,37741),(244117,6352),(244118,37741),(244140,6827),(244141,6350),(244145,42836),(244154,42775),
  (244164,6352),(244170,6352),(244183,37741),(244184,6350),(244187,37741),(244192,37741),(244193,6370),(244194,6352),
  (244200,37741),(244203,37741),(244207,37741),(244209,37741),(244229,42646),(244230,37741),(244233,42646),(244234,42646),
  (244235,42646),(244237,42646),(244244,37010),(244248,37140),(244250,42777),(244252,42646),(244253,42646),(244254,42646),
  (244273,7885),(244288,6375),(244292,6350),(244294,6375),(244297,8761),(244305,6352),(244309,8761),(244314,6375),
  (244316,8761),(244326,8761),(244327,8761),(244328,8761),(244333,6375),(244338,8761),(244343,6375),(244352,721),
  (244360,721),(244383,4075),(244386,721),(244387,1412),(244393,1412),(244398,36611),(244400,6375),(244402,36015),
  (244414,8761),(244422,36015),(244428,8761),(244438,6375),(244442,49773),(244456,6375),(244457,6375),(244458,6375),
  (244460,6375),(244463,36611),(244464,36592),(244465,36611),(244468,36611),(244471,36611),(244478,36015),(244479,36015),
  (244487,36013),(244489,6375),(244493,36592),(244497,6375),(244498,6375),(244499,6375),(244505,36015),(244527,6375),
  (244530,6375),(244537,36015),(244538,6375),(244543,36611),(244553,36592),(244554,36593),(244558,36592),(244564,8761),
  (244567,6375),(244569,36593),(244579,36592),(244580,36593),(244586,36012),(244597,36012),(244598,36015),(244599,36012),
  (244601,36012),(244604,36013),(244605,36012),(244626,8764),(244634,8761),(244635,8761),(244661,6375),(244683,8761),
  (244704,8761),(244718,6350),(244726,8761),(244728,36015),(244729,36131),(244744,8761),(244745,8761),(244747,8761),
  (244752,6827),(244761,6375),(244763,8761),(244764,8761),(244768,6352),(244772,49773),(244775,6352),(244777,6827),
  (244785,6370),(244791,6370),(244806,49773),(244817,6827),(244839,6827),(244849,6827),(244857,1412),(244858,49773),
  (244861,6827),(244876,721),(244884,6827),(244902,6827),(244904,17467),(244913,6827),(244925,721),(244926,36015),
  (244929,8761),(244931,8761),(244933,6375),(244935,6827),(244939,6375),(244944,6827),(244951,6375),(244954,8761),
  (244996,36592),(245000,6375),(245013,6200),(245017,6201),(245021,6200),(245040,8761),(245045,6375),(245051,6375),
  (245055,8761),(245057,8761),(245071,36131),(245075,6370),(245084,6370),(245093,36131),(245095,36131),(245096,36131),
  (245098,36131),(245103,36131),(245123,6201),(245129,6370),(245130,8764),(245132,6375),(245136,6370),(245140,6352),
  (245146,6375),(245148,36131),(245149,36131),(245159,36131),(245160,36131),(245161,36131),(245162,6375),(245166,36015),
  (245172,36593),(245173,6200),(245174,36592),(245175,6201),(245176,6200),(245177,6200),(245181,6375),(245182,6375),
  (245183,8761),(245184,8761),(245186,6375),(245188,36593),(245190,8761),(245191,36592),(245192,6375),(245196,6375),
  (245198,6375),(245232,8764),(245269,6375),(245271,8761),(245293,49774),(245303,6827),(245383,4076),(245405,8761),
  (245406,6352),(245415,6370),(245436,6372),(245443,8761),(245444,8764),(245447,8761),(266871,35096),(302685,36660),
  (311474,36937),(311513,36295),(311519,36295),(311523,36295),(311524,36295),(311526,36295),(311527,36295),(311529,36295),
  (311530,36295),(311532,36295),(311535,36295),(311538,36295);
-- A listed guid that now belongs to another entry is left alone (nothing re-uses these guids today).
DELETE t FROM `tmp_az_f_dbl` t JOIN `creature` c ON c.`guid` = t.`guid` WHERE c.`id` <> t.`id` OR c.`map` <> 1;
-- Waypoint paths go only when no remaining spawn or template addon walks them.
DROP TEMPORARY TABLE IF EXISTS `tmp_az_f_dbl_path`;
CREATE TEMPORARY TABLE `tmp_az_f_dbl_path` (`id` INT UNSIGNED NOT NULL PRIMARY KEY)
  SELECT DISTINCT a.`path_id` AS `id` FROM `creature_addon` a JOIN `tmp_az_f_dbl` t ON t.`guid` = a.`guid` WHERE a.`path_id` <> 0;
DELETE a FROM `creature_addon` a JOIN `tmp_az_f_dbl` t ON t.`guid` = a.`guid`;
DELETE p FROM `tmp_az_f_dbl_path` p JOIN `creature_addon` a ON a.`path_id` = p.`id`;
DELETE p FROM `tmp_az_f_dbl_path` p JOIN `creature_template_addon` a ON a.`path_id` = p.`id`;
DELETE w FROM `waypoint_data` w JOIN `tmp_az_f_dbl_path` p ON p.`id` = w.`id`;
DROP TEMPORARY TABLE `tmp_az_f_dbl_path`;
DELETE f FROM `creature_formations` f JOIN `tmp_az_f_dbl` t ON t.`guid` = f.`leaderGUID`;
DELETE f FROM `creature_formations` f JOIN `tmp_az_f_dbl` t ON t.`guid` = f.`memberGUID`;
DELETE p FROM `pool_creature` p JOIN `tmp_az_f_dbl` t ON t.`guid` = p.`guid`;
DELETE e FROM `game_event_creature` e JOIN `tmp_az_f_dbl` t ON t.`guid` = e.`guid`;
DELETE e FROM `game_event_npc_vendor` e JOIN `tmp_az_f_dbl` t ON t.`guid` = e.`guid`;
DELETE e FROM `game_event_npcflag` e JOIN `tmp_az_f_dbl` t ON t.`guid` = e.`guid`;
DELETE e FROM `game_event_model_equip` e JOIN `tmp_az_f_dbl` t ON t.`guid` = e.`guid`;
DELETE l FROM `linked_respawn` l JOIN `tmp_az_f_dbl` t ON t.`guid` = l.`guid` WHERE l.`linkType` IN (0,1);
DELETE l FROM `linked_respawn` l JOIN `tmp_az_f_dbl` t ON t.`guid` = l.`linkedGuid` WHERE l.`linkType` IN (0,3);
DELETE s FROM `smart_scripts` s JOIN `tmp_az_f_dbl` t ON s.`entryorguid` = -CAST(t.`guid` AS SIGNED) WHERE s.`source_type` = 0;
DELETE c FROM `conditions` c JOIN `tmp_az_f_dbl` t ON c.`SourceEntry` = -CAST(t.`guid` AS SIGNED) WHERE c.`SourceTypeOrReferenceId` = 22 AND c.`SourceId` = 0;
DELETE m FROM `creature_movement_override` m JOIN `tmp_az_f_dbl` t ON t.`guid` = m.`SpawnId`;
DELETE v FROM `vehicle_accessory` v JOIN `tmp_az_f_dbl` t ON t.`guid` = v.`guid`;
DELETE c FROM `creature` c JOIN `tmp_az_f_dbl` t ON t.`guid` = c.`guid` AND t.`id` = c.`id` WHERE c.`map` = 1;
DROP TEMPORARY TABLE `tmp_az_f_dbl`;

-- The only spawn near a retail spot is moved onto it instead of deleted (TDB 12.1.0 and 4.4.2 agree on both rows;
-- both stand idle there). Spitelash Battlemaster 241727 -> TDB 282863, Spitelash Seacaller 243758 -> TDB 284372.
UPDATE `creature` SET `position_x` = 3192.51, `position_y` = -5495.18, `position_z` = 100.789, `orientation` = 1.0178,
  `MovementType` = 0, `wander_distance` = 0 WHERE `guid` = 241727 AND `id` = 7885 AND `map` = 1;
UPDATE `creature` SET `position_x` = 2619.56, `position_y` = -6378.31, `position_z` = 108.371, `orientation` = 4.88002,
  `MovementType` = 0, `wander_distance` = 0 WHERE `guid` = 243758 AND `id` = 35832 AND `map` = 1;

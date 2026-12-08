-- Kezan phasing KP-2: split the heist state (phasemask 96) into retail 383 (32) and retail 384 until 447 is done (64).
--
-- Entry 5 merged retail Chapter 6 (383: 14120 rewarded, heist quests 14121-14124 open) and Chapter 7 up to 447
-- (384: all four rewarded). Result today: the whole 384 layer (yacht dock crowd, hot rods, Phase 7 fires, oil, villa mooks
-- 49218) shows during the heist, and the 383 layer (looters, villa mooks, socialites, tellers, vault, Kaja'mite) stays
-- through 447. The spawn data already separates them (bit 32 = 383 spawns, bits 64/128 = 384 spawns); only the definition
-- merged them. Entry 6 (128 = 14125 complete or rewarded) is unchanged and is finer than retail (kept).
-- Sourced: TDB phase_area 4737 + conditions source 26: 383 = 14120 rewarded and any of 14121/14122/14123/14124 not
-- rewarded; 384 = all four rewarded (to the end).
-- Ours: 64 ends when 14125 is complete (then 128 takes over); the 128 split itself is existing.
-- The usable Gasbot Control Panel 201736 (14125 object, type 22) goes 176 -> 192 (64|128): with the split, 176 =
-- 16|32|128 would hide it while 447 is in progress (bug #1005). The decorative panel 202850 (type 5) is retail 382: 64 -> 48
-- (16|32; 383 inferred, retail HQ objects in 383 barely sniffed).
-- Needs a worldserver restart (phase definitions are read at start). Players standing in Kezan in state 96 move to 32 or 64
-- at their next login or quest event.
UPDATE `phase_definitions` SET `phasemask`=32, `comment`='Kezan: 14120 rewarded, not all of 14121-14124 rewarded (retail 383)'
  WHERE `zoneId`=4737 AND `entry`=5;
DELETE FROM `phase_definitions` WHERE `zoneId`=4737 AND `entry`=7;
INSERT INTO `phase_definitions` (`zoneId`,`entry`,`phasemask`,`phaseId`,`terrainswapmap`,`worldMapArea`,`flags`,`comment`) VALUES
(4737,7,64,0,0,0,0,'Kezan: 14121-14124 rewarded, 14125 not complete (retail 384 until 447 is done)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=25 AND `SourceGroup`=4737 AND `SourceEntry` IN (5,7);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(25,4737,5,0,0,8,0,14120,0,0,0,0,0,'','Kezan phase 32: 14120 rewarded'),
(25,4737,5,0,0,8,0,14121,0,0,1,0,0,'','Kezan phase 32: 14121 not rewarded'),
(25,4737,5,0,1,8,0,14120,0,0,0,0,0,'','Kezan phase 32: 14120 rewarded'),
(25,4737,5,0,1,8,0,14122,0,0,1,0,0,'','Kezan phase 32: 14122 not rewarded'),
(25,4737,5,0,2,8,0,14120,0,0,0,0,0,'','Kezan phase 32: 14120 rewarded'),
(25,4737,5,0,2,8,0,14123,0,0,1,0,0,'','Kezan phase 32: 14123 not rewarded'),
(25,4737,5,0,3,8,0,14120,0,0,0,0,0,'','Kezan phase 32: 14120 rewarded'),
(25,4737,5,0,3,8,0,14124,0,0,1,0,0,'','Kezan phase 32: 14124 not rewarded'),
(25,4737,7,0,0,8,0,14121,0,0,0,0,0,'','Kezan phase 64: 14121 rewarded'),
(25,4737,7,0,0,8,0,14122,0,0,0,0,0,'','Kezan phase 64: 14122 rewarded'),
(25,4737,7,0,0,8,0,14123,0,0,0,0,0,'','Kezan phase 64: 14123 rewarded'),
(25,4737,7,0,0,8,0,14124,0,0,0,0,0,'','Kezan phase 64: 14124 rewarded'),
(25,4737,7,0,0,28,0,14125,0,0,1,0,0,'','Kezan phase 64: 14125 not complete (447 in progress or not taken, #1005)'),
(25,4737,7,0,0,8,0,14125,0,0,1,0,0,'','Kezan phase 64: 14125 not rewarded');
UPDATE `gameobject` SET `phaseMask`=192 WHERE `guid`=168605 AND `id`=201736;
UPDATE `gameobject` SET `phaseMask`=48  WHERE `guid`=168401 AND `id`=202850;

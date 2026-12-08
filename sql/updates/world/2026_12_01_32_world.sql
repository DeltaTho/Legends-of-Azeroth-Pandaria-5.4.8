-- Stonetalon Mountains (Horde), 26068 Kobold Fury!
-- Sourced: blowing the Kobold War Horn (78341: spell focus 1670 = Horde Banner 203446 within 10 yd; SEND_EVENT 24943 and
-- QUEST_COMPLETE 26068) unleashes the kobold army: 'KILL PINK SKINS! KILL! KILL!' and 'the kobolds run forward and begin
-- attacking the Northwatch Infantry' (wiki); they also attack Alliance players (comment 2010-12-22 [+12]).
-- mop has the eleven Subdued Kobolds 42026 standing at the banner for everyone, all facing the infantry (o 1.92): a capture
-- of the summoned army (neither TDB spawns 42026). Event 24943 is empty in mop and both TDBs.
-- Ours: event 24943 summons the eleven at the captured points (summoned by the horn's user, not owned); they despawn after 60 s,
-- in or out of combat, which is the horn's cooldown (item 56799), so one player never has two armies out; ONE of them yells
-- (the first whose 1 s timer runs tells the rest within 30 yd to stay quiet); each charges the nearest Northwatch Infantry 41361 within 80 yd (the 9 in formation 42 yd NW; 1077 vs 2265 hostile both
-- ways). In-combat Ground Spike (id 0) is LoA's row, kept. Not built: the level-40 Northwatch Guards racing down to wipe the army
-- (comments [+6] [+9] [+7]): 38636 is an Alliance-hub entry left to the Alliance pass / scope F (dossier D hand-off 3).
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 311287 AND 311297;
DELETE FROM `creature` WHERE `guid` BETWEEN 311287 AND 311297 AND `id` = 42026;
DELETE FROM `event_scripts` WHERE `id` = 24943;
INSERT INTO `event_scripts` (`id`, `delay`, `command`, `datalong`, `datalong2`, `dataint`, `x`, `y`, `z`, `o`) VALUES
(24943, 0, 10, 42026, 60000, 0, 317.892, -456.865, 69.9365, 1.91986),
(24943, 0, 10, 42026, 60000, 0, 313.286, -454.743, 70.045, 1.91986),
(24943, 0, 10, 42026, 60000, 0, 318.215, -452.543, 70.0635, 1.91986),
(24943, 0, 10, 42026, 60000, 0, 323.884, -448.88, 69.9405, 1.91986),
(24943, 0, 10, 42026, 60000, 0, 314.245, -449.582, 70.5095, 1.91986),
(24943, 0, 10, 42026, 60000, 0, 313.634, -463.205, 70.0142, 1.91986),
(24943, 0, 10, 42026, 60000, 0, 322.948, -465, 69.6825, 1.91986),
(24943, 0, 10, 42026, 60000, 0, 330.627, -461.135, 68.999, 1.91986),
(24943, 0, 10, 42026, 60000, 0, 330.543, -454.771, 68.8849, 1.91986),
(24943, 0, 10, 42026, 60000, 0, 329.101, -449.951, 69.5524, 1.91986),
(24943, 0, 10, 42026, 60000, 0, 310.28, -458.538, 69.9769, 1.91986);

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 42026;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 42026 AND `source_type` = 0 AND `id` BETWEEN 1 AND 8;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42026, 0, 1, 3, 54, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Subdued Kobold - Just Summoned - Set Event Phase 1'),
(42026, 0, 2, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 19, 41361, 80, 0, 0, 0, 0, 0, 0, 'Subdued Kobold - Just Summoned - Attack nearest Northwatch Infantry'),
(42026, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Subdued Kobold - Linked - Create Timed Event 1 (yell, 1 s)'),
(42026, 0, 4, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 2, 60000, 60000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Subdued Kobold - Linked - Create Timed Event 2 (despawn, 60 s)'),
(42026, 0, 5, 6, 59, 1, 100, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Subdued Kobold - On Timed Event 1 (phase 1) - Yell Line 0'),
(42026, 0, 6, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 7, 7, 0, 0, 0, 0, 9, 42026, 0, 30, 0, 0, 0, 0, 0, 'Subdued Kobold - Linked - Set Data 7 7 on Subdued Kobolds within 30 yd (only one yells)'),
(42026, 0, 7, 0, 38, 0, 100, 0, 7, 7, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Subdued Kobold - On Data Set 7 7 - Set Event Phase 2 (no yell)'),
(42026, 0, 8, 0, 59, 0, 100, 0, 2, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Subdued Kobold - On Timed Event 2 - Despawn');

-- Rite of Honor 14460: Chief Squealer Thornmantle yells as he is attacked and fights with Quillhorn and Torch Toss.
--
-- Sourced: TDB 4.4.2 and TDB 12.1.0 smart_scripts 36712 (identical): on aggro say line 0 (mop creature_text 36712 group 0,
-- broadcast 38323 "Squealer take this land! Tauren will burn!"), Quillhorn 81691 first at 5 s then every 12-15 s, Torch Toss
-- 81695 first at 4-9 s then every 18-24 s, both on the victim. Mop has no AI on him (AIName empty, no ScriptName): melee only,
-- silent. The 2026-10-29 abilities import (987_008) did not list him.
-- Sourced: both TDBs respawn him after 120 s (mop 300): one tapper per kill, so a crowd at the den waits less.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36712 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36712 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`,
 `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`,
 `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(36712, 0, 0, 0, 4, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Chief Squealer Thornmantle - On Aggro - Say Line 0'),
(36712, 0, 1, 0, 0, 0, 100, 0, 5000, 5000, 12000, 15000, 0, 11, 81691, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Chief Squealer Thornmantle - In Combat - Cast Quillhorn'),
(36712, 0, 2, 0, 0, 0, 100, 0, 4000, 9000, 18000, 24000, 0, 11, 81695, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Chief Squealer Thornmantle - In Combat - Cast Torch Toss');
UPDATE `creature` SET `spawntimesecs` = 120 WHERE `guid` = 261689 AND `id` = 36712;

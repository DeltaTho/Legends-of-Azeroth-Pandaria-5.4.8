-- Stonetalon Mountains (Horde), S6 fix round 1 (review W1, walk W2): the Cliffwalker Post fires keep burning, on all 24 triggers
-- 78573 Cliffwalker Fire (DBC: dummy aura, SpellDuration 3 = 60 s, not passive): _92's template-addon aura burnt for one minute
-- after the grid loaded and never came back, and three triggers (311251-311253) had their own addon rows (no aura, a waypoint
-- path) that override the template. Ours: the triggers stand still (as _40 made the other 21) and recast the fire on themselves
-- every 45 s out of combat (triggered), so it never runs out; the template aura still lights them on load.
DELETE FROM `creature_addon` WHERE `guid` IN (311251,311252,311253);
DELETE FROM `waypoint_data` WHERE `id` IN (311251,311252,311253);
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `guid` IN (311251,311252,311253) AND `id` = 42126;
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 42126;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 42126 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42126,0,0,0,1,0,100,0,1000,1000,45000,45000,0,11,78573,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Cliffwalker Fire Trigger - Out of Combat - Cast Cliffwalker Fire on self every 45 s (60 s aura, ours)');

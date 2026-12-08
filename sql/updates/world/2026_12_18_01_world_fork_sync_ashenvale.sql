-- Merge of the fork's playerbot branch (bc7c4bcd4): where one of its world updates changes rows that a later local
-- update had already settled, the local state stays. On a database that has the local updates the fork's files run
-- last, so this file puts the local state back. Idempotent. Ashenvale; a no-op on a fresh install.

-- 4. Ashenvale, Rescue the Fallen (13613). Fork 2026_11_22_06 replaces row 3 of the Wounded Mor'shan Defender with a Talk
--    that links to row 2 and points row 1 at it. Row 2 of 2026_11_29_01_world_local links to row 3, so the two rows would
--    call each other without end. The chain and texts of 2026_11_29_01_world_local, unchanged:
DELETE FROM `creature_text` WHERE `CreatureID`=33266;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(33266,0,0,'For the Horde!',12,0,100,0,0,0,0,33420,0,'Wounded Mor''shan Defender - healed by the salve'),
(33266,0,1,'Death to the Alliance!',12,0,100,0,0,0,0,33421,0,'Wounded Mor''shan Defender - healed by the salve'),
(33266,0,2,'Many thanks, $c!',12,0,100,0,0,0,0,33422,0,'Wounded Mor''shan Defender - healed by the salve');
DELETE FROM `smart_scripts` WHERE `entryorguid`=33266 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33266,0,0,1,8,0,100,0,62644,0,10000,10000,0,33,33266,0,0,0,0,0,7,0,0,0,0,0,0,0,'Wounded Mor''shan Defender - On Spellhit Apply Salve - Quest Credit'),
(33266,0,1,2,61,0,100,0,0,0,0,0,0,91,8,0,0,0,0,0,1,0,0,0,0,0,0,0,'Wounded Mor''shan Defender - Linked - Stand Up'),
(33266,0,2,3,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Wounded Mor''shan Defender - Linked - Say Line 0 (to the healer)'),
(33266,0,3,4,61,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,19,33267,150,0,0,0,0,0,'Wounded Mor''shan Defender - Linked - Move To Closest Wounded Waypoint Bunny'),
(33266,0,4,0,61,0,100,0,0,0,0,0,0,41,8000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Wounded Mor''shan Defender - Linked - Despawn In 8 s');

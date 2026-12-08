-- Ashenvale, 13842 Dread Head Redemption: "Durak Persuaded" (44416) also goes to the killer's group when the demon Durak 44414
-- dies. Before: the persuasion credit went to the clicking player only (33760 gossip row, target invoker), while the kill
-- credit reaches the group; a group mate then had to click Durak 33760 after the kill, which (no living 44414 left within
-- 100 yd, S1's 2026_11_30_03) summoned a second demon to fight. Ours: on death, CALL_KILLEDMONSTER with target 0 credits the
-- loot recipient and his group members in range (SmartScript.cpp:894-901, RewardPlayerAndGroupAtEvent); players without
-- 13842 in the log are untouched, and the gossip option needs the quest incomplete, so it is gone for them once complete.
DELETE FROM `smart_scripts` WHERE `entryorguid`=44414 AND `source_type`=0 AND `id`=8;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44414,0,8,0,6,0,100,0,0,0,0,0,0,33,44416,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Durak - On Death - Quest Credit Durak Persuaded (killer and group)');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=44414;

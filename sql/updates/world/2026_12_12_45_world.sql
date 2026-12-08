-- Lost Isles: Bamm's Cluster Cluck hand-in line no longer cuts Hobart's egg scene (review round 1, M1; replaces 2026_12_12_38 id 218).
--
-- SMART_ACTION_TALK with a creature target sets the text-over state (mLastTextID / mTalkerEntry) of Hobart's own script; his
-- 24744 hand-in scene (ids 203-207) is chained by TEXT_OVER on that state, so another player handing in 24671 during someone's
-- scene cut the Greely lines and "Shut it down". SMART_ACTION_SIMPLE_TALK (84) makes Bamm speak without touching that state;
-- $n is still the invoker (SmartScript.cpp:180-195). Text and moment unchanged (wiki Cluster Cluck, 38122 group 0).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38120 AND `source_type` = 0 AND `id` = 218;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38120,0,218,0,20,0,100,0,24671,0,0,0,0,84,0,0,0,0,0,0,19,38122,40,0,0,0,0,0,0,'Hobart Grapplehammer - On Quest Cluster Cluck Rewarded - Bamm Megabomb Says Line 0 (simple talk)');

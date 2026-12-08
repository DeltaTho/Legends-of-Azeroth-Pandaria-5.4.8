-- Lost Isles (LI-Q2, delta review M6): the valve steam plays once per turn.
-- 2026_12_13_32 cast the steam on GOSSIP_HELLO, which runs from GameObject::Use and again from CMSG_GAMEOBJ_REPORT_USE
-- (also on a valve already turned): two casts per click. Now keyed on the goober's loot state change to GO_ACTIVATED (2),
-- which GameObject::Use sets once per use with the user as invoker (SetLootState -> SmartGameObjectAI::OnStateChanged).
-- What the player sees: one burst of steam when he turns a valve. Sourced / ours as in 13_32.
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (202609, 202610, 202611, 202612) AND `source_type` = 1 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(202609,1,0,0,70,0,100,0,2,0,0,0,0,11,73839,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Valve #1 - On Activated - Cast Cosmetic Water Steam Impact'),
(202610,1,0,0,70,0,100,0,2,0,0,0,0,11,73839,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Valve #2 - On Activated - Cast Cosmetic Water Steam Impact'),
(202611,1,0,0,70,0,100,0,2,0,0,0,0,11,73839,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Valve #3 - On Activated - Cast Cosmetic Water Steam Impact'),
(202612,1,0,0,70,0,100,0,2,0,0,0,0,11,73839,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Valve #4 - On Activated - Cast Cosmetic Water Steam Impact');

-- Northern Stranglethorn: A Lashtail Hatchling (26317) completes when the 12th egg starts it, and on every other path.
--
-- 26317 has no objectives (complete on accept). Taken from Mok'thardin 2465, the accept handler completes it (CanCompleteQuest ->
-- CompleteQuest). Started by the 12th Lashtail Egg (42620 SmartAI: ADD_QUEST = Player::AddQuest only) it stayed incomplete, and the
-- egg's CALL_AREAEXPLOREDOREVENTHAPPENS row (42620 id 2, 2026_12_05_68) was skipped at load: SmartAIMgr accepts that action only
-- for quests with SpecialFlags 2 (QUEST_SPECIAL_FLAGS_EXPLORATION_OR_EVENT, SmartScriptMgr.cpp 897-905).
-- With SpecialFlags 2 a quest completes only once "explored" (Player::CanCompleteQuest, Player.cpp 16215; AddQuest clears the flag),
-- which alone would leave the Mok'thardin path incomplete. So every way into the quest now reports the event:
-- - the 12th egg: its existing row 2 (valid now) right after ADD_QUEST;
-- - Mok'thardin: On Quest Accepted 26317 -> the accepting player (also after abandon and retake);
-- - Mok'thardin, players already holding 26317 incomplete (from the egg on the build before this file, or any path missed): in his
--   line of sight within 30 yd with 26317 incomplete -> the same call (5 s cooldown), so they can hand in on the spot.
-- Ours: the mechanism. Mok'thardin had no AI (AIName ''); SmartAI with only these rows changes nothing else for him.
INSERT INTO `quest_template_addon` (`ID`,`SpecialFlags`) VALUES (26317,2)
  ON DUPLICATE KEY UPDATE `SpecialFlags`=2;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=2465 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=2465 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2465,0,0,0,19,0,100,0,26317,0,0,0,0,15,26317,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Mok''thardin - On Quest A Lashtail Hatchling Accepted - Complete it for the player (no objectives)'),
(2465,0,1,0,10,0,100,0,1,30,5000,5000,1,15,26317,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Mok''thardin - Player with A Lashtail Hatchling incomplete in sight - Complete it');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=2465 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,2465,0,0,9,0,26317,0,0,0,0,0,'','Mok''thardin: only for a player with A Lashtail Hatchling incomplete');
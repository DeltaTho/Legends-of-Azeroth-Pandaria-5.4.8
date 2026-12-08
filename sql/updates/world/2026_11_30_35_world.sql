-- Ashenvale, They're Out There! (13980): Jinx's Elf Detection Ray 65739 on accept and off at turn-in.
-- Sourced: wiki Notes "Upon accepting the quest, a green aura will tinge the screen ... gains Jinx's Elf Detection Ray, 60 min".
-- Mechanism ours: both TDBs have SourceSpellID 0; this core casts SourceSpellID on the player at accept (QuestHandler.cpp
-- 353, 668). 65739 is limited to AreaGroup 1643 (Silverwind Refuge, Mystral Lake, Talondeep Vale, The Skunkworks); Jinx
-- stands in The Skunkworks.
-- Removal at turn-in is ours: retail's RewardSpell 94710 (both TDBs) is not in the 5.4.8 Spell.dbc.
UPDATE `quest_template_addon` SET `SourceSpellID`=65739 WHERE `ID`=13980;

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=34596;
DELETE FROM `smart_scripts` WHERE `entryorguid`=34596 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34596,0,0,0,20,0,100,0,13980,0,0,0,0,28,65739,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Foreman Jinx - On Quest They''re Out There! Rewarded - Remove Jinx''s Elf Detection Ray from invoker');

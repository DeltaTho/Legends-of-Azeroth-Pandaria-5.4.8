-- Ashenvale: 13884 Put Out The Fire - Arctanus gives a Freezing Surger when asked, again after it dies, and to a player who got
-- the quest shared (quest text "speak to me again when you're ready", "If you need another Freezing Surger, speak with
-- Arctanus"; the option is BroadcastText 34493 "Arctanus, I am ready to lead one of your freezing surgers into battle.", in the
-- id block between Arctanus' greeting 34492 and the Vortex option 34495; dossier F, F-4). The on-accept summon goes (the text
-- has the player speak to him first). The surger casts its own Frostbolt 65172 (its id block) instead of the generic 42803.
-- Ours: the option shows while 13884 is incomplete (type 9 QUESTTAKEN = incomplete only; nobody needs a surger after the kills).
DELETE FROM `gossip_menu_option` WHERE `MenuID`=10493 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(10493,0,0,'Arctanus, I am ready to lead one of your freezing surgers into battle.',34493,1,1,0,0,0,0,NULL,0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10493 AND `SourceEntry`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10493,0,0,0,9,0,13884,0,0,0,0,0,'','Arctanus - surger option while Put Out The Fire is in the log');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=34292 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=34292 AND `source_type`=0 AND `id` IN (0,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34292,0,0,2,62,0,100,0,10493,0,0,0,0,11,65171,16,0,0,0,0,7,0,0,0,0,0,0,0,0,'Arctanus - On Gossip Option 0 Selected - Invoker casts Put Out The Fire: Summon Freezing Surger'),
(34292,0,2,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Arctanus - Linked - Close Gossip');
UPDATE `smart_scripts` SET `action_param1`=65172 WHERE `entryorguid`=34317 AND `source_type`=0 AND `id`=1 AND `action_type`=11;

-- Lost Isles (LI-Q2): Coach Crosscheck 38738 - his accept lines and the replacement rocket boots (dossiers L4 C, L6 F9).
-- Sourced: creature_text 38738 groups 0-2 = TDB both (BroadcastText 50072 / 50083 / 50106), said on accepting 24942 /
-- 24952 / 25201 (wiki "On accept" notes). Gossip: TDB both menu 11081 option 0 "Coach, can I get some rocket boots?"
-- (BroadcastText 38719) -> menu 11087 (npc_text 15427 "Sure thing, kid!"), and 72948 "Zombies vs. Super Booster Rocket
-- Boots: New Boots from Gossip" creates item 52013 (SpellEffect ItemType 52013). Comments 24945 2010-12-28 (+ reply [+4]),
-- 24946 2012-01-29 replies, 2024-05-01: Coach gives new boots after 24942 is handed in, while 24945 / 24946 are open.
-- Ours: when the option shows - 24942 in the log, or 24942 rewarded while 24945 or 24946 is not - and never while the
-- player carries the boots (bags or bank). The item boards the boots only with LI-C3's 72891 SpellScript (L4 EB1).
-- ScriptName npc_ceint stays: it supplies no GetAI, so the AIName selects SmartAI, and both its OnQuestAccept /
-- OnQuestReward hooks and the SmartAI quest events run (the script hooks return false).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 38738;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38738 AND `source_type` = 0 AND `id` IN (0, 1, 2, 3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38738,0,0,0,19,0,100,0,24942,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Coach Crosscheck - On Quest 24942 Accepted - Say Line 0'),
(38738,0,1,0,19,0,100,0,24952,0,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Coach Crosscheck - On Quest 24952 Accepted - Say Line 1'),
(38738,0,2,0,62,0,100,0,11081,0,0,0,0,11,72948,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Coach Crosscheck - On Gossip Option 0 Selected - Cast New Boots from Gossip on Invoker'),
(38738,0,3,0,19,0,100,0,25201,0,0,0,0,1,2,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Coach Crosscheck - On Quest 25201 Accepted - Say Line 2');
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 11081 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(11081,0,0,'Coach, can I get some rocket boots?',38719,1,1,11087,0,0,0,'',0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 11081 AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,11081,0,0,0,47,0,24942,10,0,0,0,0,'','Coach boots option: 24942 in the log (complete or not)'),
(15,11081,0,0,0,2,0,52013,1,1,1,0,0,'','Coach boots option: no Super Booster Rocket Boots (bags or bank)'),
(15,11081,0,0,1,8,0,24942,0,0,0,0,0,'','Coach boots option: or 24942 rewarded'),
(15,11081,0,0,1,47,0,24945,11,0,0,0,0,'','Coach boots option: and 24945 not rewarded'),
(15,11081,0,0,1,2,0,52013,1,1,1,0,0,'','Coach boots option: no boots'),
(15,11081,0,0,2,8,0,24942,0,0,0,0,0,'','Coach boots option: or 24942 rewarded'),
(15,11081,0,0,2,47,0,24946,11,0,0,0,0,'','Coach boots option: and 24946 not rewarded'),
(15,11081,0,0,2,2,0,52013,1,1,1,0,0,'','Coach boots option: no boots');

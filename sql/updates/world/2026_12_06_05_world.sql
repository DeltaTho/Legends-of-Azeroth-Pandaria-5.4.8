-- Cape of Stranglethorn, Zanzil chain: Chabal (H) / Maywiki (A) send a player who lost his way back into Zul'Gurub.
--
-- Sourced: "talk to Maywiki/Chabal, say you lost your way, and she teleports you back into Zul'Gurub, where the quest appears
-- again" (26553 2010-12-01 reply [+4], 2010-12-04 [+4]; 26814 2012-05-12 [+6]; 26555 2010-12-17 reply [+6]). The option texts
-- exist as broadcast texts 43360 / 44437; the option rows did not. Chabal's greeting npc_text 16405 was "Missing npc_text":
-- broadcast 43359 is his (Maywiki's 16548 already has 44436).
-- Ours: which spot by progress - to the foot of Jeklik's ramp while 26551 / 26810 is rewarded and 26553 / 26812 is not, to the
-- Venoxis arch while 26553 / 26812 is rewarded and 26555 / 26814 is not (the arrival points of the portals, pending Q5). The
-- quests themselves come back from the areatriggers there (Scripts/Stranglethorn Vale: zone_stranglethorn_zanzil.cpp).
-- ConditionValue3 1 on the reward checks (plain check; each menu belongs to one faction anyway).
UPDATE `npc_text` SET `text0_0` = 'The Gurubashi are dead, and Hakkar with them.  Most of my fellow Zandalar have returned to their homeland.$b$bIt falls on me, Maywiki, and the Darkspears of Bambala to watch over Zul''Gurub now.', `BroadcastTextID0` = 43359, `Probability0` = 1 WHERE `ID` = 16405;

DELETE FROM `gossip_menu_option` WHERE (`MenuID` = 11721 AND `OptionID` IN (0,1)) OR (`MenuID` = 11802 AND `OptionID` IN (0,1));
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(11721,0,0,'Chabal, I was hunting Zanzil and I lost track of what I was doing.  Can remind me where to go next?',43360,1,1,0,0,0,0,NULL,0,0),
(11721,1,0,'Chabal, I was hunting Zanzil and I lost track of what I was doing.  Can remind me where to go next?',43360,1,1,0,0,0,0,NULL,0,0),
(11802,0,0,'Maywiki, I was hunting Zanzil and I lost track of what I was doing.  Can you remind me where to go next?',44437,1,1,0,0,0,0,NULL,0,0),
(11802,1,0,'Maywiki, I was hunting Zanzil and I lost track of what I was doing.  Can you remind me where to go next?',44437,1,1,0,0,0,0,NULL,0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` IN (11721,11802);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,11721,0,0,0,8,0,26551,0,1,0,0,0,'','Chabal - back to Jeklik: Eliminate the Outcast rewarded'),
(15,11721,0,0,0,8,0,26553,0,1,1,0,0,'','Chabal - back to Jeklik: High Priestess Jeklik not rewarded'),
(15,11721,1,0,0,8,0,26553,0,1,0,0,0,'','Chabal - back to Venoxis: High Priestess Jeklik rewarded'),
(15,11721,1,0,0,8,0,26555,0,1,1,0,0,'','Chabal - back to Venoxis: High Priest Venoxis not rewarded'),
(15,11802,0,0,0,8,0,26810,0,1,0,0,0,'','Maywiki - back to Jeklik: Eliminate the Outcast rewarded'),
(15,11802,0,0,0,8,0,26812,0,1,1,0,0,'','Maywiki - back to Jeklik: High Priestess Jeklik not rewarded'),
(15,11802,1,0,0,8,0,26812,0,1,0,0,0,'','Maywiki - back to Venoxis: High Priestess Jeklik rewarded'),
(15,11802,1,0,0,8,0,26814,0,1,1,0,0,'','Maywiki - back to Venoxis: High Priest Venoxis not rewarded');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (43098,44084) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (43098,44084) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43098,0,0,1,62,0,100,0,11721,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Chabal - Gossip Select 0 - Close Gossip'),
(43098,0,1,0,61,0,100,0,0,0,0,0,0,62,0,0,0,0,0,0,7,0,0,0,0,-12125.0,-1465.0,130.7,3.14,'Chabal - Gossip Select 0 - Teleport to Jeklik''s ramp'),
(43098,0,2,3,62,0,100,0,11721,1,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Chabal - Gossip Select 1 - Close Gossip'),
(43098,0,3,0,61,0,100,0,0,0,0,0,0,62,0,0,0,0,0,0,7,0,0,0,0,-11992.0,-1630.0,33.8,4.71,'Chabal - Gossip Select 1 - Teleport to the Venoxis arch'),
(44084,0,0,1,62,0,100,0,11802,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Maywiki - Gossip Select 0 - Close Gossip'),
(44084,0,1,0,61,0,100,0,0,0,0,0,0,62,0,0,0,0,0,0,7,0,0,0,0,-12125.0,-1465.0,130.7,3.14,'Maywiki - Gossip Select 0 - Teleport to Jeklik''s ramp'),
(44084,0,2,3,62,0,100,0,11802,1,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Maywiki - Gossip Select 1 - Close Gossip'),
(44084,0,3,0,61,0,100,0,0,0,0,0,0,62,0,0,0,0,0,0,7,0,0,0,0,-11992.0,-1630.0,33.8,4.71,'Maywiki - Gossip Select 1 - Teleport to the Venoxis arch');

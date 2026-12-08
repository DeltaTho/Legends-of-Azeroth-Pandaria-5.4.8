-- Azshara, Gormungan 36297 (gossip menu 10780): Befriending Giants (14377) and Azsharite Experiment Number One (14385).
-- The sniffed conversation (menus 10781-10786, 10788; npc_text 14946-14952) and the laxative scene (menu 10796, npc_text
-- 14967) were in the world but could not be reached:
--   * options 10780/0 and 10780/1 had ActionMenuID 0 and Gormungan's SmartAI closed the gossip on select;
--   * options 10781/0 .. 10786/0 had OptionNpcflag 0, which Player::PrepareGossipMenu never shows, and ActionMenuID 0;
--   * menu 10780 has three texts and no conditions: Player::GetGossipTextId keeps the LAST row whose conditions pass, so
--     every player read 14971 "Hum - Wha?".
-- Sourced: warcraft.wiki.gg "Befriending Giants" Notes (greeting 14945, the eating page, six questions in this order,
-- the farewell) and "Azsharite Experiment Number One" Notes ("Hallo again, soft little friend. What's that you have
-- there?" on returning with the laxative, then the molding / head-twisting page; the laxative is handed back). All the
-- npc_text rows used carry their BroadcastTextID (14945 36350 .. 14952 36364, 14964 36397, 14967 36401).
-- Ours: credit stays on the first click of each scene (as before), so a player who closes the window mid-talk keeps it.
-- Core order (MiscHandler.cpp HandleGossipSelectOption): SmartAI::OnGossipSelect runs first and returns false, then
-- Player::OnGossipSelect opens the option's ActionMenuID, unless the script closed the menu. So the script keeps the
-- item and credit work and must not close.

-- 14377: the meat option opens the talk; each question leads to the next page; 10788 (14952) is the farewell.
UPDATE `gossip_menu_option` SET `OptionNpcflag` = 1, `ActionMenuID` = 10781 WHERE `MenuID` = 10780 AND `OptionID` = 0;
UPDATE `gossip_menu_option` SET `OptionNpcflag` = 1, `ActionMenuID` = 10782 WHERE `MenuID` = 10781 AND `OptionID` = 0;
UPDATE `gossip_menu_option` SET `OptionNpcflag` = 1, `ActionMenuID` = 10783 WHERE `MenuID` = 10782 AND `OptionID` = 0;
UPDATE `gossip_menu_option` SET `OptionNpcflag` = 1, `ActionMenuID` = 10784 WHERE `MenuID` = 10783 AND `OptionID` = 0;
UPDATE `gossip_menu_option` SET `OptionNpcflag` = 1, `ActionMenuID` = 10785 WHERE `MenuID` = 10784 AND `OptionID` = 0;
UPDATE `gossip_menu_option` SET `OptionNpcflag` = 1, `ActionMenuID` = 10786 WHERE `MenuID` = 10785 AND `OptionID` = 0;
UPDATE `gossip_menu_option` SET `OptionNpcflag` = 1, `ActionMenuID` = 10788 WHERE `MenuID` = 10786 AND `OptionID` = 0;

-- 14385: the chocolate rock option shows the molding page (14967). 49230 is the quest's item objective and is taken at
-- the turn-in, so nothing is removed here.
UPDATE `gossip_menu_option` SET `OptionNpcflag` = 1, `ActionMenuID` = 10796 WHERE `MenuID` = 10780 AND `OptionID` = 1;

-- SmartAI ids 0-4 (ids 5-13 are Azsharite Experiment Number Two, next file).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36297;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36297 AND `source_type` = 0 AND `id` IN (0, 1, 2, 3, 4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
  `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,
  `action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,
  `target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36297,0,0,1,62,0,100,0,10780,0,0,0,0,57,49211,1,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gormungan - On Gossip Select 10780/0 - Remove Item Mound o'' Meat'),
(36297,0,1,0,61,0,100,0,0,0,0,0,0,33,36333,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gormungan - Linked - Quest Credit Secret of Azsharite (page 10781 opens by ActionMenuID)'),
(36297,0,3,0,62,0,100,0,10780,1,0,0,0,33,36420,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gormungan - On Gossip Select 10780/1 - Quest Credit Laxative (page 10796 opens by ActionMenuID)');

-- Greeting of menu 10780 (rows load in key order 14945 < 14964 < 14971 < 14972 and the last passing one wins):
--   14945 "Hallo, softling"                 the unconditioned default;
--   14964 "Hallo again ... What's that?"    on 14385 with the laxative in the bags (wiki, Experiment Number One);
--   14971 "Hum - Wha?"                      to a player riding a Rocketway Rat (wiki, Experiment Number Two): the player
--                                           carries 68726 Riding a Rat effect 1 exactly while seated on the rat;
--   14972 "<The enormous giant peers down at your tiny form.> $n, did you change your hair?" to a Shrunkified player on
--         foot (Wowhead quest 14388, 2011-09-12 [+23]). The line is broadcast_text 36411, which had no npc_text row here
--         or in either TDB; 14972 is the next free id of Gormungan's block (14971 = 36409, 36410 = the SQUEAK option).
DELETE FROM `npc_text` WHERE `ID` = 14972;
INSERT INTO `npc_text` (`ID`,`text0_0`,`text0_1`,`BroadcastTextID0`,`lang0`,`Probability0`,`VerifiedBuild`)
SELECT 14972, b.`Text`, b.`Text1`, 36411, 0, 1, 0 FROM `broadcast_text` b WHERE b.`ID` = 36411;
DELETE FROM `gossip_menu` WHERE `MenuID` = 10780 AND `TextID` = 14972;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`,`VerifiedBuild`) VALUES (10780, 14972, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 10780 AND `SourceEntry` IN (14964, 14971, 14972);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,10780,14964,0,0,9,0,14385,0,0,0,0,0,'','Gormungan text 14964 (Hallo again) - Azsharite Experiment Number One in progress'),
(14,10780,14964,0,0,2,0,49230,1,0,0,0,0,'','Gormungan text 14964 (Hallo again) - carries the Giant-Sized Laxative'),
(14,10780,14971,0,0,1,0,68726,1,0,0,0,0,'','Gormungan text 14971 (Hum - Wha?) - riding a Rocketway Rat'),
(14,10780,14972,0,0,1,0,68710,0,0,0,0,0,'','Gormungan text 14972 (did you change your hair?) - Shrunkified'),
(14,10780,14972,0,0,1,0,68726,1,0,1,0,0,'','Gormungan text 14972 (did you change your hair?) - not riding a Rocketway Rat');

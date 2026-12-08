-- Lost Isles: Foreman Dampwick greets with the town text in the Town-in-a-Box (walk LW3-M11).
--
-- 36471 used menu 11084 (npc_text 15421 "What are we doing up here? Shouldn't we be trying to find a way off of this island?!!!")
-- on every copy, the town ones included. Sourced: TDB 12.1.0 creature_template_gossip 36471 -> menu 11085 (npc_text 15422 "This
-- Town-In-A-Box is a remarkable feat of engineering!", BroadcastText 38677); gossip_menu 11085 / 15422 is in both TDBs and mop.
-- Ours: the "up here" text 15421 (menu 11084, no user in either TDB) is kept for the Lost Peak copy 232648 (mask 8192, phase 182:
-- 24929 rewarded, 24958 neither complete nor rewarded) by conditions on menu 11085; every other state shows 15422.
-- The core keeps the last matching text row; exactly one of the two matches in any state.
UPDATE `creature_template` SET `gossip_menu_id` = 11085 WHERE `entry` = 36471;
DELETE FROM `gossip_menu` WHERE `MenuID` = 11085 AND `TextID` = 15421;
INSERT INTO `gossip_menu` (`MenuID`, `TextID`, `VerifiedBuild`) VALUES (11085, 15421, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 11085 AND `SourceEntry` IN (15421, 15422);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,11085,15421,0,0, 8,0,24929,0,0,0,0,0,'','Foreman Dampwick: up-here text at Lost Peak - Send a Message rewarded'),
(14,11085,15421,0,0, 8,0,24958,0,0,1,0,0,'','Foreman Dampwick: up-here text at Lost Peak - Volcanoth! not rewarded'),
(14,11085,15421,0,0,28,0,24958,0,0,1,0,0,'','Foreman Dampwick: up-here text at Lost Peak - Volcanoth! not complete'),
(14,11085,15422,0,0, 8,0,24929,0,0,1,0,0,'','Foreman Dampwick: town text - Send a Message not rewarded'),
(14,11085,15422,0,1, 8,0,24958,0,0,0,0,0,'','Foreman Dampwick: town text - or Volcanoth! rewarded'),
(14,11085,15422,0,2,28,0,24958,0,0,0,0,0,'','Foreman Dampwick: town text - or Volcanoth! complete');

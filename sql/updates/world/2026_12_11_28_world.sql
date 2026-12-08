-- Kezan: Candy Cane and Chip Endale - "we need to talk, but later" while A Bazillion Macaroons?! is open, their own greeting
-- before, and the cold "Yeah? Whatdya want?" / "Beat it, pal" only at the end (coverage audit 1.8 / 4.8; dossier KB 14120
-- claim 4).
--
-- Mop: gossip menus 10611 (Candy: 14681 "Hi, babe! How do I look?", 14693 "Yeah? Whatdya want?") and 10612 (Chip: 14683 "I
-- adore you!...", 14694 "Beat it, pal, before I give you the ol' Chip Endale fist to the face!") have no conditions. The last
-- text wins, so both greet the player coldly from the very first visit. There is no text for the 14120 line.
-- Sourced: wiki A Bazillion Macaroons?! (Candy: "Heya, hon. Um... we need to talk, but later. Okay?"); BroadcastText 49364
-- (Candy) and 49365 (Chip: "Oh, heya, toots. Yeah... we need to talk. Later, okay?"). TDB 4.4.2 / 12.1.0 have the same two
-- unconditioned texts per menu. Ace / Gobber / Izzy's 14120 lines (wiki) are already their gossip (menus 12468-12470).
-- Ours: when each text shows. The warm greeting is the default. "We need to talk" (npc_text 3150001 / 3150002, this cycle's guid
-- range) shows from 14116's reward until 447 is complete (the HQ copies stand in state 16 only, KP-13). The cold texts show once
-- 447 is complete or rewarded (the Life Savings chapter: the yacht copies, after they have dumped the player).
DELETE FROM `npc_text` WHERE `ID` IN (3150001,3150002);
INSERT INTO `npc_text` (`ID`,`text0_0`,`text0_1`,`BroadcastTextID0`,`lang0`,`Probability0`) VALUES
(3150001,'','Heya, hon. Um... we need to talk, but later.$B$BOkay?',49364,0,1),
(3150002,'Oh, heya, toots. Yeah... we need to talk.$B$BLater, okay?','',49365,0,1);
DELETE FROM `gossip_menu` WHERE (`MenuID`=10611 AND `TextID`=3150001) OR (`MenuID`=10612 AND `TextID`=3150002);
INSERT INTO `gossip_menu` (`MenuID`,`TextID`,`VerifiedBuild`) VALUES (10611,3150001,0),(10612,3150002,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND ((`SourceGroup`=10611 AND `SourceEntry` IN (14693,3150001)) OR (`SourceGroup`=10612 AND `SourceEntry` IN (14694,3150002)));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,10611,14693,0,0,47,0,14125,66,0,0,0,0,'','Candy Cane: cold greeting once 447 is complete or rewarded'),
(14,10612,14694,0,0,47,0,14125,66,0,0,0,0,'','Chip Endale: cold greeting once 447 is complete or rewarded'),
(14,10611,3150001,0,0,8,0,14116,0,0,0,0,0,'','Candy Cane: we need to talk - after The Uninvited Guest'),
(14,10611,3150001,0,0,47,0,14125,9,0,0,0,0,'','Candy Cane: we need to talk - until 447 is complete'),
(14,10612,3150002,0,0,8,0,14116,0,0,0,0,0,'','Chip Endale: we need to talk - after The Uninvited Guest'),
(14,10612,3150002,0,0,47,0,14125,9,0,0,0,0,'','Chip Endale: we need to talk - until 447 is complete');

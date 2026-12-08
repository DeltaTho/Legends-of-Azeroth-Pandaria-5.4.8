-- Kezan: Sassy's gossip during 447 and Life Savings is "We gotta finish up here and get you to the dock..." (walk K4-m1).
--
-- Mop: Sassy 34668 uses menu 12493 whose only text is 17575 (BT 49362 "Boss, we gotta get you a bazillion macaroons by any
-- means possible!"); menu 12494 / text 17576 (BT 49363) exists but no creature uses it.
-- Sourced: TDB 4.4.2 gossip_menu 12494 = 17576 with the option "Okay, Sassy, I'm ready to go."; wiki 447 / Life Savings
-- ("We gotta finish up here..." when talked to again).
-- Ours: text 17576 is added to menu 12493 with a 14125 condition (taken, complete or rewarded) instead of switching Sassy to
-- menu 12494, because the Life Savings drive (K-C2, 2026_12_11_71 / _76) keys on menu 12493's option 0, which stays as it is.
-- 17576 is the higher text id, so it wins over 17575 once 447 has been taken.
DELETE FROM `gossip_menu` WHERE `MenuID`=12493 AND `TextID`=17576;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`,`VerifiedBuild`) VALUES (12493,17576,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=12493 AND `SourceEntry`=17576;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,12493,17576,0,0,47,0,14125,74,0,0,0,0,'','Sassy Hardwrench: "We gotta finish up here..." from 447 on (TDB 4.4.2 menu 12494)');

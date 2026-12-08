-- Kezan: Sassy's "We gotta finish up here and get you to the dock..." (text 17576, 2026_12_11_93) only on her copy outside
-- KTC Headquarters (delta review D-M2).
--
-- Mop after _93: menu 12493 is shared by both 34668 copies visible during 447 / Life Savings - 375608 outside HQ and 230565 on
-- the yacht - so the yacht Sassy, already at the dock, also said "get you to the dock".
-- Ours: a second condition on the gossip source (ConditionTarget 1, creature guid 375608), as K-C2's _76 does for option 0.
-- The yacht copy falls back to 17575, as before _93.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=12493 AND `SourceEntry`=17576;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,12493,17576,0,0,47,0,14125,74,0,0,0,0,'','Sassy Hardwrench: "We gotta finish up here..." from 447 on (TDB 4.4.2 menu 12494)'),
(14,12493,17576,0,0,31,1,3,34668,375608,0,0,0,'','Sassy Hardwrench: the dock line only on her copy outside KTC Headquarters');

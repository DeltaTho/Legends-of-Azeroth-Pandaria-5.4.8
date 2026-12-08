-- Lost Isles (LI-Q2, coverage list / spot check 25207): Greely in the Town-In-A-Box talks about being packed into it.
-- What the player sees: talking to Assistant Greely in the Town-In-A-Box she says "When we were packed into the
-- Town-In-A-Box, they told us we'd be deployed somewhere in Azshara. Is this Azshara? ..." (npc_text 15244); at Lost Peak,
-- in the mine and at the lumber yard she keeps "I definitely did NOT sign up for this! ..." (15419).
-- Sourced: comment npc 38124 2014-08-27 [+1] ("When you first see her after opening the Town-In-A-Box she mentions being
-- packed into the box"); TDB 4.4.2 + 12.1.0 creature_template_gossip give 38124 both menus 10966 (text 15244) and 11082.
-- This schema has one gossip menu per template, so 15244 joins menu 11082 as a second text. Ours: the choice by the
-- Greely's area (town 4870), conditions source 14 on the gossip source; the boots question (53) stays on 11082.
DELETE FROM `gossip_menu` WHERE `MenuID` = 11082 AND `TextID` = 15244;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`,`VerifiedBuild`) VALUES (11082, 15244, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 11082 AND `SourceEntry` IN (15244, 15419);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,11082,15244,0,0,23,1,4870,0,0,0,0,0,'','Assistant Greely - packed-into-the-box text in the Town-In-A-Box'),
(14,11082,15419,0,0,23,1,4870,0,0,1,0,0,'','Assistant Greely - usual text outside the Town-In-A-Box');

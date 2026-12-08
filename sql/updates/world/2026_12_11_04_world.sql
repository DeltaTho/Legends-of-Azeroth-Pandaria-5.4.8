-- Kezan: Megs' spare Keys to the Hot Rod (28607) can be had again (dossier KA, F-07, KA-07).
--
-- Mop: 28607 is one-time only (no quest_template_addon row), so a player who loses the keys after using it once can never
-- replace them, and 14121 Robbing Hoods needs the Hot Rod. It is also offered with the keys in the bags.
-- Sourced: Wowhead 2011-11-16 [+3] and reply ("[Repeatable] quest", taken after deleting the keys).
-- Ours: offered only to a player without the keys (bags or bank) who holds or has done 14071 Rolling with my Homies (the
-- quest's text calls them a spare set); neither TDB has a condition on 28607.
INSERT IGNORE INTO `quest_template_addon` (`ID`) VALUES (28607);
UPDATE `quest_template_addon` SET `SpecialFlags`=`SpecialFlags`|1 WHERE `ID`=28607;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=28607;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,28607,0,0,2,0,46856,1,1,1,0,0,'','The Keys to the Hot Rod: only without Keys to the Hot Rod (bags or bank)'),
(19,0,28607,0,0,47,0,14071,74,0,0,0,0,'','The Keys to the Hot Rod: only once Rolling with my Homies is taken, complete or rewarded');

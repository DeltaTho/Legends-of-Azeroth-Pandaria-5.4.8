-- Ashenvale, 13808 Mission Improbable and Krokk's chain: Kadrak 33837 hands out another Secret Signal Powder
-- (dossier C R-A2, claim 7 of 13808; plan.md S1).
--
-- Sourced: the wiki's Kadrak page, Splintertree Post gossip: "I require more of the Secret Signal Powder, Kadrak."
--   (BT 50656); comments on 13808 (2011-08-26 reply) and 13815 (2011-02-05): a lost powder is replaced by Kadrak. The
--   powder 45710 (unique) summons Krokk, the giver and ender of 13815 / 13865 and giver of 13870, whose reward takes it.
-- Ours: neither TDB has the option row (the sniffs did not need it), so its conditions are ours: no powder in bags or
--   bank, and 13808 in the log or rewarded, and 13870 As Good as it Gets not rewarded. (Retail refused it after 13808 was
--   handed in - a reported bug, not reproduced.) Choice point: the three condition rows.

DELETE FROM `gossip_menu_option` WHERE `MenuID` = 10481 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(10481, 0, 0, 'I require more of the Secret Signal Powder, Kadrak.', 50656, 1, 1, 0, 0, 0, 0, '', 0, 0);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10481 AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 10481, 0, 0, 0, 2,  0, 45710, 1,  1, 1, 0, 0, '', 'Kadrak - powder option only without a Secret Signal Powder (bags or bank)'),
(15, 10481, 0, 0, 0, 47, 0, 13808, 74, 0, 0, 0, 0, '', 'Kadrak - powder option with Mission Improbable in the log or rewarded'),
(15, 10481, 0, 0, 0, 47, 0, 13870, 64, 0, 1, 0, 0, '', 'Kadrak - powder option until As Good as it Gets is rewarded');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 33837 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(33837, 0, 0, 1, 62, 0, 100, 0, 10481, 0, 0, 0, 0, 56, 45710, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Kadrak - On Gossip Option 0 Selected - Add Item Secret Signal Powder'),
(33837, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Kadrak - Linked - Close Gossip');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 33837;

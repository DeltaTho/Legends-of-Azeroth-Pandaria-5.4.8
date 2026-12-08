-- Mulgore C-F4: Skorn Whitecloud menu 24 (vendor option, text 521/522)
-- Sourced = both retail TDBs (1210 and 442) / Wowhead / wiki as cited per line; ours = anything marked 'ours'. Idempotent.
-- C-F4 (770 / 861, Skorn Whitecloud 3052): menu 24 as both TDBs. The old SD2 script npc_skorn_whitecloud sent text 522
-- always and built no vendor option, so his 10 vendor items (npcflag VENDOR|REPAIR) could not be bought and the
-- "You killed Ghost Howl. You're a stud!" text 521 never showed.
UPDATE `creature_template` SET `ScriptName` = '' WHERE `entry` = 3052;
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 24 AND `OptionID` = 1;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(24, 1, 1, 'Let me browse your goods.', 2823, 3, 128, 0, 0, 0, 0, '', 0, 0);
-- texts: 521 once 770 is rewarded, 522 otherwise (TDB conditions); the story option has no condition in either TDB
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 24 AND `SourceEntry` IN (521, 522);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 24 AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(14, 24, 521, 0, 0, 8, 0, 770, 0, 0, 0, 0, 0, '', 'Skorn Whitecloud - text 521 once The Demon Scarred Cloak is rewarded'),
(14, 24, 522, 0, 0, 8, 0, 770, 0, 0, 1, 0, 0, '', 'Skorn Whitecloud - text 522 until The Demon Scarred Cloak is rewarded');

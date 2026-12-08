-- Lost Isles: Foreman Dampwick's two gossip options at the Kaja'mite Cavern (dossier L1 F6a, 14021 Miner Troubles / 14248).
--
-- Sourced (both TDBs, menu 10677; comment 2011-02-07 [+29]; wiki Miner Troubles / Foreman Dampwick):
--   option 0 "Er, Dampwick, I need another miner...." (BroadcastText 36020) -> menu 10712 (npc_text 14869 "What?! You think I'm
--   made out of miners? How bad can it be in there?"); option 1 "Refresh my memory on the whole kaja'mite thing." (36520) ->
--   menu 10823 (npc_text 15007). The gossip_menu rows and texts already exist; menu 10677 had no options.
-- Ours: option 0 is shown only while 14021 is in the log and incomplete (the TDBs have no condition; with no miner script it
-- would mean nothing outside the quest).
-- The new miner itself is C++: npc_Mechumide (loi_npc_foreman_dampwick) OnGossipSelect(menu 10677, option 0) spawns the miner
-- and cart as on accept and returns false so the core shows menu 10712 (LI-C1, brief B2 (i)). Ship together.
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 10677 AND `OptionID` IN (0, 1);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`,
  `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(10677, 0, 0, 'Er, Dampwick, I need another miner....', 36020, 1, 1, 10712, 0, 0, 0, '', 0, 0),
(10677, 1, 0, 'Refresh my memory on the whole kaja''mite thing.', 36520, 1, 1, 10823, 0, 0, 0, '', 0, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10677 AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
  `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 10677, 0, 0, 0, 9, 0, 14021, 0, 0, 0, 0, 0, '', 'Foreman Dampwick - "I need another miner" only while Miner Troubles is in the log');

-- Lost Isles (LI-Q2): Assistant Greely's question about the rocket boots (dossiers L3 F08 = L6 F12 = L4 D; built once).
-- Sourced: TDB both menu 11082 option 0 "Greely, why do the Super Booster Rocket Boots only work on the zombies?"
-- (BroadcastText 38722) -> menu 11088 (npc_text 15428, already in mop_world); comment npc 38124 2010-12-11 [+21] quotes
-- the option and her rant, "in this version of her" (the Lost Peak Greely of Rockin' Powder).
-- Ours: shown from Up the Volcano rewarded until Rocket Boot Boost is rewarded (the TDBs have no condition; menu 11082
-- is shared by every Greely of the island, from the town to the lumber yard).
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 11082 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(11082,0,0,'Greely, why do the Super Booster Rocket Boots only work on the zombies?',38722,1,1,11088,0,0,0,'',0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 11082 AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,11082,0,0,0,8,0,24940,0,0,0,0,0,'','Greely boots question: after Up the Volcano'),
(15,11082,0,0,0,47,0,24952,11,0,0,0,0,'','Greely boots question: until Rocket Boot Boost is rewarded');

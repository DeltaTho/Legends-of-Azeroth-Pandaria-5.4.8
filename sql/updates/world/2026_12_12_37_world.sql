-- Lost Isles: Brett "Coins" McQuid sells his Recovered Supplies again (dossier L3 F02).
--
-- Brett 38381 has npcflag VENDOR and six npc_vendor rows, but his gossip menu 11009 had no option, so his goods could not be
-- reached. Sourced: both TDBs, menu 11009 option 0 "I would like to buy from you." (vendor; BroadcastText 2583 is that text).
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 11009 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(11009,0,1,'I would like to buy from you.',2583,3,128,0,0,0,0,'',0,0);

-- Lost Isles (LI-Q2): Gobber's bank option (dossier L5 F13).
-- Sourced: TDB both gossip menu 11248 option 0 "Gobber, I need to look in my pack." (icon 6, BroadcastText 41362) ->
-- bank; comment 25122 2010-12-09 [+4] ("that blobby character that gives you access to the bank"). Gobber 38746 has the
-- BANKER npcflag already; the option was missing, so he had nothing to click.
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 11248 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(11248,0,6,'Gobber, I need to look in my pack.',41362,9,131072,0,0,0,0,'',0,0);

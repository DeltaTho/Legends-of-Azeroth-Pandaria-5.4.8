-- Ashenvale, Dagrun Ragehammer 34303 (Weaponsmith, Zoram'gar): vendor and repair as both TDBs (npcflag 4227 = gossip,
-- questgiver, vendor, repair; unit_flags 768 = IMMUNE_TO_PC) and their menu 10487 option 0 "I would like to buy from you."
-- (BT 14967). His 10 npc_vendor rows already exist; Wowhead lists him with a "Sells" tab. The TDB's option 1 (BT 162138,
-- War of the Thorns, 8.0) is a later client and is not added.
UPDATE `creature_template` SET `npcflag`=4227, `unit_flags`=`unit_flags`|256 WHERE `entry`=34303;
DELETE FROM `gossip_menu_option` WHERE `MenuID`=10487 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(10487,0,1,'I would like to buy from you.',14967,3,128,0,0,0,0,'',0,0);

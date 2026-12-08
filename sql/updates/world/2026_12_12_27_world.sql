-- Lost Isles: Kilag's "lost my scout" gossip option at the Wild Overlook (dossier L2 F3, 14238 Infrared = Infradead).
--
-- Sourced: wiki Infrared = Infradead (Objectives / Notes: "If something happens to your Orc Scout, return to Kilag"); option
-- "Kilag, I... uh, somehow... er, lost my scout." (BroadcastText 36148); reply "You two be more careful! There are only so many of
-- us!" (36149 = npc_text 14868, already in gossip menu 10711); retail spell 68346 "New Orc Scout from Gossip".
-- Ours: shown only while 14238 is in the log and incomplete.
-- The new scout is C++: npc_killag_sangrecroc (loi_npc_kilag_overlook) OnGossipSelect(menu 10708, option 0) despawns the player's
-- old 36100, removes 68338 and casts 68344 on him as on accept, then lets the core show menu 10711 (LI-C1). Ship together:
-- without it the option only shows the reply.
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 10708 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(10708,0,0,'Kilag, I... uh, somehow... er, lost my scout.',36148,1,1,10711,0,0,0,'',0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10708 AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10708,0,0,0,9,0,14238,0,0,0,0,0,'','Kilag Gorefang - lost-scout option while Infrared = Infradead is in the log (incomplete)');

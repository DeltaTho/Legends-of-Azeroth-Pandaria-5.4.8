-- Kezan: The New You (14109 / 14110) - each Swindle Street merchant has a line for a player who already bought from him
-- (walk K3-M2).
--
-- Mop: once the piece is bought the merchant shows his greeting again (or his can't-afford text, 2026_12_11_19).
-- Sourced: BroadcastText 35397 (Gappy Silvertooth: "You already gots the shiniest bling on the island, $g brother : sister;!"),
-- 35400 (Szabo: "Szabo already made you an outfit worthy of a trade prince..."), 35399 (Missa Spekkies: "There's no warranty on
-- those shades yous bought!"); no npc_text or gossip row in mop or either TDB.
-- Ours: npc_text 3150003-3150005 (this cycle's guid range) on menus 10620 / 10622 / 10624, shown while the player has the
-- piece (bags or bank). Their ids are the highest in each menu, so they win over the greeting and the can't-afford text.
DELETE FROM `npc_text` WHERE `ID` IN (3150003,3150004,3150005);
INSERT INTO `npc_text` (`ID`,`text0_0`,`text0_1`,`BroadcastTextID0`,`lang0`,`Probability0`) VALUES
(3150003,'You already gots the shiniest bling on the island, $g brother : sister;!','',35397,0,1),
(3150004,'Szabo already made you an outfit worthy of a trade prince. Move along now, you are scaring all of Szabo''s customers away.','',35400,0,1),
(3150005,'','There''s no warranty on those shades yous bought!',35399,0,1);
DELETE FROM `gossip_menu` WHERE (`MenuID`=10620 AND `TextID`=3150003) OR (`MenuID`=10622 AND `TextID`=3150004) OR (`MenuID`=10624 AND `TextID`=3150005);
INSERT INTO `gossip_menu` (`MenuID`,`TextID`,`VerifiedBuild`) VALUES (10620,3150003,0),(10622,3150004,0),(10624,3150005,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND ((`SourceGroup`=10620 AND `SourceEntry`=3150003) OR (`SourceGroup`=10622 AND `SourceEntry`=3150004) OR (`SourceGroup`=10624 AND `SourceEntry`=3150005));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,10620,3150003,0,0,2,0,47045,1,1,0,0,0,'','Gappy Silvertooth: already sold you the Shiny Bling'),
(14,10622,3150004,0,0,2,0,47046,1,1,0,0,0,'','Szabo: already made you the Hip New Outfit'),
(14,10624,3150005,0,0,2,0,47047,1,1,0,0,0,'','Missa Spekkies: already sold you the Cool Shades');

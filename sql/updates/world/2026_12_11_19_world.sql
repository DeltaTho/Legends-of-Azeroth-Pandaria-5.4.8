-- Kezan: The New You (14109 / 14110) - the Swindle Street merchants greet you normally and say you can't afford them only when
-- you lack the macaroons; the male buy option goes once the piece is bought (dossier KB, KB-4a / KB-4b).
--
-- Mop: gossip menus 10620 (Gappy Silvertooth), 10622 (Szabo), 10624 (Missa Spekkies) each list a greeting and a can't-afford
-- text with no conditions. Player::GetGossipTextId keeps the last row that passes, so every visit shows the can't-afford text
-- - for Gappy npc_text 14699, which does not exist ("Missing npc_text"). The buy option's male copy (ElseGroup 1, 14109) lacks
-- the "not bought yet" check the female copy has, so a second click fails on the item's max count.
-- Sourced: BroadcastText 35356 (Gappy: "What up, G? Don't look like you gots enough macaroons..."), the prices in
-- SpellReagents.db2 (66780 Shiny Bling 5, 66781 Hip New Outfit 3, 66782 Cool Shades 2 Stack of Macaroons 47044).
-- Ours: the conditions (the TDBs carry the same two rows per menu without them, and no npc_text 14699).
DELETE FROM `npc_text` WHERE `ID`=14699;
INSERT INTO `npc_text` (`ID`,`text0_0`,`text0_1`,`BroadcastTextID0`,`lang0`,`Probability0`) VALUES
(14699,'What up, G? Don''t look like you gots enough macaroons to afford the class of bling I specialize in.$B$BYou might want to get yoself up to the bank. Dig?','',35356,0,1);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup` IN (10620,10622,10624) AND `SourceEntry` IN (14699,14701,14704);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,10620,14699,0,0,2,0,47044,5,0,1,0,0,'','Gappy Silvertooth: can''t-afford text with fewer than 5 Stack of Macaroons'),
(14,10622,14701,0,0,2,0,47044,3,0,1,0,0,'','Szabo: can''t-afford text with fewer than 3 Stack of Macaroons'),
(14,10624,14704,0,0,2,0,47044,2,0,1,0,0,'','Missa Spekkies: can''t-afford text with fewer than 2 Stack of Macaroons');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup` IN (10620,10622,10624) AND `SourceEntry`=0 AND `ElseGroup`=1 AND `ConditionTypeOrReference`=2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10620,0,0,1,2,0,47045,1,1,1,0,0,'','Gappy Silvertooth: buy option (14109) only without Shiny Bling'),
(15,10622,0,0,1,2,0,47046,1,1,1,0,0,'','Szabo: buy option (14109) only without Hip New Outfit'),
(15,10624,0,0,1,2,0,47047,1,1,1,0,0,'','Missa Spekkies: buy option (14109) only without Cool Shades');

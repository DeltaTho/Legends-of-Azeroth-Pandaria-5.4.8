-- Azshara: Subject Nine greets a player according to how far he is with her (gossip_menu 10806).
-- Before: the four texts had no conditions and Player::GetGossipTextId keeps the last match, so everybody got 15079, the
-- "un-augmented clone" text, from the first visit.
-- Sourced: the clone text is what she says after she has left on the rocket (Wowhead 2012-08-05; 2010-09-05 reply
-- "after finishing her quest chain"). Ours: the windows of 14983 and 15002, read off their wording (BroadcastText 36455
-- muses on her race while you work for her; 36486 "the continued development of our working relationship").
-- The four windows exclude each other, so the order in which the rows load does not matter.
--   14982 before Nine's Plan is taken; 14983 while it is in the log; 15002 after it; 15079 after Raptor Raptor Rocket.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 10806;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,10806,14982,0,0,47,0,14408,74,0,1,0,0,'','Subject Nine - text 14982 until Nine''s Plan is taken'),
(14,10806,14983,0,0,47,0,14408,10,0,0,0,0,'','Subject Nine - text 14983 while Nine''s Plan is in the log (ours)'),
(14,10806,15002,0,0,47,0,14408,64,0,0,0,0,'','Subject Nine - text 15002 after Nine''s Plan (ours)'),
(14,10806,15002,0,0,47,0,14422,64,0,1,0,0,'','Subject Nine - text 15002 until Raptor Raptor Rocket is rewarded'),
(14,10806,15079,0,0,47,0,14422,64,0,0,0,0,'','Subject Nine - clone text 15079 after Raptor Raptor Rocket');

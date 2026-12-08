-- Kezan: Coach Crosscheck's gossip, and the reward texts of 24567 Report for Tryouts and 24520 Give Sassy the News (walk K2,
-- W1 / M4).
--
-- Mop: gossip menu 10884 (Coach) lists 15121 ("No team's ever come back from this far behind!", BT 36979) and 17551; the last
-- row wins and npc_text 17551 is the placeholder "Missing npc_text", so every visit shows that. 24567's reward text says "my
-- boy" to everyone; 24520's has lost "<Sassy looks panicked for a moment.>", its paragraph breaks and its emotes.
-- Sourced: TDB 4.4.2 / 12.1.0 npc_text 17551 = BroadcastText 49190 ("I got a very bad feeling about this, $n..."); wiki 24520
-- Notes (36979 during the game, 49190 after the dragon); TDB 4.4.2 / 12.1.0 quest_offer_reward 24567 ("my $g boy : girl;",
-- emote 5) and 24520 (the panicked line, $B breaks, emotes 5 / 273 with 1000 ms delay).
-- Ours: the condition on 17551 (28414 or 24503 rewarded; the TDBs have none, and last-wins would show it from the start).
UPDATE `npc_text` SET `text0_0`='I got a very bad feeling about this, $n. I think the smart play now is to get yourself off of the island any way that you can.$B$BI''m going see if I can get into the Trade Prince''s Town-In-A-Box.', `text0_1`='', `BroadcastTextID0`=49190, `lang0`=0, `Probability0`=1 WHERE `ID`=17551;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=10884 AND `SourceEntry`=17551;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,10884,17551,0,0,8,0,28414,0,0,0,0,0,'','Coach Crosscheck: bad feeling after Fourth and Goal (28414)'),
(14,10884,17551,0,1,8,0,24503,0,0,0,0,0,'','Coach Crosscheck: bad feeling after Fourth and Goal (24503)');
UPDATE `quest_offer_reward` SET `Emote1`=5, `RewardText`='There you are, my $g boy : girl;! Quick, there''s no time to waste! We need to get one of these shredders back in working order.$B$BI''m bringing you off the bench... you''re going to win the game and the title for us!' WHERE `ID`=24567;
UPDATE `quest_offer_reward` SET `Emote1`=5, `Emote2`=273, `EmoteDelay2`=1000, `RewardText`='You''re kidding, right?! DEATHWING?!!!$B$B<Sassy looks panicked for a moment.>$B$BOkay, this''ll work out just fine. We''ll throw your party and by the time it''s over, I''m sure that the dragon will be long gone and the ground will stop shaking.$B$BIf not, we can always charter a ship off of the island.' WHERE `ID`=24520;

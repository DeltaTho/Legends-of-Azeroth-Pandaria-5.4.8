-- Kezan: Life of the Party (14113 / 14153) - the party outfit is worn in KTC Headquarters while the quest is in progress, not
-- zone-wide until the hand-in (walk K3-M1).
--
-- Mop: spell_area 66928 (male, 14113) / 66927 (female, 14153) on zone 4737, quest_start_status 74 (in progress, complete,
-- rewarded - capped by quest_end 11): the outfit and its 66985 disarm (main hand, off hand, ranged) apply anywhere in Kezan from
-- accept to hand-in, COMPLETE included, so a player who walks out at 10/10 stays disarmed.
-- Sourced: TDB 4.4.2 and 12.1.0: both rows on area 4765 (KTC Headquarters), quest_start_status 8, quest_end_status 11, autocast
-- (flags 3), gender 0 / 1 - the same area and states as the party bar 66908 (2026_12_11_16).
DELETE FROM `spell_area` WHERE `spell` IN (66927,66928) AND `quest_start` IN (14113,14153);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(66927,4765,14153,14153,0,0,1,1,8,11),
(66928,4765,14113,14113,0,0,0,1,8,11);

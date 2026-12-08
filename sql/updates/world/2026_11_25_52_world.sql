-- Drowned Sorrows (26055): Captain Steelgut's texts and emotes. Sourced: TDB 4.4.2 rows, taken as they are; nothing here is ours.
-- His incomplete reply with the /chicken emote (EmoteOnIncomplete 19; Wowhead 2014-01-16: "talk to the questgiver again after accepting the
-- quest, but BEFORE completing the objective, and he'll do the /chicken emote at you, and call you a coward"; warcraft.wiki.gg Progress),
-- his three talk emotes while offering the quest, the talk emote and the $b breaks of his reward text (warcraft.wiki.gg Completion).
DELETE FROM `quest_details` WHERE `ID` = 26055;
INSERT INTO `quest_details` (`ID`,`Emote1`,`Emote2`,`Emote3`,`Emote4`,`EmoteDelay1`,`EmoteDelay2`,`EmoteDelay3`,`EmoteDelay4`,`VerifiedBuild`) VALUES
(26055,1,1,1,0,0,0,0,0,0);

DELETE FROM `quest_request_items` WHERE `ID` = 26055;
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`CompletionText`,`VerifiedBuild`) VALUES
(26055,0,19,'Bah, maybe I should go kill those naga scum myself.  It''s obvious you''re not goin'' to do it.$b$bMaybe I can find some knitting needles so you can keep yourself busy.',0);

UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0,
`RewardText` = 'Nice work out there, $n.$b$bThose scum deserved what they got. While nothin'' will ever bring me ship or me crew back, the death of those naga gives me some solace.'
WHERE `ID` = 26055;

-- Shakes O'Breen (26336, the Alliance breadcrumb from Skuerto): Shakes' talk emotes while offering it and the $B break of his reward text.
-- Sourced: TDB 4.4.2 rows, taken as they are (quest_details 1,1; offer reward without emotes); nothing here is ours.
DELETE FROM `quest_details` WHERE `ID` = 26336;
INSERT INTO `quest_details` (`ID`,`Emote1`,`Emote2`,`Emote3`,`Emote4`,`EmoteDelay1`,`EmoteDelay2`,`EmoteDelay3`,`EmoteDelay4`,`VerifiedBuild`) VALUES
(26336,1,1,0,0,0,0,0,0,0);

UPDATE `quest_offer_reward` SET `Emote1` = 0, `Emote2` = 0, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0,
`RewardText` = 'Ahoy, $c. Any friend of Skuerto is a friend of mine.$B$BYou''ll find plenty of work needs doin'' around here. We''re not sittin'' in this cove twiddlin'' our thumbs by choice.'
WHERE `ID` = 26336;

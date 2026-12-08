-- Mulgore A-09: quest window emotes of the Earthmother chain
-- Sourced = both retail TDBs (1210 and 442) / Wowhead / wiki as cited per line; ours = anything marked 'ours'. Idempotent.
-- A-09 Quest window emotes as both TDBs (quest_details missing in mop; quest_offer_reward emotes 0 in mop)
DELETE FROM `quest_details` WHERE `ID` IN (20440,20441,24440,24441,24456,24457,24523,24524,24540,24550);
INSERT INTO `quest_details` (`ID`,`Emote1`,`Emote2`,`Emote3`,`Emote4`,`EmoteDelay1`,`EmoteDelay2`,`EmoteDelay3`,`EmoteDelay4`,`VerifiedBuild`) VALUES
(20440,1,1,0,0,0,0,0,0,0),(20441,1,1,0,0,0,0,0,0,0),(24440,0,1,0,0,0,0,0,0,0),(24441,0,1,0,0,0,0,0,0,0),
(24456,50,1,50,1,0,0,0,0,0),(24457,1,1,0,0,0,0,0,0,0),(24523,0,1,0,0,0,0,0,0,0),(24524,0,1,0,0,0,0,0,0,0),
(24540,0,1,0,0,0,0,0,0,0),(24550,29,1,0,0,0,0,0,0,0);
UPDATE `quest_offer_reward` SET `Emote1`=2 WHERE `ID` IN (20441,24441,24457,24523);
UPDATE `quest_offer_reward` SET `Emote1`=1, `Emote2`=2, `EmoteDelay2`=1000 WHERE `ID`=24440;
UPDATE `quest_offer_reward` SET `Emote1`=50, `Emote2`=50, `Emote3`=50, `Emote4`=1 WHERE `ID`=24456;
UPDATE `quest_offer_reward` SET `Emote1`=3 WHERE `ID`=24550;

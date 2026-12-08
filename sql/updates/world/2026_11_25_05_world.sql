-- Northfold Manor (26093): the progress text Captain Nials shows while the quest is unfinished. Sourced: TDB 4.4.2
-- quest_request_items (VerifiedBuild 58558) and warcraft.wiki.gg "Progress"; mop had no row, so no progress page.
DELETE FROM `quest_request_items` WHERE `ID` = 26093;
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`CompletionText`,`VerifiedBuild`) VALUES
(26093,0,0,'This is vital to the survival of Stromgarde, $n. Do not waste time.',0);

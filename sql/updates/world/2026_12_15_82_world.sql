-- Azshara: quest texts of Subject Nine's chain.
-- 1. Nine's Plan 14408 offer-reward text: the opening emote and the paragraph breaks were lost (both TDBs, wiki "Completion").
UPDATE `quest_offer_reward` SET `RewardText` = '<The raptor snatches the paperwork in her prehensile claws and holds the schematics up to her face, clucking her pointed teeth dismissively.>$B$BThese are like the scrawling of children. Common sense precludes the routing of control hydraulics so near to the secondary stage burners! Still, this is salvageable.$B$BDo you know how to refactor fuel matrixes for pressure variations at a fixed acceleration? No? Very well, perhaps you can do something else for me while I reconfigure the rocket...' WHERE `ID` = 14408;

-- 2. Raptor Raptor Rocket 14422 progress text (TDB 12.1 quest_request_items; wiki "Progress"); there was no row.
DELETE FROM `quest_request_items` WHERE `ID` = 14422;
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`CompletionText`,`VerifiedBuild`) VALUES
(14422,0,0,'My beautiful children may attempt to bite you upon release, but at their stage of physical development, it is unlikely that their attacks will be fatal.',32305);

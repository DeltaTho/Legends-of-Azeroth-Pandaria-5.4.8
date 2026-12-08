-- Camp Narache quest texts: givers talk while the quest text shows, and the progress window has its line.
--
-- (a) Sourced: TDB 4.4.2 quest_details on all 24 (TDB 12.1.0 agrees on the 16 it has): talk (1) / talk, 24215 point (25)
-- then talk. Mop has none, so the givers stand still while the quest text shows.
-- (b) Sourced: TDB 4.4.2 quest_request_items; Wowhead MoP Classic shows the same lines on 14452 14455 24852 24861 27020 27021
-- 27023 27067 and the wiki on 14459 14461. Mop has no row for these eleven, so talking to the ender before the quest is done
-- opens an empty window. 27066 (priest) has only a copy of the warrior's charge line in 4.4.2 and nothing on Wowhead: left out.
-- The existing rows (3091-3094 14456 14460 27014 27015 31165) are not touched.
DELETE FROM `quest_details` WHERE `ID` IN (3091, 3092, 3093, 3094, 14449, 14452, 14455, 14456, 14458, 14459, 14460, 14461, 23733, 24215, 24852, 24861, 27014, 27015, 27020, 27021, 27023, 27027, 27066, 27067);
INSERT INTO `quest_details` (`ID`, `Emote1`, `Emote2`, `Emote3`, `Emote4`, `EmoteDelay1`, `EmoteDelay2`, `EmoteDelay3`, `EmoteDelay4`, `VerifiedBuild`) VALUES
(3091, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(3092, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(3093, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(3094, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(14449, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(14452, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(14455, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(14456, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(14458, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(14459, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(14460, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(14461, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(23733, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(24215, 25, 1, 0, 0, 0, 0, 0, 0, 0),
(24852, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(24861, 0, 1, 0, 0, 0, 0, 0, 0, 0),
(27014, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(27015, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(27020, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(27021, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(27023, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(27027, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(27066, 1, 1, 0, 0, 0, 0, 0, 0, 0),
(27067, 1, 1, 0, 0, 0, 0, 0, 0, 0);
DELETE FROM `quest_request_items` WHERE `ID` IN (14452, 14455, 14459, 14461, 24852, 24861, 27020, 27021, 27023, 27027, 27067);
INSERT INTO `quest_request_items` (`ID`, `EmoteOnComplete`, `EmoteOnIncomplete`, `CompletionText`, `VerifiedBuild`) VALUES
(14452, 0, 0, 'Get in there, $n! We won''t let any past. I want you in the midst of them, scattering them left and right!', 0),
(14455, 0, 0, 'The roots still thrive.  You must stop as many of the thorncallers as you can.', 0),
(14459, 0, 0, 'I can still see many of them from here, $n.  More should fall.', 0),
(14461, 0, 0, 'Have all the troughs been burned?', 0),
(24852, 0, 0, 'Not enough have returned, $n. Return and free more of our people. Be brave!', 0),
(24861, 0, 6, 'Do not be shy, $n. I am honored to have you lay the final offering.', 0),
(27020, 0, 1, 'Have you mastered the charge?', 0),
(27021, 0, 1, 'Have you mastered the charge?', 0),
(27023, 0, 1, 'Have you mastered the use of your first seal and judgement?', 0),
(27027, 0, 1, 'Have you mastered Primal Strike?', 0),
(27067, 0, 1, 'Have you seen to the injured of the wounded?', 0);

-- Stranglethorn Vale (Cape), Explorers' League Digsite and Hardwrench Hideaway side quests in the sourced order
-- (internal notes E2.md F1-F3, F5-F10; plan S2).
-- Sourced: Dask is no giver of 26826 and one Dask quest per player (both TDBs, Wowhead series); Linzi's three quests after Too Big For
-- His Britches (26818 2012-09-29 [+12], 26820 2011-12-18 [+3], 26819 2010-12-23 [+5], 44083 2012-07-08 [+5]); Primal Reagents and the
-- Chromascope after the Holy Water (2011-03-24 [+2] / [+8]); I'm A Huge Liar after both (wiki "Primal Reagents & Chromascope", quest
-- text); a goblin takes Akiris or It's You!!, not both (2010-12-25 [+11], 2011-06-17 [+12]); 26493 after 26450 and an Akiris quest,
-- 26494 after 26493 (26495 2014-09-05 [+10], 2011-02-01 [+13]; plan Q12 default yes, paired with S6's 26495 row: group G9).
-- Ours: 26825 left open for To the Cape! and walk-in players (the TDBs' PrevQuestID 28702 on it would strand them); 26824 after 26817
-- (from the texts); one Holy Water per route, 26433 after Skeezy's 26404, 26590 for everyone else (from the texts).
-- Core rules used: PrevQuestID > 0 = rewarded; quests pointing here by NextQuestID are OR-ed with it unless their ExclusiveGroup is
-- negative (then all of the group); a positive ExclusiveGroup = only one of the group. "A and B" is written with conditions 19.
-- The quests named in the negated / goblin rows (26404, 26489) are Horde / goblin quests asked of Horde / goblin players only.

-- F1 26825 / 26826
DELETE FROM `creature_queststarter` WHERE `id`=44099 AND `quest`=26826;
UPDATE `quest_template_addon` SET `PrevQuestID`=0, `ExclusiveGroup`=26825 WHERE `ID`=26825;
UPDATE `quest_template_addon` SET `PrevQuestID`=28702, `ExclusiveGroup`=26825 WHERE `ID`=26826;

-- F2 Linzi's quests after 26823 Too Big For His Britches
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (26818,26823),(26820,26823) ON DUPLICATE KEY UPDATE `PrevQuestID`=VALUES(`PrevQuestID`);
UPDATE `quest_template_addon` SET `PrevQuestID`=26823 WHERE `ID`=26819;

-- F3 26824 Results: Inconclusive after 26817 Perfectly Pure (ours)
UPDATE `quest_template_addon` SET `PrevQuestID`=26817 WHERE `ID`=26824;

-- F5 one Holy Water per route (ours); F6 Primal Reagents / Chromascope after either; F9 26493 after 26450 and 26487 or 26489
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`,`ExclusiveGroup`) VALUES (26433,26404,26433),(26590,0,26433) ON DUPLICATE KEY UPDATE `PrevQuestID`=VALUES(`PrevQuestID`), `ExclusiveGroup`=VALUES(`ExclusiveGroup`);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry` IN (26590,26434,26592,26493);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,26590,0,0,8,0,26404,0,0,1,0,0,'','The Holy Water of Clarity (26590): not after Above My Pay Grade - that route gets 26433'),
(19,0,26434,0,0,8,0,26433,0,0,0,0,0,'','Primal Reagents of Power: after The Holy Water of Clarity (26433)'),
(19,0,26434,0,1,8,0,26590,0,0,0,0,0,'','Primal Reagents of Power: or after The Holy Water of Clarity (26590)'),
(19,0,26592,0,0,8,0,26433,0,0,0,0,0,'','Diffractory Chromascope: after The Holy Water of Clarity (26433)'),
(19,0,26592,0,1,8,0,26590,0,0,0,0,0,'','Diffractory Chromascope: or after The Holy Water of Clarity (26590)'),
(19,0,26493,0,0,8,0,26450,0,0,0,0,0,'','There''s Somebody Out There Who Wants It: after If They''re Just Going to Leave Them Lying Around...'),
(19,0,26493,0,0,8,0,26487,0,0,0,0,0,'','There''s Somebody Out There Who Wants It: and Akiris by the Bundle (26487)'),
(19,0,26493,0,1,8,0,26450,0,0,0,0,0,'','There''s Somebody Out There Who Wants It: after If They''re Just Going to Leave Them Lying Around...'),
(19,0,26493,0,1,8,0,26489,0,0,0,0,0,'','There''s Somebody Out There Who Wants It: or It''s You!! (26489, goblins)');

-- F7 26435 after both 26434 and 26592 (negative group: all of it)
UPDATE `quest_template_addon` SET `NextQuestID`=26435, `ExclusiveGroup`=-26434 WHERE `ID` IN (26434,26592);

-- F8 a goblin takes one Akiris quest
INSERT INTO `quest_template_addon` (`ID`,`ExclusiveGroup`) VALUES (26487,26487),(26489,26487) ON DUPLICATE KEY UPDATE `ExclusiveGroup`=VALUES(`ExclusiveGroup`);

-- F10 26494 Mixmaster Jasper after 26493 (pending Q12, default yes; S6 gives 26495 the same row)
UPDATE `quest_template_addon` SET `PrevQuestID`=26493 WHERE `ID`=26494;

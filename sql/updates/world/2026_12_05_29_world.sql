-- Stranglethorn Vale (Cape), 26452 Gurubashi Challenge after 26451; 3721 An OOX of Your Own needs all three rescues
-- (internal notes G.md M3, 3721, G-B, G-J; plan S2).
-- Sourced: the daily opens once Free-For-All Arena Combat is handed in (2010-11-23 [+22], 2011-01-22 [+17]; neither TDB has it).
-- An OOX of Your Own after all three rescues, OOX-17/TN 648, OOX-09/HL 836, OOX-22/FE 25476 (2011-11-06 [+183], 2011-05-08 [+24],
-- 2011-02-28 [+20]). Today 648 and 25476 sit in group -648 and 836 in none, so 836 alone (or 648 + 25476 without 836) opened 3721:
-- SatisfyQuestDependentPreviousQuests returns on the first rewarded previous quest whose group is not negative. 836 joins -648 (its
-- PrevQuestID 485 stays; a negative group never blocks taking a quest). 836 is a Hinterlands quest (region merged): only 3721 moves.

UPDATE `quest_template_addon` SET `PrevQuestID`=26451 WHERE `ID`=26452;
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-648 WHERE `ID`=836;

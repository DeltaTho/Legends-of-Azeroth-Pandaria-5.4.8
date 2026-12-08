-- Ashenvale, 13730 Playing With Felfire: offered by Draaka (33726) only after 13803 Blood of the Weak is handed in.
-- Sourced: Wowhead comments 2011-01-13 [+33], 2011-07-18 [+99], 2012-04-07 [+22] ("look for the ! over the demolisher when
-- you get back outside" after Blood of the Weak). Both TDBs have PrevQuestID 0 (a sniff cannot see prerequisites).
UPDATE `quest_template_addon` SET `PrevQuestID`=13803 WHERE `ID`=13730;

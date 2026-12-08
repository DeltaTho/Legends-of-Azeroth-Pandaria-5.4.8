-- Ashenvale, 13841 All Apologies: offered by Draaka (33726) only after 13798 Rain of Destruction is handed in.
-- Sourced: Wowhead comments 2010-12-24 [+34], 2011-05-17 [+5], 2011-07-18 [+99] ("once you finish the imp quest"); wiki
-- Rain of Destruction "next". Both TDBs have PrevQuestID 0.
UPDATE `quest_template_addon` SET `PrevQuestID`=13798 WHERE `ID`=13841;

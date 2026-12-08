-- Kezan: the level 3 class quests follow Rolling with my Homies (dossier KA, F-06, KA-06).
--
-- Mop: 14007-14013 (Steady Shot, Frost Nova, Learning the Word, Eviscerate, Primal Strike, Corruption, Charge) need 14069.
-- Sourced: TDB 4.4.2 and 12.1.0: PrevQuestID 14071 for all seven.
UPDATE `quest_template_addon` SET `PrevQuestID`=14071 WHERE `ID` IN (14007,14008,14009,14010,14011,14012,14013);

-- Kezan: the mage's level 3 quest 14008 is called Frost Nova (coverage audit 1.2; dossier KA, 14007-14013 Leads).
--
-- Mop: LogTitle "Arcane Missiles" (VerifiedBuild 15595, the 4.3.4 title from when mages learned Arcane Missiles at 3), while
-- the objective, the log text and Fizz Lighter's line all ask for Frost Nova (objective 265035 "Reach Level 3 to Learn Frost
-- Nova", spell 122).
-- Sourced: Wowhead MoP Classic quest=14008 "Frost Nova" (page title and every mention; no mention of Arcane Missiles). The quest
-- title is server data (quest query), so this is a data error here, not how 5.4.8 shipped. TDB 4.4.2's "Arcane Missiles" is the
-- Cataclysm title.
UPDATE `quest_template` SET `LogTitle`='Frost Nova' WHERE `ID`=14008;

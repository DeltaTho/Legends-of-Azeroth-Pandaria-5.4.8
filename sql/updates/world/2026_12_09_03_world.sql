-- Camp Narache class quests from level 2 (ruling R2, shared with the Valley of Trials; drop this file if R2 is refused).
--
-- Sourced: Wowhead MoP Classic "Requires level 2" on all twelve non-monk class quests; mop's own 5.x monk pair 31165/31166
-- already has MinLevel 2. TDB 4.4.2 and the wiki have 3 (the Cataclysm value). The practice quests still need level 3 to
-- finish: their learn-spell objective (the spells come at 3) holds them open.
UPDATE `quest_template` SET `MinLevel` = 2 WHERE `ID` IN (3091, 3092, 3093, 3094, 27014, 27015, 27020, 27021, 27023, 27027, 27066, 27067);

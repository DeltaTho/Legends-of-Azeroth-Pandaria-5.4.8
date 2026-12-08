-- Kezan: Life of the Party (14113 / 14153) - the Awesome Party Ensemble action bar is given while the quest is in progress in
-- KTC Headquarters (dossier KB, KB-1; blocks both quests).
--
-- Mop: nothing casts 66908 "Awesome Party Ensemble" (aura 293, OverrideSpellData 122 = Bubbly / Bucket / Dance / Fireworks /
-- Hors d'oeuvres 66909-66913), so no player can entertain a single partygoer and neither quest can be completed.
-- Sourced: TDB 4.4.2 and 12.1.0: spell_area 66908 area 4765 (KTC Headquarters) for 14113 and for 14153, gender any, autocast,
-- quest_start_status 8 (in progress), quest_end = the same quest, quest_end_status 11; wiki Life of the Party (the bar),
-- Wowhead 2010-07-16 [+40], 2011-01-30 [+5].
-- What the player sees: on accept (in HQ) the action bar becomes the five party actions and the Hot Rod keys aura 91551 goes
-- (its spell_area row excludes 66908); leaving area 4765 drops the bar, coming back restores it; at 10/10 the bar goes.
DELETE FROM `spell_area` WHERE `spell`=66908 AND `area`=4765 AND `quest_start` IN (14113,14153);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(66908,4765,14113,14113,0,0,2,1,8,11),
(66908,4765,14153,14153,0,0,2,1,8,11);

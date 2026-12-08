-- Kezan: lines for the homie followers Ace, Gobber and Izzy (dossier KA, F-10, KA-19; event brief E1, built by K-C1).
--
-- Mop: the summoned homies 34957 Ace / 34958 Gobber / 34959 Izzy (npc_homies_summon) have no creature_text.
-- Sourced: wiki Do it Yourself Notes (Ace: "Is this the deadbeat?", "I been waitin' all day for this!"; Izzy: "I never liked
-- you anyway!", "It's payback time!", "You lookin' at me?") and Fourth and Goal (Ace: "What was that thing, toots?"; Izzy:
-- "Why's the ground shaking, <name>?"); BroadcastText 35385-35392, 48861, 48862.
-- Ours: Gobber's three lines (35385 "Go for the face!", 35387 "Get 'em!", 35390 "You do NOT mess with us!" - same id block,
-- no source names the speaker); personal (TextRange 5: the owner only). Group 0 = deadbeat fight, group 1 = after Deathwing.
DELETE FROM `creature_text` WHERE `CreatureID` IN (34957,34958,34959) AND `GroupID` IN (0,1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(34957,0,0,'Is this the deadbeat?',12,0,100,0,0,0,0,35386,5,'Ace - deadbeat fight (wiki Do it Yourself)'),
(34957,0,1,'I been waitin'' all day for this!',12,0,100,0,0,0,0,35392,5,'Ace - deadbeat fight (wiki Do it Yourself)'),
(34957,1,0,'What was that thing, $g dude : toots;?',12,0,100,0,0,0,0,48862,5,'Ace - after Deathwing (wiki Fourth and Goal)'),
(34959,0,0,'I never liked you anyway!',12,0,100,0,0,0,0,35388,5,'Izzy - deadbeat fight (wiki Do it Yourself)'),
(34959,0,1,'It''s payback time!',12,0,100,0,0,0,0,35389,5,'Izzy - deadbeat fight (wiki Do it Yourself)'),
(34959,0,2,'You lookin'' at me?',12,0,100,0,0,0,0,35391,5,'Izzy - deadbeat fight (wiki Do it Yourself)'),
(34959,1,0,'Why''s the ground shaking, $n?!',12,0,100,0,0,0,0,48861,5,'Izzy - after Deathwing (wiki Fourth and Goal)'),
(34958,0,0,'Go for the face! Go for the face!',12,0,100,0,0,0,0,35385,5,'Gobber - deadbeat fight (speaker ours)'),
(34958,0,1,'Get ''em!',12,0,100,0,0,0,0,35387,5,'Gobber - deadbeat fight (speaker ours)'),
(34958,0,2,'You do NOT mess with us!',12,0,100,0,0,0,0,35390,5,'Gobber - deadbeat fight (speaker ours)');

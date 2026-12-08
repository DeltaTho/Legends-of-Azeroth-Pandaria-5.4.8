-- Kezan: the trainers' sparring - Maxx Avalanche bolts Fizz Lighter, Evol Fingers summons an Imp Minion (dossier KA, F-18,
-- KA-18).
--
-- Mop: Maxx's OOC Lightning Bolt 69626 targets creature 24656 "Fizzle", a level-70 imp that Evol's 44163 summons; Maxx's
-- line "How did the two of you ever make it to the executive level?" sense needs Fizz and Evol as his targets.
-- Sourced: TDB 4.4.2 / 12.1.0: Maxx 69626 at the closest 34689 Fizz Lighter within 200 yd (target 19); Evol casts 11939
-- Summon Imp (12922 Imp Minion); Wowhead 2010-12-12 [+9], 2011-03-12 [+6].
UPDATE `smart_scripts` SET `target_type`=19, `target_param1`=34689, `target_param2`=200, `target_param3`=0 WHERE `entryorguid`=34695 AND `source_type`=0 AND `id`=0 AND `action_param1`=69626;
UPDATE `smart_scripts` SET `action_param1`=11939 WHERE `entryorguid`=34696 AND `source_type`=0 AND `id`=16 AND `action_param1` IN (44163,11939);

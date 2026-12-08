-- Lost Isles (LI-Q2): 24958 Volcanoth! and the caldera (dossier L4 G3, G4, G6).
-- G3 (ours): the kill credit reaches every player within 100 yd instead of 50; the Bootzooka (73066) shoots from 60 yd
-- and Volcanic Breath reaches 100, so a player shooting from the edge got nothing. Comment 2012-09-02: anyone nearby
-- gets the credit.
UPDATE `smart_scripts` SET `target_param2` = 100 WHERE `entryorguid` = 38855 AND `source_type` = 0 AND `id` = 0 AND `action_type` = 33;
-- G4: Sassy's victory yell "$n, come on! Get over here!!!" (wiki On victory; TDB 38928 group 0, BroadcastText 38908) goes
-- only to the player it names (TEXT_RANGE_PERSONAL): other players in the caldera are in another phase. Owned here; LI-C3
-- builds the trigger (L4 EB3) and ships no row of its own (review round 1: its 2026_12_12_94 was dropped).
UPDATE `creature_text` SET `TextRange` = 5 WHERE `CreatureID` = 38928 AND `GroupID` = 0;
-- G6: the two Volcanoth Priests LI-P makes visible in phase 182 stand idle on their ledges, as both TDBs (today random
-- movement, wander 3 yd, on a ledge above the caldera camp).
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `guid` IN (234426, 234466) AND `id` = 38851;

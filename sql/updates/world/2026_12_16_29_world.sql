-- Azshara, First Degree Mortar (14471): the mortar shell lands where it is aimed.
-- The nine Goblin Mortars 36768 stand on the Forlorn Ridge, 43 yd above the valley floor and 68-80 yd (2D) from the
-- nearest Spitelash; 69280 Mortar Round has a 10-70 yd range, and the core cut every trajectory at that range, so the
-- shells fell short. 69280 keeps the destination the client aimed, up to the 150 yd range of its impact spell 69281
-- (spell_azshara_mortar_round); 69281 credits the kill to a grouped gunner, whom the group reward distance (74 yd)
-- left out (spell_azshara_mortar_impact). Both in zone_azshara_c1.cpp.
-- Sourced: the spell data (69280 TARGET_DEST_TRAJ, speed 40; 69281 range 150 yd, 15 yd radius); Wowhead 14471
-- comments (the valley naga die to the mortars by the dozen). Inferred: that the 70 yd cut is the core's and not retail's.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (69280, 69281);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(69280, 'spell_azshara_mortar_round'),
(69281, 'spell_azshara_mortar_impact');

-- The valley naga are back at once. Sourced: Wowhead 6196 2011-11-18 [+5] (the valley group "respawn incredibly
-- quickly"), 14471 ("a quick 60 dead"). All nine mortars reach the same 25 spawn points (33 with the blast); at 60 s
-- spawn time + 60 s corpse time the valley was empty after the first volley. A naga killed by a mortar is respawned 5 s
-- later by the impact script (a call on the mortar's event queue, so it also works in map cells nobody is near enough
-- to keep updated). For one killed by hand the Myrmidons of the valley (area 1221; the others keep 60 s) get a 5 s
-- spawn time: back 65 s after death, the corpse time included. Ours: both numbers.
UPDATE `creature` SET `spawntimesecs` = 5 WHERE `id` = 6196 AND `areaId` = 1221;

-- Progress text (wiki First Degree Mortar, Progress). Neither TDB has the row.
DELETE FROM `quest_request_items` WHERE `ID` = 14471;
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`CompletionText`,`VerifiedBuild`) VALUES
(14471,0,0,'KABOOM!',0);

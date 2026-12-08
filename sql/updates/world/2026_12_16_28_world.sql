-- Azshara, Still Beating Heart (14487): the Heart of Arkkoroc comes only from the object at the statue.
-- Heart of Arkkoroc 200298 (guid 171026, by the statue in the Ruins of Eldarath) gives item 49642 at -100. In mop the
-- Enslaved Sons of Arkkoroc 36868 (-61.1) and High Priestess Silthera 36873 (-88) dropped it as well, so the quest
-- could be finished without going to the statue.
-- Sourced: neither TDB (4.4.2, 12.1.0) has a creature_loot_template row for 49642, only the object's; Wowhead (MoP
-- Classic) item 49642 lists only "Contained in" 200298 and no "Dropped by"; 36868 "didn't drop anything" (2011-02-18
-- [+2]), 36873 "isn't a specific object for any quest" (2013-12-19 [+1]).
DELETE FROM `creature_loot_template` WHERE `entry` IN (36868, 36873) AND `item` = 49642;

-- The object is a chest that is not consumable only on paper: once its one quest item is taken the loot counts as
-- empty and the object despawns for its spawn time, 300 s (WorldSession::DoLootRelease). With the naga drops gone that
-- was five minutes per player at the only source. 2 s (ours; no source gives the timer): it blinks out behind each
-- looter and is back for the next; group members each loot it in turn, two seconds apart.
UPDATE `gameobject` SET `spawntimesecs` = 2 WHERE `guid` = 171026 AND `id` = 200298;

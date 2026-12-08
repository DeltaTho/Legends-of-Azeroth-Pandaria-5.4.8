-- Azshara (zone 16): two spawns that wander where they should not.
-- Dead Soldier 36987 guid 242203 (area 1233) lies under a permanent feign death aura (29266) but had random movement
-- 3 yd, so the corpse slid about. The clickable Dead Soldier 36756 of 14469 is another entry and is not touched.
-- Grounded Wind Rider 36900 guid 237952 is the spellclick mount of 24430 Blacken the Skies beside Hackel; it walked
-- about within 3 yd of the launch pad. Sourced: both TDBs have the two spawns (283955 and 284515, same spots)
-- standing idle.
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `guid` = 242203 AND `id` = 36987 AND `map` = 1;
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `guid` = 237952 AND `id` = 36900 AND `map` = 1;

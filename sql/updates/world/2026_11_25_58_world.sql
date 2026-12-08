-- Faldir's Cove: Deckhand Moishe stands on the deck instead of wandering 3 yd, and respawns in 2 minutes. Sourced: TDB 4.4.2 and 12.1.0
-- (guid 285578 at the same spot: idle, spawntimesecs 120). No quest uses him.
UPDATE `creature` SET `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 161184 AND `id` = 2778;

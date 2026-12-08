-- The Stromgarde militia in the ruins of Stromgarde (Stromgarde Troll Hunter 2583, Defender 2584, Soldier 2585) stand at their posts.
-- Sourced: TDB 4.4.2 (and 12.1.0, the same rows) has all 23 of their spawns idle (MovementType 0, wander_distance 0); mop had 24 of
-- its 26 wandering 3 yd. Left: the two that walk a waypoint path (161127, 160830), which may be MoP-era sniffs.
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `id` IN (2583, 2584, 2585) AND `map` = 0 AND `zoneId` = 45 AND `MovementType` = 1;

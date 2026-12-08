-- Otto 2599, Lord Falconcrest 2597 (Wanted! Otto and Falconcrest, upstairs in Stromgarde Keep) and Kor'gresh Coldrage 2793
-- (Wand over Fist, Boulderfist Hall) stand still. Sourced: TDB 4.4.2 and 12.1.0, MovementType 0 and wander_distance 0 at the
-- same spots; mop had them wander 3 yd.
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `guid` IN (161155, 161156, 161269) AND `id` IN (2597, 2599, 2793);

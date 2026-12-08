-- Azshara, quest 14230 Manual Labor: the books around the Legashi ruin come back after 2 minutes.
-- Sourced: both TDBs spawn 195575 / 195576 / 195577 / 195582 / 195583 / 195584 with spawntimesecs 120; here they had 300.
-- The one correct book, Stolen Manual 195584 (GUID 171326), is a consumable chest and three of the trapped books despawn
-- on use, so the next player waited five minutes.
UPDATE `gameobject` SET `spawntimesecs` = 120
WHERE `id` IN (195575, 195576, 195577, 195582, 195583, 195584) AND `map` = 1;

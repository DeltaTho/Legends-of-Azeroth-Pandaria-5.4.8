-- Ashenvale, 13797 Dirty Deeds: the 12 Fresh Rubble piles (194566) in Splintertree Mine come back after 2 minutes instead of 5.
-- Ours (no source gives the respawn; neither TDB spawns the piles): the quest needs 10 ore from the 12 piles, so a second player
-- arriving right after the first waited up to 5 minutes. Choice point: the one value below.
UPDATE `gameobject` SET `spawntimesecs`=120 WHERE `id`=194566;

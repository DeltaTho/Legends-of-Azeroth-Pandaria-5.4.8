-- Breaking the Keystone (26042): Fozruk stands where he is and respawns in 2 minutes. Sourced: TDB 4.4.2 and 12.1.0 (guid 285756: idle,
-- spawntimesecs 120); Wowhead 2010-12-04 and 2010-12-27 find him standing alone at the same spot. mop had him wander 3 yd and respawn in 5 min.
UPDATE `creature` SET `wander_distance` = 0, `MovementType` = 0, `spawntimesecs` = 120 WHERE `guid` = 161078 AND `id` = 2611;

-- Azshara, Hand-me-downs (14469): the Dead Soldiers come back after two minutes.
-- A Dead Soldier 36756 despawns when its pack is taken (SmartAI, on spellclick), and 12 packs are needed from 23
-- bodies. They respawned after 300 s. Two minutes is ours: no source gives the timer (both TDBs have 120 s, but that
-- is their import default for the whole zone, not a sniffed value); it keeps a second player from waiting five minutes.
-- The real time is not spawntimesecs alone: the SmartAI despawn hides the body, despawns it 5 s later, and a
-- force-despawned living spawn returns after spawntimesecs + its corpse time (60 s). 5 + 55 + 60 = 120 s.
UPDATE `creature` SET `spawntimesecs` = 55 WHERE `id` = 36756;

-- Azshara, Amberwind's Journal (14428): Lorekeeper Amberwind 36594, the only spawn of the quest's target, is back about
-- 90 s after she dies. Sourced: Wowhead npc 36594, 2010-11-27 [+1] "Around a 90 second respawn, and spawns with an arcane
-- elemental" (both TDBs: spawn time 120). Here her spawn time was 300 s.
-- The wait is the spawn time plus the 60 s a corpse lies (Creature::setDeathState); looting the journal gives back up to
-- half of what is left of those 60 s. Spawn time 30 makes it 60-90 s.
UPDATE `creature` SET `spawntimesecs` = 30 WHERE `id` = 36594;

-- Azshara: the caged Bilgewater Laborers 36722 of Pro-liberation 14297 stand still inside their Twilight Cages.
-- Both TDBs: MovementType 0, wander 0, respawn 120 s for every laborer. Here all of them wandered 3 yd from a spot
-- 0.9 yd off the centre of a scale 1.5 cage, i.e. through the bars of a closed cage, and respawned after 60 s.
-- Ours: 235 s instead of the TDBs' 120. A freed laborer is despawned alive 2 s after the opening and a despawned
-- living spawn returns after spawntimesecs plus the corpse time (Creature::setDeathState; Corpse.Decay.NORMAL 60 s):
-- 2 + 235 + 60 = 297 s, three seconds before his cage closes again (auto-close 300 s). With 120 he stood about two
-- minutes in an open cage nobody could click. A larger Corpse.Decay.NORMAL needs this value lowered by as much.
-- By entry: every spawn of 36722 is a caged one (11 pairs, area 4814).
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0, `spawntimesecs` = 235 WHERE `id` = 36722;

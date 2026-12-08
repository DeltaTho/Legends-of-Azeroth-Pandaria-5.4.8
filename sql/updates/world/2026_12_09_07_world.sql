-- Camp Narache: doubled spawns, the guard pair at the east entrance, and quest markers that stand still.
--
-- (a) Armored Battleboars 36696: six of the seven path boars (MovementType 2, 4-5 point paths spanning 1-4 yd; neither TDB has
-- paths for them) stand 0.45-2.15 yd from a wandering boar of the same entry (layers-6452.txt: 261680/261774). The wanderer
-- is kept, the path copy goes with its addon and path. 261772 is 0.67 yd from 261615. 261773 (4.3 yd from the nearest boar)
-- is kept. The TDB pen (two sniffs merged, 27 pairs under 3 yd) is no count to follow: judged by distance. Ours: which twin.
-- (b) Bristleback Gun Thieves 36708: five pairs 0.64-2.39 yd apart, both wandering 3 yd; the later guid of each pair goes.
-- None of (a)/(b) has a formation, pool or game event row.
-- (c) Camp Narache Brave 7975: 260159/260160 stood 1 yd apart at (-2841,-200), where neither TDB has a guard. Sourced: both TDBs
-- put two at the east entrance (295454 at -2778.63,-243.908 and 295984 at -2784.82,-231.271, facing as sniffed), and all six
-- guards stand still in both TDBs (mop: wander 3 yd).
-- (d) Invisible quest markers that wander 3 yd in mop and stand still in both TDBs: the three troughs of Feed of Evil (the fire
-- drifted off the trough, and the trough-side boars of the next fix face where the trough stands), the offering credit bunny
-- 38438 at Greatmother Hawkwind's grave, and the eight Romo's Half-Size Bunnies the Fledgling Braves shoot at.
-- (e) Bristleback Invader 261244 has an empty creature_addon row of its own, which replaces the template addon whole and so
-- strips the template's Bristleback aura 81653 (both TDBs: cast on respawn) from this one invader. Ours: the row goes.
DELETE FROM `creature` WHERE `guid` IN (261772, 261774, 261775, 261776, 261777, 261779) AND `id` = 36696;
DELETE FROM `creature_addon` WHERE `guid` IN (261772, 261774, 261775, 261776, 261777, 261779);
DELETE FROM `waypoint_data` WHERE `id` IN (261772, 261774, 261775, 261776, 261777, 261779);
DELETE FROM `creature` WHERE `guid` IN (261755, 261756, 261762, 261768, 261769) AND `id` = 36708;
UPDATE `creature` SET `position_x` = -2778.63, `position_y` = -243.908, `position_z` = 55.9913, `orientation` = 1.16937 WHERE `guid` = 260159 AND `id` = 7975;
UPDATE `creature` SET `position_x` = -2784.82, `position_y` = -231.271, `position_z` = 55.5632, `orientation` = 6.03884 WHERE `guid` = 260160 AND `id` = 7975;
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `guid` IN (260156, 260157, 260158, 260159, 260160, 260161) AND `id` = 7975;
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `guid` IN (260129, 260130, 260131, 260133) AND `id` IN (36727, 37155, 37156, 38438);
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `guid` IN (260284, 260350, 260409, 260517, 260566, 260567, 260623, 260699) AND `id` = 37162;
DELETE FROM `creature_addon` WHERE `guid` = 261244;

-- Booty Bay attack: the fire visuals stay where they burn (H-M).
--
-- Booty Bay Fire Bunny (Medium) 43700 x66 (attack phase, mask 2): MovementType 1 with a wander radius, so the fires walk about the
-- town. Fire bunnies are visuals: they stand (F2 dossier H3). The level-35 attack bruisers 43760 keep wandering (mobs).
UPDATE `creature` SET `MovementType`=0, `wander_distance`=0 WHERE `id`=43700 AND `map`=0;

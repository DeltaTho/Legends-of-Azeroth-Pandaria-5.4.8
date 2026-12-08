-- Orgrimmar, Weapons of Mass Dysfunction (26294): the faulty demolisher and its engineer are back after two minutes.
--
-- Sourced: both TDBs spawn the three Hellscream Demolishers 42673 and their Chief Engineers 42671 with a 120 s respawn
-- (guids 375556-375575); comments "if you only see 2, wait a few minutes" / "wait a minute or two for the demolisher to
-- respawn". mop had 300 s (really 360), and an inspected demolisher is gone for every player until it respawns.
-- This core adds the corpse time (Corpse.Decay.NORMAL, 60 s) to every respawn (Creature::setDeathState), also for a
-- despawned creature, so 60 is stored for a real 120 s.
-- This is the only part of the research draft for 26294 that is safe without the Orgrimmar scene script: the TDB
-- spellclick spells (79545 Inspection, 79568 Discipline) and the regrouped engineer lines need the per-pair scripts and
-- wait for the Orgrimmar pass (internal notes _held.md).

UPDATE `creature` SET `spawntimesecs` = 60
WHERE `guid` IN (194824, 195129, 195891) AND `id` = 42673;
UPDATE `creature` SET `spawntimesecs` = 60
WHERE `guid` IN (195597, 195598, 195892) AND `id` = 42671;

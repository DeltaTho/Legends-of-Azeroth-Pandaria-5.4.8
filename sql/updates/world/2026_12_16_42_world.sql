-- Azshara, 14484 Head of the Snake: an Impaling Spine 200301 is what Lord Kassarus's spine leaves where it lands
-- (69463 -> 69481 summons the object for 30 s). Neither TDB spawns it; the five static copies in the Temple of
-- Zin-Malor (171061-171065, 300 s) handed out the +100 % damage item before the fight (consistency.md ruling 19).
-- Sourced: both TDBs have no spawn; the summon is in the 5.4.8 spell data.
-- No gameobject_addon, pool or game event row refers to the five guids (checked 2026-12-07).
DELETE FROM `gameobject_addon` WHERE `guid` IN (171061, 171062, 171063, 171064, 171065);
DELETE FROM `gameobject` WHERE `guid` IN (171061, 171062, 171063, 171064, 171065) AND `id` = 200301;

-- Azshara: 14128 Return of the Highborne? is given by Ag'tor only. Section A1, dossier A1 (14128 claim 2).
-- Sourced: both TDBs (12.1.0 and 4.4.2) list creature_queststarter 8576 only; the quest text has Ag'tor send the player
-- to Malynea Skyreaver 35087, who only receives the orders (she stays the ender).
-- Idempotent: DELETE.
DELETE FROM `creature_queststarter` WHERE `id` = 35087 AND `quest` = 14128;

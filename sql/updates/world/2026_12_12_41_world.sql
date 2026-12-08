-- Lost Isles: no free eggs lying about (dossier L3 F05, 24741 Trading Up / 24744 The Biggest Egg Ever).
--
-- Five static Raptor Eggs 201974 (guids 169089-169093) and a static The Biggest Egg Ever 201977 (169094), mask 14336, were lootable
-- by anyone on the quest: the whole objective without a trap or a Mechachicken. Both are spell summons: 66726 (the raptor trap's
-- egg, from the Wild Clucker Egg bunny 38195) and the 38227 bunny's SAI on the Mechachicken's death; static copies are sniff
-- artefacts (TDB lists them too, but every comment says the eggs come from the trap and the kill). No addon / pool / event / SAI
-- row names these guids. The static "Flavor Event" egg 202104 (169095, mask 1) is LI-P's (L3 hand-off: keep it hidden).
DELETE FROM `gameobject` WHERE `guid` IN (169089, 169090, 169091, 169092, 169093) AND `id` = 201974;
DELETE FROM `gameobject` WHERE `guid` = 169094 AND `id` = 201977;

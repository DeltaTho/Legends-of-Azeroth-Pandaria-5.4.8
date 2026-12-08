-- Lost Isles (LI-C2): 24671 Cluster Cluck - the clucker's flight; 24741 Trading Up - a raptor comes to the trap
-- (dossier L3 B2 / B3; C++ loi_npc_wild_clucker / loi_npc_wild_clucker_egg).
-- What the player sees: a clucker with the fireworks on lights up, flies over the Town-in-a-Box and lands at the
-- poultryizer, where it vanishes (credit as before); a clucker egg placed in a raptor trap draws the nearest Spiny Raptor
-- (30 yd; a raptor fighting the player breaks off first), which is caught and dies, leaving a Raptor Egg to loot - no
-- raptor near, no egg.
-- Sourced: wiki Cluster Cluck Notes, Hobart's accept line; Trading Up comments 2010-12-07 [+22], 2010-10-01, 2011-12-26;
-- spells 74177 / 71355 / 66726 (condition 13 -> Raptor Trap 201972 already in the DB).
-- Ours: the flight route, the 30 yd reach, the 20 s give-up.
-- The C++ replaces SAI 38111 ids 0-1 (credit, despawn) and 38195 id 0 (egg at once, without a raptor).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38111 AND `source_type` = 0 AND `id` IN (0, 1);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38195 AND `source_type` = 0 AND `id` = 0;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_li_wild_clucker' WHERE `entry` = 38111;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_li_wild_clucker_egg' WHERE `entry` = 38195;

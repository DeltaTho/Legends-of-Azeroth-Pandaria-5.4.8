-- Azshara (zone 16): stale creature spawns. 135 spawns deleted; rares that could be up twice pooled.
-- Sniffed summons, event actors and passengers that were imported as static spawns, and unreferenced leftovers.
-- Sourced: both TDBs spawn none of these entries here, and the DBC names the spell that summons each (per entry below
-- and in internal notes F-world-spawns.md). The quests that use the summons get them from their own
-- scripts in this pass (14422, 24436, 14423, 26388, the mine and Arcane Detonation events).
-- Kept on their owners' word: Ag'tor Bloodfist 35194 guid 242037, Arcane Credit Bunnies 311447 / 311456, Subject Four
-- 243948, the Polymorphed Cockroaches 35628, Raiders 35177 and Snipers 35149.
-- The deleted spawns' waypoint paths go with them (243861, 243866, 311468, 311470).
DROP TEMPORARY TABLE IF EXISTS `tmp_az_f_stale`;
CREATE TEMPORARY TABLE `tmp_az_f_stale` (`guid` INT UNSIGNED NOT NULL PRIMARY KEY, `id` INT UNSIGNED NOT NULL);
INSERT INTO `tmp_az_f_stale` (`guid`,`id`) VALUES
-- Twilight Skies fleet over the Southern Rocketway Terminus: one frozen frame of the 26388 flight (airships, formation
-- bunnies, drakes, Deathwing, Garrosh, a Fergus copy; z 41-229, no AI). Both TDBs spawn none; the event summons them: 29
  (195897,51137),(195898,42245),(195899,42205),(195901,45749),(195902,42246),(195903,42206),(195904,42255),(195905,42254),
  (195906,42257),(195907,42258),(195908,42576),(195910,42247),(195911,42207),(195912,42243),(195913,43869),(195914,51137),
  (195915,43868),(195916,42267),(195917,42268),(195918,42277),(195919,42519),(195920,42241),(195921,42204),(195922,42561),
  (195923,42566),(195924,42567),(195925,42568),(195926,51033),(195927,50369),
-- 35134 Azshara Land Mine Bunny: what trap 195360 summons (66789); every static stands on a mine: 46
  (242681,35134),(242682,35134),(242683,35134),(242684,35134),(242685,35134),(242687,35134),(242689,35134),(242690,35134),
  (242691,35134),(242692,35134),(242693,35134),(242694,35134),(242695,35134),(242696,35134),(242697,35134),(242698,35134),
  (242699,35134),(242706,35134),(242708,35134),(242709,35134),(242712,35134),(242713,35134),(242715,35134),(242716,35134),
  (242717,35134),(242719,35134),(242720,35134),(242721,35134),(242722,35134),(242723,35134),(242724,35134),(242746,35134),
  (242747,35134),(242770,35134),(242780,35134),(242781,35134),(242782,35134),(242783,35134),(242784,35134),(242785,35134),
  (242786,35134),(242788,35134),(242789,35134),(242791,35134),(242792,35134),(243018,35134),
-- 36295 Arcane Detonation: summoned by 68601 (Arcane Detonation Bunny 35171); no AI, never casts: 22
  (311506,36295),(311507,36295),(311508,36295),(311509,36295),(311510,36295),(311511,36295),(311512,36295),(311514,36295),
  (311515,36295),(311516,36295),(311517,36295),(311518,36295),(311520,36295),(311521,36295),(311522,36295),(311525,36295),
  (311528,36295),(311531,36295),(311533,36295),(311534,36295),(311536,36295),(311537,36295),
-- 43091 Totally Generic Bunny (Phase 2): no reference anywhere, both TDBs 0: 5
  (243900,43091),(243902,43091),(243904,43091),(243905,43091),(243906,43091),
-- 36541 Subject Four: the three wanderers; 243948, the patrolling one with the helmet, stays: 3
  (243917,36541),(243935,36541),(243970,36541),
-- 36604 Darnassian Apprentice: no quest, no reference, both TDBs 0 in a camp the sniff covers: 6
  (244573,36604),(244574,36604),(244575,36604),(244576,36604),(244577,36604),(244578,36604),
-- 36984 Nine's Baby Raptor: summoned by 69704 Babysitting Raptors (14422): 10
  (243926,36984),(243927,36984),(243930,36984),(243931,36984),(243932,36984),(243933,36984),(243953,36984),(243954,36984),
  (243955,36984),(243956,36984),
-- 36157 Mutant Tentacle: passenger of Mutant Goblin 36156 (vehicle_template_accessory); 243925 went with the doubles: 1
  (243924,36157),
-- 36937 Airborne Priest: summoned by 69624 (24436 Halo Drops); the sniffed priests are 37140: 7
  (311467,36937),(311468,36937),(311469,36937),(311470,36937),(311471,36937),(311472,36937),(311473,36937),
-- 36552 Airborne Goblin Priest: the 14423 priest is a summon; both TDBs 0: 2
  (243861,36552),(243866,36552),
-- 43256 Redhound Projectile Transit: summoned by 80840 Summon Rocketway Transport: 1
  (372290,43256),
-- 34527 Dave's Industrial Light and Magic Bunny (Small): only used by 34523 Captured Razormane in Durotar: 1
  (241576,34527),
-- 35759 Balboa 244490: wandering second copy in neither TDB; 245008 on the walkway path stays (14250): 1
  (244490,35759),
-- 36854 Heart of Arkkoroc 300858 (ours, inferred): an unselectable gem prop wandering 3 yd at 3492.42 -6590.57 43.29
-- in Bilgewater Harbor, where 24449 is handed in: a sniffed copy of the Heart a player carries. Both TDBs 0, no
-- spell summons it, no script reads it. Row: (300858,36854,1,16,4821, model 30355, o 4.13553, respawn 300, wander 3): 1
  (300858,36854);
-- A listed guid that now belongs to another entry is left alone (nothing re-uses these guids today).
DELETE t FROM `tmp_az_f_stale` t JOIN `creature` c ON c.`guid` = t.`guid` WHERE c.`id` <> t.`id` OR c.`map` <> 1;
-- Waypoint paths go only when no remaining spawn or template addon walks them.
DROP TEMPORARY TABLE IF EXISTS `tmp_az_f_stale_path`;
CREATE TEMPORARY TABLE `tmp_az_f_stale_path` (`id` INT UNSIGNED NOT NULL PRIMARY KEY)
  SELECT DISTINCT a.`path_id` AS `id` FROM `creature_addon` a JOIN `tmp_az_f_stale` t ON t.`guid` = a.`guid` WHERE a.`path_id` <> 0;
DELETE a FROM `creature_addon` a JOIN `tmp_az_f_stale` t ON t.`guid` = a.`guid`;
DELETE p FROM `tmp_az_f_stale_path` p JOIN `creature_addon` a ON a.`path_id` = p.`id`;
DELETE p FROM `tmp_az_f_stale_path` p JOIN `creature_template_addon` a ON a.`path_id` = p.`id`;
DELETE w FROM `waypoint_data` w JOIN `tmp_az_f_stale_path` p ON p.`id` = w.`id`;
DROP TEMPORARY TABLE `tmp_az_f_stale_path`;
DELETE f FROM `creature_formations` f JOIN `tmp_az_f_stale` t ON t.`guid` = f.`leaderGUID`;
DELETE f FROM `creature_formations` f JOIN `tmp_az_f_stale` t ON t.`guid` = f.`memberGUID`;
DELETE p FROM `pool_creature` p JOIN `tmp_az_f_stale` t ON t.`guid` = p.`guid`;
DELETE e FROM `game_event_creature` e JOIN `tmp_az_f_stale` t ON t.`guid` = e.`guid`;
DELETE e FROM `game_event_npc_vendor` e JOIN `tmp_az_f_stale` t ON t.`guid` = e.`guid`;
DELETE e FROM `game_event_npcflag` e JOIN `tmp_az_f_stale` t ON t.`guid` = e.`guid`;
DELETE e FROM `game_event_model_equip` e JOIN `tmp_az_f_stale` t ON t.`guid` = e.`guid`;
DELETE l FROM `linked_respawn` l JOIN `tmp_az_f_stale` t ON t.`guid` = l.`guid` WHERE l.`linkType` IN (0,1);
DELETE l FROM `linked_respawn` l JOIN `tmp_az_f_stale` t ON t.`guid` = l.`linkedGuid` WHERE l.`linkType` IN (0,3);
DELETE s FROM `smart_scripts` s JOIN `tmp_az_f_stale` t ON s.`entryorguid` = -CAST(t.`guid` AS SIGNED) WHERE s.`source_type` = 0;
DELETE c FROM `conditions` c JOIN `tmp_az_f_stale` t ON c.`SourceEntry` = -CAST(t.`guid` AS SIGNED) WHERE c.`SourceTypeOrReferenceId` = 22 AND c.`SourceId` = 0;
DELETE m FROM `creature_movement_override` m JOIN `tmp_az_f_stale` t ON t.`guid` = m.`SpawnId`;
DELETE v FROM `vehicle_accessory` v JOIN `tmp_az_f_stale` t ON t.`guid` = v.`guid`;
DELETE c FROM `creature` c JOIN `tmp_az_f_stale` t ON t.`guid` = c.`guid` AND t.`id` = c.`id` WHERE c.`map` = 1;
DROP TEMPORARY TABLE `tmp_az_f_stale`;

-- Rares that could be up twice (ours: one pool per rare, one alive at a time; no rare's spawn points change).
-- Varo'then's Ghost 6118, Antilos 6648 and The Evalcharr 8660 have a pool of three or four old points (phaseMask
-- 65535) and an unpooled copy near the sniffed spot (phaseMask 1): the copy joins the pool with equal chance, so the
-- sniffed spot gets 20-25 %. Lady Sesspira 6649, General Fangferror 6650 and Gatekeeper Rageroar 6651 have one old
-- point and one copy near the sniffed spot, both unpooled: a pool of two. Monnos the Elder 6646 has two old points
-- far apart (2432 -6121 and 4677 -6955) and no sniffed spawn at all: a pool of two. Scalebeard 13896 has an old point
-- that is a 12 % slot in pool 191 (a Spitelash Siren 41737 stands there otherwise) and an unpooled copy 242108: the
-- copy joins pool 191 and the two points share the 12 % (6 each), so the Siren's share and the rare's rate are as before.
DELETE FROM `pool_template` WHERE `entry` BETWEEN 3169900 AND 3169903;
INSERT INTO `pool_template` (`entry`,`max_limit`,`description`) VALUES
(3169900,1,'Monnos the Elder (Azshara)'),
(3169901,1,'Lady Sesspira (Azshara)'),
(3169902,1,'General Fangferror (Azshara)'),
(3169903,1,'Gatekeeper Rageroar (Azshara)');
DELETE FROM `pool_creature` WHERE `guid` IN (311437,245030,237100,17663,42801,41838,242101,41735,243669,42314,244529,52881,242108);
INSERT INTO `pool_creature` (`guid`,`pool_entry`,`chance`,`description`) VALUES
(311437,1274,0,'Varo''then''s Ghost - sniffed spot'),
(245030,1276,0,'Antilos - sniffed spot'),
(237100,314,0,'The Evalcharr - sniffed spot'),
(17663,3169900,0,'Monnos the Elder'),
(42801,3169900,0,'Monnos the Elder'),
(41838,3169901,0,'Lady Sesspira'),
(242101,3169901,0,'Lady Sesspira - sniffed spot'),
(41735,3169902,0,'General Fangferror'),
(243669,3169902,0,'General Fangferror - sniffed spot'),
(42314,3169903,0,'Gatekeeper Rageroar'),
(244529,3169903,0,'Gatekeeper Rageroar - sniffed spot'),
(52881,191,6,'13896 Scalebeard'),
(242108,191,6,'13896 Scalebeard - second point');

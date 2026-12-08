-- Mulgore (zone 215) NPC rows (dossier D item 4): Magrin Rivermane tells his story instead of selling food, the Brewfest Mulgore
-- Pink Elekk is only seen by drunk players, Naleen and Miles (Battle Pet Trainer, 5.0) stand in Bloodhoof Village.
-- Not applied: D4 item 3 (Serpent Sting on the Palemane Poacher). Its premise ("mop SmartAI casts Shoot only") is wrong:
-- smart_scripts 2951/0/1 already casts 80009 within 5-30 yd every 9-14 s (2026_10_29_987_abilities_039_feralas.sql, the Wowhead
-- 5.x ability port); adding a second row would double the sting.
--
-- 1) Magrin Rivermane 6776 is the village storyteller: TDB 1210 and 442 both give him gossip menu 8090 ("Once our warchief heard
--    that the Dark Portal had been reopened..." -> menu 8089 via <Keep Listening>, both in mop) and no vendor flag; Wowhead MoP
--    Classic lists nothing sold. mop made him a food vendor (npcflag 128) with exactly Innkeeper Kauth's 12 items (a copy) and no
--    menu; Kauth, Jhawna Oatwind and Wunna Darkmane still sell food next door. His npc_vendor rows stay, unused.
UPDATE `creature_template` SET `npcflag`=1, `gossip_menu_id`=8090 WHERE `entry`=6776;
-- 2) Mulgore Pink Elekk 23529 (Brewfest, event 26; 4 in Mulgore, 22 in Thunder Bluff): seen only by drunk players (TDB both:
--    template aura 36440 Drunk Invisibility (Pink) = invisibility type 6, which the core's drunk detection reveals, as for the
--    existing 21250 / 23487 / 27958 rows; faction 35). mop: no aura (everyone sees them), faction 7.
--    The other five zone elekks (23507 23527 23528 23530 23531) have the same gap: core list, not touched here.
UPDATE `creature_template` SET `faction`=35 WHERE `entry`=23529;
DELETE FROM `creature_template_addon` WHERE `entry`=23529;
INSERT INTO `creature_template_addon` (`entry`,`auras`) VALUES (23529,'36440');
-- 3) Naleen 63067 <Battle Pet Trainer> (template 18414 rows, 2 npc_trainer rows) and her pet Miles 63068 have no spawn.
--    TDB 1210 395094 / 395095 (VerifiedBuild 41079) in Bloodhoof Village; Wowhead MoP Classic pins (49.2,56) / (49,56) = the same
--    spot [V]. spawntimesecs 120 is the TDB value.
DELETE FROM `creature` WHERE `guid` IN (3169501,3169502);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
  (3169501,63067,1,215,222,1,1,0,-2205.99,-477.733,-9.05784,2.5476,120,0,0),
  (3169502,63068,1,215,222,1,1,0,-2206.04,-476.507,-8.97755,2.28992,120,0,0);

-- Stonetalon Mountains (Horde), scope C: 26058 In Defense of Krom'gar Fortress - the gnome pilots (event C-1 #5).
-- Sourced: "when a plane is hit its pilot parachutes out; shoot them in the air" (comments 2010-11-28 [+13], 2011-07-30 [+2],
-- 2011-07-14); objective 2 is 25 Gnome Wing Commanders 42017.
-- Bombers 42015 carry a 42017 through mop's accessory row; an accessory dies with its vehicle without a killer, so no pilot
-- ever counted. npc_stonetalon_gnomish_aircraft puts out a free 42017 on the killing blow, which parachutes down
-- (npc_stonetalon_gnome_wing_commander: 79404 Parachute, ~2.5 yd/s, gone 1.5 s after landing). Ours: the mechanism, the
-- parachute spell and the descent.
UPDATE `creature_template` SET `ScriptName`='npc_stonetalon_gnomish_aircraft' WHERE `entry` IN (42015,42016) AND `AIName`='';
UPDATE `creature_template` SET `ScriptName`='npc_stonetalon_gnome_wing_commander' WHERE `entry`=42017 AND `AIName`='';
-- The Gnomish Flying Machine 42016 (vehicle 853, one seat 7950) gets the same pilot as the bombers (ours: neither TDB spawns
-- 42016 or has an accessory row for either plane; dossier C hand-off), so a downed machine also yields a pilot.
DELETE FROM `vehicle_template_accessory` WHERE `entry`=42016;
INSERT INTO `vehicle_template_accessory` (`entry`,`accessory_entry`,`seat_id`,`minion`,`description`,`summontype`,`summontimer`) VALUES
(42016,42017,0,0,'Gnomish Flying Machine - Gnome Wing Commander',6,30000);
-- The 17 static 42017 hanging in the air 3-6 yd from bombers are copies of seated pilots (neither TDB spawns 42017; dossier
-- B "Air fleet", C hand-off): the pilots now come from the planes only.
DELETE FROM `creature_addon` WHERE `guid` IN (309559,309606,309697,309721,309737,309894,310069,310115,310134,310279,310335,310395,310489,310608,310628,310761,310819);
DELETE FROM `creature` WHERE `id`=42017 AND `guid` IN (309559,309606,309697,309721,309737,309894,310069,310115,310134,310279,310335,310395,310489,310608,310628,310761,310819);

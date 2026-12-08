-- Stonetalon Mountains (zone 406), scope F: zone-wide spawn and template fixes (drafted 2026-11-22, dossier F.md F1-F8)

-- F1 Grimtotem camp (Greatwood Vale / Grimtotem Post): Mercenary 11911 was IMMUNE_TO_PC|IMMUNE_TO_NPC|NOT_SELECTABLE
-- (43 untargetable mobs); both TDBs 0. Faction 16 -> 2266 for 11910/11911/11913 as both TDBs (11912 already 2266).
UPDATE `creature_template` SET `unit_flags` = `unit_flags` & ~(0x100|0x200|0x2000000) WHERE `entry` = 11911;
UPDATE `creature_template` SET `faction` = 2266 WHERE `entry` IN (11910, 11911, 11913);
-- Ruffian 11910 also loses IMMUNE_TO_NPC (0x200) so it joins the battle with the marauders (26067 text; comment 2010-12-04 on
-- 25847 has Ruffians speaking in that battle). Ours: both TDBs make the template an unselectable immune prop with summoned
-- fighters (dossier F U-1); mop's Ruffians are attackable mobs, so the less disruptive choice is to let them fight like the rest.
UPDATE `creature_template` SET `unit_flags` = `unit_flags` & ~0x200 WHERE `entry` = 11910;

-- F2 statics of summoned creatures (their summoners spawn their own):
--   34814 Flame Cyclone x7: Malaka'jin Witch Doctor 34807 casts 66254 Summon Fire Cyclone on spawn (neither TDB spawns 34814)
--   42211 Magma Totem x1: summoned by 78770 (Grimtotem Ruffian SmartAI), 600 s static spawn
--   41599 Darnassian Glaive Thrower x1 (lvl 12): summoned by 77771; stands 2 yd from the sniffed 35150 at Thal'darah
DELETE FROM `waypoint_data` WHERE `id` IN (273608, 273649);
DELETE FROM `creature_addon` WHERE `guid` IN (273608, 273609, 273612, 273642, 273649, 273650, 273654, 372299, 373592);
DELETE FROM `creature` WHERE `id` = 34814 AND `guid` IN (273608, 273609, 273612, 273642, 273649, 273650, 273654);
DELETE FROM `creature` WHERE `id` = 42211 AND `guid` = 372299;
DELETE FROM `creature` WHERE `id` = 41599 AND `guid` = 373592;

-- F3 Stonetalon Grunt 51829 (template level 1; Wowhead 90) stacked 0 yd on Kulwia 12043 at Sun Rock; in no source
DELETE FROM `creature_addon` WHERE `guid` = 369895;
DELETE FROM `creature` WHERE `id` = 51829 AND `guid` = 369895;

-- F4 Krom'gar Fortress: second balloon + bomb on the sniffed 41987/41988 spot (mop only, referenced by nothing)
DELETE FROM `creature_addon` WHERE `guid` IN (311247, 311248);
DELETE FROM `creature` WHERE `id` = 42020 AND `guid` = 311247;
DELETE FROM `creature` WHERE `id` = 42019 AND `guid` = 311248;

-- F5 same entry twice within 0.7 yd (layers.md): keep the first copy (for the eagles keep the patrolling one)
DELETE FROM `creature_addon` WHERE `guid` IN (273633, 273653, 271605, 273105, 272216, 272575, 271776);
DELETE FROM `creature` WHERE `id` = 34809 AND `guid` IN (273633, 273653);
DELETE FROM `creature` WHERE `id` = 34886 AND `guid` IN (271605, 273105);
DELETE FROM `creature` WHERE `id` = 35333 AND `guid` = 272216;
DELETE FROM `creature` WHERE `id` = 35334 AND `guid` IN (272575, 271776);

-- F6 Pridewing Patriarch counts for 26075 The Turd Problem (wiki notes; TDB 12.1.0 KillCredit1 4012)
UPDATE `creature_template` SET `KillCredit1` = 4012 WHERE `entry` = 4015;

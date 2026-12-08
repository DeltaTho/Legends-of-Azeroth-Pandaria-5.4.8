-- Stonetalon Mountains, scope B: the gnome air fleet over Krom'gar Fortress (used by scope C's 26058 In Defense of Krom'gar
-- Fortress and by 26009 Seek and Destroy).
-- Doubled spawns (lessons: density by distance): Gnomish Bombers 305159 / 305340 stand 0.2 yd from 304877 / 304986;
-- Gnomish Flying Machines 318320 / 318321 / 318322 fly the same paths, point for point, as 318318 / 318319 / 318317.
-- No formation, pool, game_event or per-guid SmartAI references (checked 2026-11-22).
DELETE FROM `creature_addon` WHERE `guid` IN (305159,305340,318320,318321,318322);
DELETE FROM `creature` WHERE `guid` IN (305159,305340) AND `id`=42015;
DELETE FROM `creature` WHERE `guid` IN (318320,318321,318322) AND `id`=42016;
DELETE FROM `waypoint_data` WHERE `id` IN (318320,318321,318322);
-- Bombers fire their Machine Gun (78298, periodic 78299 every 0.5 s, 21 damage; mop already has the 78299 target conditions:
-- The Bomb TARGET 41550, Krom'gar Grunt 41677, Goblin Heavy Gun 41895): template aura as both TDBs.
UPDATE `creature_template_addon` SET `auras`='78298' WHERE `entry`=42015;

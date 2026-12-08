-- Stonetalon Mountains (Horde), scope E: data fixes that do not wait for the Cliffwalker Post phase design.

-- 26134 Nothing Left for You Here: only High Chieftain Cliffwalker offers it (both TDBs). Furien (Desolace)
-- offering it made a free complete-on-accept quest for anyone standing at Furien.
DELETE FROM `creature_queststarter` WHERE `id` = 35286 AND `quest` = 26134;

-- Kor'kron Honor Guard: faction 29 (both TDBs). With 2263 they fight the Krom'gar Enforcers 42125 (faction 2101)
-- that stand beside them at Cliffwalker Post.
UPDATE `creature_template` SET `faction` = 29 WHERE `entry` = 42165;

-- Overlord Krom'gar at Cliffwalker Post: quest giver only (both TDBs: npcflag 2, StandState 0). The kneel belongs
-- to High Chieftain Cliffwalker in the burning-post state (wiki Might Makes Right notes), not to Krom'gar.
UPDATE `creature_template` SET `npcflag` = 2 WHERE `entry` = 42106;
UPDATE `creature_template_addon` SET `StandState` = 0 WHERE `entry` = 42106;

-- Cliffwalker Fire Trigger: invisible bunnies, never wander (21 spawns had MovementType 1, wander 3).
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `id` = 42126 AND `MovementType` = 1;

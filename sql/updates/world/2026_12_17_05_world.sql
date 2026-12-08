-- Azshara, Smoot's Samophlange (26361): Smoot 42644 can be caught; the data half of npc_azshara_smoot
-- (zone_azshara_d1.cpp, same commit).
--
-- Sourced: comments 2013-08-24 (he carries it, runs a set route, "sprocket on mouseover", click him, "after about five
-- seconds the samophlange appears on the ground next to him"), 2011-01-24 and replies (the route: the hill, the flight
-- master, the Navy dock; at full speed), 2010-11-02 replies (/tar Smoot, raid icon), 2011-12-02 ("Oh Samophlange how
-- I've failed you!"); both TDBs: unit_flags 0, spellclick 79936 Slam Smoot, template aura 79919, creature_text groups
-- 0-1, gameobject 204091 loot 58224 at 100 % (quest), no spawn of 204091, Smoot's respawn 120 s. DBC: 79948 Summon
-- Samophlange (204091 2 yd behind the caster, on the ground: Unit::MovePositionToFirstCollision, for 20 s). broadcast_text 42782-42788 are his Samophlange lines, 42768 the tackle emote, 42769 the lament.
-- Ours: when he says the Samophlange lines (the script: now and then while he runs).

-- 1. Selectable (mop alone had UNIT_FLAG_NOT_SELECTABLE: he could not be targeted, moused over or clicked, so the
--    quest could only be done from two static copies of the samophlange). Script.
UPDATE `creature_template` SET `unit_flags` = 0, `AIName` = '', `ScriptName` = 'npc_azshara_smoot' WHERE `entry` = 42644;

-- 2. He carries it: his spawn's own creature_addon row (the path) has no auras and replaces the template addon's 79919.
UPDATE `creature_addon` a JOIN `creature` c ON c.`guid` = a.`guid`
SET a.`auras` = '79919'
WHERE c.`id` = 42644 AND (a.`auras` IS NULL OR a.`auras` = '');

-- 3. He runs: every point of his path was a walk.
UPDATE `waypoint_data` w JOIN `creature_addon` a ON a.`path_id` = w.`id` JOIN `creature` c ON c.`guid` = a.`guid`
SET w.`move_flag` = 1
WHERE c.`id` = 42644 AND a.`path_id` <> 0;

-- 4. Texts: 0 the Samophlange lines, 1 the tackle emote, 2 the lament.
DELETE FROM `creature_text` WHERE `CreatureID` = 42644;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 42644, g.grp, g.idx, b.`Text`, g.typ, 0, 100, b.`EmotesID`, 0, 0, 0, b.`ID`, 0, g.cmt
FROM `broadcast_text` b JOIN (
  SELECT 42782 AS id, 0 AS grp, 0 AS idx, 12 AS typ, 'Smoot - running with the samophlange' AS cmt
  UNION ALL SELECT 42783, 0, 1, 12, 'Smoot - running with the samophlange'
  UNION ALL SELECT 42784, 0, 2, 12, 'Smoot - running with the samophlange'
  UNION ALL SELECT 42785, 0, 3, 12, 'Smoot - running with the samophlange'
  UNION ALL SELECT 42786, 0, 4, 12, 'Smoot - running with the samophlange'
  UNION ALL SELECT 42787, 0, 5, 12, 'Smoot - running with the samophlange'
  UNION ALL SELECT 42788, 0, 6, 12, 'Smoot - running with the samophlange'
  UNION ALL SELECT 42768, 1, 0, 16, 'Smoot to Player - tackled (emote)'
  UNION ALL SELECT 42769, 2, 0, 12, 'Smoot - drops the samophlange'
) g ON g.id = b.`ID`;

-- 5. The dropped samophlange always holds the part (mop -58.27 %). The second row of this loot (64584, the item of
--    the Twilight Highlands quests 28593 / 28595) is left as it is.
UPDATE `gameobject_loot_template` SET `ChanceOrQuestChance` = -100 WHERE `entry` = 204091 AND `item` = 58224;

-- 6. The two static samophlanges go with the script that drops one: they let a player loot the part without ever
--    catching Smoot. Neither is pooled, in a game event or has an addon row.
DELETE FROM `gameobject` WHERE `guid` IN (163250, 171211) AND `id` = 204091;

-- 7. Respawn 120 s as both TDBs (mop 300 s). With the static copies gone he is the only source of the part, and
--    Alliance players can kill him. The core adds the 60 s corpse time, so 60 is stored for a real 120 s.
UPDATE `creature` SET `spawntimesecs` = 60 WHERE `guid` = 195794 AND `id` = 42644;

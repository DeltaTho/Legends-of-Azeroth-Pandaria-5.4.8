-- Lost Isles (LI-C2, walk round LW4 / coverage 5.1): 24817 A Goblin in Shark's Clothing - the Mechashark's two driver
-- messages, and the eject point on the sourced controller spot.
-- What the player sees: leaving the Dire Strait, the screen says "Return to the Dire Strait or the Mechashark X-Steam will
-- mysteriously fall apart."; when the shark drops below half health, "Use the Mechashark's REPAIR!" (each a boss whisper
-- to the driver). Thrown out (15 s outside the strait, or the shark destroyed), he lands on the middle Mechashark X-Steam
-- Controller's spot on the beach.
-- Sourced: broadcast_text 38282 (the warning; 71749 "Leaving Dire Strait Warning") and 40146 (74899 "On 50 Pct Health Boss
-- Emote to Controller", bp 40146); the jump point = gameobject 168991 (202108, TDB 12.1.0 spot, LP match distance 0.00),
-- where the player boarded. No source gives 71685's own point (no spell_target_position in mop or either TDB).
-- Ours: the chat type (boss whisper, as 74899's "Boss Emote to Controller" names it), the re-arm of the repair hint above
-- 75 % health.
DELETE FROM `creature_text` WHERE `CreatureID` = 38318 AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 38318, t.g, 0, b.`Text`, 42, 0, 100, 0, 0, 0, 0, b.`ID`, 0, t.c
FROM `broadcast_text` b
JOIN (SELECT 38282 id, 0 g, 'Mechashark X-Steam - leaving the Dire Strait (71749)' c
      UNION ALL SELECT 40146, 1, 'Mechashark X-Steam - below 50 % health (74899)') t ON t.id = b.`ID`;

DELETE FROM `spell_target_position` WHERE `id` = 71685 AND `effIndex` = 0;
INSERT INTO `spell_target_position` (`id`,`effIndex`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(71685, 0, 648, 915.634, 2414.59, 0.12, 4.7);
-- Azshara, Ready the Ground Troops (26374): AWOL Grunt 42646, the data half of npc_azshara_awol_grunt /
-- spell_azshara_chewing_out (zone_azshara.cpp, same commit).
--
-- Sourced: the challenge and yield lines are broadcast_text 42815-42824, in one block with the apologies 42803-42811 and
-- the click emote 42814 "chews out an AWOL grunt" (the base points of Chewing Out 80017); comments 2010-12-20 ("or just
-- beat them"), 2012-12-28 (a yield line paraphrased), 2011-08-04 (the buff the grunts carry); both TDBs: creature_text
-- with the apologies only, template addon aura 80109 Overdoing It, respawn 120 s.
-- Ours: the click is offered only with the quest in the log (neither TDB has a condition; without it anybody in this
-- level 10-20 hub could turn a level 82-83 grunt on himself).

-- 1. Texts by what the script says when: 0 turning on the player, 1 beaten, 2 apologizing. Until now group 0, said by
--    a grunt that attacks, was "Right away, sir!" and group 1, said by a beaten one, "Please don't tell the Warlord...".
--    42818 repeats 42817 and is left out.
DELETE FROM `creature_text` WHERE `CreatureID` = 42646;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 42646, g.grp, g.idx, b.`Text`, 12, 0, 100, b.`EmotesID`, 0, 0, 0, b.`ID`, 0, g.cmt
FROM `broadcast_text` b JOIN (
  SELECT 42815 AS id, 0 AS grp, 0 AS idx, 'AWOL Grunt to Player - turns on the player' AS cmt
  UNION ALL SELECT 42816, 0, 1, 'AWOL Grunt to Player - turns on the player'
  UNION ALL SELECT 42817, 0, 2, 'AWOL Grunt to Player - turns on the player'
  UNION ALL SELECT 42819, 0, 3, 'AWOL Grunt to Player - turns on the player'
  UNION ALL SELECT 42820, 0, 4, 'AWOL Grunt to Player - turns on the player'
  UNION ALL SELECT 42821, 1, 0, 'AWOL Grunt to Player - beaten, reports for duty'
  UNION ALL SELECT 42822, 1, 1, 'AWOL Grunt to Player - beaten, reports for duty'
  UNION ALL SELECT 42823, 1, 2, 'AWOL Grunt to Player - beaten, reports for duty'
  UNION ALL SELECT 42824, 1, 3, 'AWOL Grunt to Player - beaten, reports for duty'
  UNION ALL SELECT 42803, 2, 0, 'AWOL Grunt to Player - apologizes'
  UNION ALL SELECT 42804, 2, 1, 'AWOL Grunt to Player - apologizes'
  UNION ALL SELECT 42806, 2, 2, 'AWOL Grunt to Player - apologizes'
  UNION ALL SELECT 42808, 2, 3, 'AWOL Grunt to Player - apologizes'
  UNION ALL SELECT 42810, 2, 4, 'AWOL Grunt to Player - apologizes'
  UNION ALL SELECT 42811, 2, 5, 'AWOL Grunt to Player - apologizes'
) g ON g.id = b.`ID`;

-- 2. Chewing Out only with Ready the Ground Troops in the log (CONDITION_QUESTTAKEN = incomplete; the quest has a kill
--    objective). Player::CanSeeSpellClickOn hides the click cursor from everybody else and Unit::HandleSpellClick skips
--    the cast.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 42646 AND `SourceEntry` = 80017;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,
  `ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18, 42646, 80017, 0, 0, 9, 0, 26374, 0, 0, 0, 0, 0, '', 'AWOL Grunt: Chewing Out only with Ready the Ground Troops in the log');

-- 3. Overdoing It 80109 on every grunt. A spawn's own creature_addon row replaces the template addon whole
--    (Creature::GetCreatureAddon), and most spawns have one (path, sitting) with no auras.
UPDATE `creature_addon` a JOIN `creature` c ON c.`guid` = a.`guid`
SET a.`auras` = '80109'
WHERE c.`id` = 42646 AND (a.`auras` IS NULL OR a.`auras` = '');

-- 4. Respawn 120 s as both TDBs. A grunt that has answered walks off and despawns; twelve are needed and sixteen stand
--    in the harbor, so every used one is missed until it is back. The core adds the 60 s corpse time to every respawn
--    (Creature::setDeathState, also for a despawn), so 60 is stored for a real 120 s.
UPDATE `creature` SET `spawntimesecs` = 60 WHERE `id` = 42646;

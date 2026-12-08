-- Lost Isles (LI-C2): 24868 Surrender or Else! - Ace leads the hatchlings to the naga leader (dossier L3 B1; C++ in
-- zone_lost_isles.cpp, loi_npc_crack / loi_npc_megs / loi_player_surrender_or_else).
-- What the player sees: Ace with a goblin banner and twelve naga hatchlings leads him from Megs's hill to the south island;
-- the naga are unfriendly while he is with Ace; Ace calls the leader out, the Faceless of the Deep rises from below the
-- void zone, speaks, Ace runs, the Faceless lands and attacks.
-- Sourced: Ace of this quest is 38455 (72058 "Surrender Or Else!: Summon Ace"); his lines are broadcast_text 38356 /
-- 38357 / 38379 / 38374 / 38375 / 38376 / 38381 / 38358 (wiki wording, types say / yell as the wiki).
-- Ours: TextRange 5 (Ace is private to his player, archetypes: lines of a private actor go only to him).
-- 39198 (the old Ace of this script, level 1) is 25122's follower Ace (73601): its escort lines 1-5 go; group 0 (its idea)
-- stays. Its ScriptName is set by 2026_12_12_91.
-- spell_area 72002 (24868 in the log): the spell is not in the 5.4.8 Spell.dbc, the cast failed on every area update; the
-- naga calm is now forced by the script.
UPDATE `creature_template` SET `ScriptName` = 'npc_crack_isle_gob', `AIName` = '' WHERE `entry` = 38455;
UPDATE `creature_template` SET `ScriptName` = '' WHERE `entry` = 39198 AND `ScriptName` = 'npc_crack_isle_gob';

DELETE FROM `creature_text` WHERE `CreatureID` = 39198 AND `GroupID` BETWEEN 1 AND 5;
DELETE FROM `creature_text` WHERE `CreatureID` = 38455 AND `GroupID` BETWEEN 0 AND 4;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 38455, t.g, t.i, b.`Text`, t.ty, 0, 100, 0, 0, 0, 0, b.`ID`, 5, t.c
FROM `broadcast_text` b
JOIN (SELECT 38356 id, 0 g, 0 i, 12 ty, 'Ace - 24868 summoned (short leash)' c
      UNION ALL SELECT 38357, 1, 0, 12, 'Ace - 24868 here we go'
      UNION ALL SELECT 38379, 2, 0, 14, 'Ace - 24868 leading the hatchlings'
      UNION ALL SELECT 38374, 2, 1, 14, 'Ace - 24868 leading the hatchlings'
      UNION ALL SELECT 38375, 2, 2, 14, 'Ace - 24868 leading the hatchlings'
      UNION ALL SELECT 38376, 2, 3, 14, 'Ace - 24868 leading the hatchlings'
      UNION ALL SELECT 38381, 3, 0, 14, 'Ace - 24868 calls the naga leader'
      UNION ALL SELECT 38358, 4, 0, 12, 'Ace - 24868 runs off') t ON t.id = b.`ID`;

DELETE FROM `spell_area` WHERE `spell` = 72002 AND `area` = 4720 AND `quest_start` = 24868;

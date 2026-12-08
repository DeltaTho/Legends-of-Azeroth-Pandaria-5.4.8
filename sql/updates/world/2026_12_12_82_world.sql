-- Lost Isles 14243 Warchief's Revenge: the Rope Ladders at the Vengeance Wake's hull work (LI-C1, dossier L2 F1).
--
-- GO 196396 / 196397 Rope Ladder (type 22, phase 1032) cast 68838 / 68840 "Rope Ladder A/B - Cover" on the user: a script
-- effect nothing handled, so clicking did nothing and a player in the sea by the ships could not climb back to Thrall.
-- spell_loi_rope_ladder_cover makes him cast the jump 68488 / 68489 (JUMP_DEST to the existing spell_target_position rows:
-- 966.962,3821.43,3.187 / 988.102,3811.07,3.088, the lower deck beside each ladder; MoPCore lineage, neither TDB has them).
-- Sourced: the GO -> spell -> jump pairing (names, id block). Ours: nothing else.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (68838,68840) AND `ScriptName`='spell_loi_rope_ladder_cover';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(68838,'spell_loi_rope_ladder_cover'),
(68840,'spell_loi_rope_ladder_cover');

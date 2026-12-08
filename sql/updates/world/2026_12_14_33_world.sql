-- Azshara: 66778 Reprogramming takes only the clicked shredder. Section A1, review round 1 (M1); follows
-- 2026_12_14_23. Script in src/server/scripts/Kalimdor/zone_azshara_a1.cpp.
-- What the player sees: two players who beat their Runaway Shredders side by side each keep their own; before, the
-- first click removed every beaten runaway within 10 yd and the second player's cast lost its target.
-- Ours (the spell's dummy effect is an area effect in the DBC; nothing sourced says how many it took).
-- Idempotent: DELETE + INSERT.
DELETE FROM `spell_script_names` WHERE `spell_id` = 66778 AND `ScriptName` = 'spell_azshara_reprogramming';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(66778,'spell_azshara_reprogramming');

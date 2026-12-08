-- Azshara: 66993 Quest Phase - Victory Aura leaves no aura behind. Section A1, walks A1-gate M8 / round 2 m5; follows
-- 2026_12_14_26. Script spell_azshara_victory_aura in zone_azshara_a1.cpp.
-- The dead Talrendis Ancient casts it on the players around who have Arborcide unfinished: effect 1 credits them,
-- effect 0 left a one-hour aura (detect invisibility) that nothing in this core uses. The aura is removed after the hit.
-- What the player sees: no stray one-hour buff after the Ancient falls. Ours.
-- Idempotent: DELETE + INSERT.
DELETE FROM `spell_script_names` WHERE `spell_id` = 66993 AND `ScriptName` = 'spell_azshara_victory_aura';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(66993,'spell_azshara_victory_aura');

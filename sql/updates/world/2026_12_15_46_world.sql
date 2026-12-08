-- Azshara, Farewell, Minnow (14392): the Faded Wizard Hat 53057 changes its wearer.
-- Its use spell 74589 "Identity Crisis" is a transform into creature 0; the fifteen spells 74590-74604 of the same
-- name transform into Xylem's apprentices, and nothing picked one (no spell_script_names, spell_linked_spell or
-- SmartAI on any of them): using the hat showed a buff and no change.
-- Ships with zone_azshara_b3.cpp (spell_azshara_identity_crisis).
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_azshara_identity_crisis';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(74589,'spell_azshara_identity_crisis');

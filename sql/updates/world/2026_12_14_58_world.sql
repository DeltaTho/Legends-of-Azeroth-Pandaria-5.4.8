-- Azshara, Northern Rocketway: Ice Cold (14261), the Cryomatic 16. Ships with the three scripts in zone_azshara_a2.cpp.
-- Sourced: the quest's objective, description, progress and completion texts (freeze the drakes, they drop out of the
-- sky, "frozen, shattered drake parts"); spell ids, the 3 s channel and the 10 s freeze from the DBC (69230 -> 69202,
-- whose base points name 69252 Frost Explosion).
-- Why scripts: 69230's one periodic tick triggers 69202 at TARGET_UNIT_CHANNEL_TARGET when the channel is already over
-- (Spell::SendChannelUpdate(0) clears the channel object first), so it found no target and nothing happened.
-- Ours: the stun, the shatter at the end of the 10 s, the kill counting as the player's, the frozen drake not evading.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (69230, 69202, 69252);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(69230, 'spell_azshara_cryomatic_freeze_lens'),
(69202, 'spell_azshara_cryomatic_frozen'),
(69252, 'spell_azshara_cryomatic_frost_explosion');

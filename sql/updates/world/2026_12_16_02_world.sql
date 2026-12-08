-- Azshara, Azsharite Experiment Number Two (14388): the two auras of the rat ride (scripts in zone_azshara_b6.cpp).
-- 1. 68710 Shrunkified shrinks the player to a tenth of his size.
-- Effect 0 is MOD_SCALE -140, which this core multiplies into a scale of -0.4. spell_azshara_shrunkified sets the amount
-- that gives 0.1, the floor later servers apply to a player. Sourced: the aura's tooltip "Shrunk to mouse size". Ours:
-- 0.1 as the size.
-- The same script re-sends the NPC flags of the creatures in view when the aura is applied and removed, which is what
-- makes a Rocketway Rat clickable after the shrink (its spellclick condition is this aura, file 2026_12_16_01), and it
-- ends a ride when the aura goes (sourced: rats can be mounted "as long as you are shrunken", Wowhead 2010-11-24 reply).
-- In the same commit SpellInfo::_IsPositiveEffect lists 68710 as positive: its slow made it a debuff that could not be
-- clicked off, where players right-clicked the buff off (Wowhead 2011-09-24); Spell.dbc does not forbid cancelling it.
DELETE FROM `spell_script_names` WHERE `spell_id` = 68710;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (68710, 'spell_azshara_shrunkified');

-- 2. 68726 Riding a Rat must not exist on a player who is not on a rat: Gormungan's "Hum - Wha?" page, his SQUEAK!!
-- option and the squeak ask for the rider's half of it (effect 1, a dummy aura on the rider; effect 0 is the vehicle
-- aura on the rat). That half was saved with the character: logging out on a rat, or a crash, brought the player back on
-- foot with a permanent "Riding a Rat" and a SQUEAK!! without a rat. It is not saved any more, and a row saved before is
-- dropped at the next login (Aura::CanBeSaved is asked on load too). spell_azshara_riding_a_rat sets the rider down when
-- his half is clicked off alone. Ours (how a server keeps the aura honest); the rule it protects is sourced.
DELETE FROM `spell_custom_attribute` WHERE `spell` = 68726 AND `attribute` = 'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB';
INSERT INTO `spell_custom_attribute` (`spell`, `attribute`, `comment`) VALUES
(68726, 'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB', 'Riding a Rat (Azshara) - the rider''s half does not outlive the ride');
DELETE FROM `spell_script_names` WHERE `spell_id` = 68726;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (68726, 'spell_azshara_riding_a_rat');

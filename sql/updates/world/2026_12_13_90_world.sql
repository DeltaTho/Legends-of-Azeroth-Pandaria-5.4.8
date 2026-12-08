-- Lost Isles, 24952 Rocket Boot Boost: the Rockin' Powder Infused Rocket Boots (item 52032, spell 72971) used while still
-- riding a pair of Super Booster Rocket Boots first set the player out of them, so the jump to Hobart runs on him and not
-- on a vehicle passenger (walk LW5; ours). The C++ is spell_lovolc_rockin_powder_rocket_boots.
DELETE FROM `spell_script_names` WHERE `spell_id` = 72971;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(72971, 'spell_lovolc_rockin_powder_rocket_boots');

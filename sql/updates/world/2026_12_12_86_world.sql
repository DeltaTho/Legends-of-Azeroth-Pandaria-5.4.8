-- Lost Isles 14001 / 14474 Goblin Escape Pods: Gallywix only from the first pod, also after a relog (LI-C1, walk LW1-M4).
--
-- 67433 "Trade Prince Controller Aura" (the pod SAI's "this pod holds Gallywix" switch) is a spell_linked_spell type 2 link of
-- the Thermohydratic Flippers 68258, so a relog or a return to the zone re-added it after Gallywix had been freed.
-- spell_loi_trade_prince_controller removes it again when the player already has progress on the objective (any opened
-- pod; the first one always held Gallywix). Ours.
DELETE FROM `spell_script_names` WHERE `spell_id`=67433 AND `ScriptName`='spell_loi_trade_prince_controller';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(67433,'spell_loi_trade_prince_controller');

-- Ashenvale fix round 1 (S5, item 4): 13888 Vortex.
-- 65187 Whirling Vortex: the player's half (effect 1, dummy aura) is a separate aura owned by the player and was saved over a
-- relog as a stray permanent buff (Aura::CanBeSaved only skips the aura holding CONTROL_VEHICLE): DONT_SAVE.
-- The Vortex's gossip cast of 65186 is triggered as well as forced on the invoker (cast flags 16 -> 18): a mounted player was
-- refused ("You can't do that while mounted") and nothing came; boarding dismounts him (Unit::_EnterVehicle). Ours.
DELETE FROM `spell_custom_attribute` WHERE `spell`=65187;
INSERT INTO `spell_custom_attribute` (`spell`,`attribute`,`comment`) VALUES
(65187,'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB','Whirling Vortex (13888/13886): the rider''s half must not outlive the ride over a logout');
UPDATE `smart_scripts` SET `action_param2`=18 WHERE `entryorguid`=34289 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=65186;

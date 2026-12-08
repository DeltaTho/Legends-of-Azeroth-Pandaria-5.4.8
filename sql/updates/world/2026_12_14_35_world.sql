-- Azshara: The Refleshifier (14194) works on Mountainfoot Miners only, and not on one that is being carried.
-- Section A1, walk A1-mine M2, M4. Script spell_azshara_refleshification in zone_azshara_a1.cpp.
-- What the player sees: using the item on anything but a stone miner gives "invalid target"; a miner on a Stone Cold
-- player's back cannot be turned to flesh there (it was credited to the item's user and the carrier lost his load).
-- Ours (no source describes either case; the item's text names the miners).
-- Idempotent: DELETE + INSERT.
DELETE FROM `spell_script_names` WHERE `spell_id` = 67362 AND `ScriptName` = 'spell_azshara_refleshification';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(67362,'spell_azshara_refleshification');

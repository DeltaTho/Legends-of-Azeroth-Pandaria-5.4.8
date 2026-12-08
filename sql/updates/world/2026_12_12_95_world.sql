-- Lost Isles, 25213 The Slave Pits: Greely puts the player in the Footbomb Uniform to take it to the Slave Pits
-- (dossier L6 E3; plan LI-C3).
--
-- Sourced: quest text ("take the footbomb uniform up the road to the southwest"), Greely's accept line (SAI 38124 id 4),
-- Sassy's reward text ("Hobart will get that footbomb uniform converted"); DBC 89164 "The Slave Pits: Summon Footbomb
-- Uniform" (SUMMON 47956, SummonProperties 827 = vehicle, ride 89174), 47956 (vehicle 1293, seat 9017: CAN_CONTROL,
-- CAN_ENTER_OR_EXIT, HIDE_PASSENGER). Nothing cast 89164 (orphan).
-- Ours: the trigger (Greely's SAI on accepting 25213 has the player cast it; id 260 keeps clear of the ids LI-Q1/LI-Q2
-- give Greely) and the end (npc_lovolc_slave_pits_footbomb_uniform: the player steps out within 15 yd of Sassy at the
-- Slave Pits, or when 25213 leaves his log; VehicleAI then dismisses the uniform).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 38124;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38124 AND `source_type` = 0 AND `id` = 260;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38124, 0, 260, 0, 19, 0, 100, 0, 25213, 0, 0, 0, 0, 85, 89164, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Assistant Greely - On Quest 25213 Accepted - Invoker Cast The Slave Pits: Summon Footbomb Uniform');
UPDATE `creature_template` SET `ScriptName` = 'npc_lovolc_slave_pits_footbomb_uniform' WHERE `entry` = 47956;

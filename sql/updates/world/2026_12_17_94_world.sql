-- Azshara, 14155 Arborcide: the Talrendis Ancient 35198 is back 60 s after he falls, not 6 minutes.
--
-- 2026_12_14_26 says "He is back after 60 s" on the strength of the spawn's 60 s respawn time. The core adds the corpse
-- time to it (Creature::setDeathState: respawn = death + spawn time + corpse time), and for an elite (rank 1) that is
-- 300 s (Corpse.Decay.ELITE): he lay five minutes and was back after six (smoke test 2026-12-07: still a corpse 69 s
-- after the kill). There is one Ancient for everybody on the quest, and nothing to loot on him.
-- Ours (no source gives a time): he lies 30 s and stands again 30 s later.
--   SmartAI id 14: on spawn and respawn (event 11 also runs when the AI is created) set the corpse time to 30 s. The
--   value lives on the creature object, so it has to be set before the death that uses it; ids 0-13 are unchanged.
--   Spawn 242310: spawn time 60 -> 30.
-- A despawn would not do it here: Creature::ForcedDespawn removes the corpse without touching the respawn time.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35198 AND `source_type` = 0 AND `id` = 14;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35198,0,14,0,11,0,100,0,0,0,0,0,0,116,30,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Talrendis Ancient - On Respawn - Set Corpse Delay 30 s');

UPDATE `creature` SET `spawntimesecs` = 30 WHERE `guid` = 242310 AND `id` = 35198;

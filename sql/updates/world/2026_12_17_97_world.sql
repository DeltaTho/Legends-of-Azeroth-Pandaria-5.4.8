-- Azshara: elite quest objectives come back in the time their spawn rows mean, not five minutes later.
--
-- Same fault as the Talrendis Ancient (2026_12_17_94): the core adds the corpse time to the spawn time
-- (Creature::setDeathState: respawn = death + spawn time + corpse time), and a rank 1 creature's corpse time is 300 s
-- (Corpse.Decay.ELITE). A looted corpse loses half of what is left of it (Rate.Corpse.Decay.Looted 0.5). So a 60 s
-- spawn row meant 360 s, or about 210 s once looted. Smoke test 2026-12-07: Lady Silisthra still a corpse 73 s after
-- her death, back as the elite by 232-249 s.
-- The corpse time lives on the creature object and is read at the moment of death: one SmartAI row each, on spawn and
-- respawn (event 11 also runs when the AI is created), action 116 SET_CORPSE_DELAY. Existing ids are untouched; the
-- new row takes the next free id. Ours (no source gives a time): every number below.
--
--   One spawn, one needed, shared by everybody on the quest:
--     Lord Kassarus 36822 (14484), nothing to loot: lies 30 s, spawn time 60 -> 30: back after 60 s.
--       His Rooted row (creature_template_movement, 2026_12_16_46) and SmartAI ids 0-1 stay.
--     Lady Silisthra 35880, Lady Vesthra 35881 (14295), with loot: lie 60 s as an ordinary creature does, spawn time
--       60 -> 30: back after 90 s, or about 60 s when looted at once. Their rows are loaded under their own entries
--       (npc_azshara_sea_sister is a SmartAI; the weakened twins 35883 / 35884 are the same object, which keeps the
--       value through the entry change and has its own entry back at the respawn). Nothing in section B1's files or
--       script touches the corpse or the respawn.
--   Several spawns, spawn time left at 60:
--     Talrendis Glaive Thrower 36890 (24430, 12 spawns, 6 needed, nothing to loot): lies 30 s: back after 90 s.
--     Enslaved Son of Arkkoroc 36868 (14472, 15 spawns, 1 needed, with loot): lies 60 s: back after 120 s, as an
--       ordinary creature with a 60 s row.
-- Malicion 36649 (24467) already has his corpse time from his script (zone_azshara_c4.cpp). World rares (rank 2 / 4,
-- 8 h) and the rank 1 creatures that are no kill objective (Balboa, the giants, NPCs) are not touched.
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND ((`entryorguid` = 36822 AND `id` = 2) OR (`entryorguid` = 35880 AND `id` = 11)
  OR (`entryorguid` = 35881 AND `id` = 10) OR (`entryorguid` = 36890 AND `id` = 2) OR (`entryorguid` = 36868 AND `id` = 1));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36822,0,2,0,11,0,100,0,0,0,0,0,0,116,30,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lord Kassarus - On Respawn - Set Corpse Delay 30 s'),
(35880,0,11,0,11,0,100,0,0,0,0,0,0,116,60,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lady Silisthra - On Respawn - Set Corpse Delay 60 s'),
(35881,0,10,0,11,0,100,0,0,0,0,0,0,116,60,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lady Vesthra - On Respawn - Set Corpse Delay 60 s'),
(36890,0,2,0,11,0,100,0,0,0,0,0,0,116,30,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Talrendis Glaive Thrower - On Respawn - Set Corpse Delay 30 s'),
(36868,0,1,0,11,0,100,0,0,0,0,0,0,116,60,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Enslaved Son of Arkkoroc - On Respawn - Set Corpse Delay 60 s');

UPDATE `creature` SET `spawntimesecs` = 30 WHERE (`guid` = 242984 AND `id` = 36822) OR (`guid` = 243716 AND `id` = 35880) OR (`guid` = 243715 AND `id` = 35881);

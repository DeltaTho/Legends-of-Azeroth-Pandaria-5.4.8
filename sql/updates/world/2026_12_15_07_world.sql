-- Azshara, quest 14413 The Pinnacle of Learning: accepting it carries the player to the foot of the Arcane Pinnacle.
-- Sourced: the player is carried there on accept: Wowhead 2013-11-10 [+1] "before accepting the transport to the
--          pinnacle"; completion text "Here so soon! Lovely trip I hope. Not too nauseous"; wiki screenshot "Travelling
--          in style"; description "off you go. To my Arcane Pinnacle. I will meet you there".
-- Not found in any source: how (no transport spell in Spell.dbc 68000-70100, no spell_target_position at the
--          Pinnacle in mop or TDB 442, no gossip option on menu 10800, no Xylem AI in either TDB).
-- Ours (user question Q5, default): an instant teleport of the accepting player to 4 yd in front of the Image 36334
--          (guid 311466 at 4838.26,-6444.98,19.78, o 4.957), on the terrain (19.06). The island stays reachable by
--          swimming (Wowhead 2011-07-26), so a failed teleport never blocks the quest.
--          Every accept at him teleports: he is the quest's only giver (creature_queststarter) and has one spawn
--          (244287, at the base camp, 520 yd from the island), so nobody accepts it while standing on the island.
--          A mounted player arrives mounted (a teleport within the map does not dismount).
-- 35187 becomes a SmartAI creature here; this file owns id 0 only (the trials add their rows to the same entry).
-- He keeps his template aura 68543 (the 14340 hat check); SmartAI does not touch it.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=35187;
DELETE FROM `smart_scripts` WHERE `entryorguid`=35187 AND `source_type`=0 AND `id`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
 `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,
 `action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,
 `target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35187,0,0,0,19,0,100,0,14413,0,0,0,0,62,1,0,0,0,0,0,7,0,0,0,0,4839.23,-6448.86,19.3,1.816,'Image of Archmage Xylem - On Quest The Pinnacle of Learning Accepted - Teleport Invoker to the foot of the Arcane Pinnacle');

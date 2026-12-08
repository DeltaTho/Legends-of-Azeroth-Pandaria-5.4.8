-- Lost Isles (LI-Q2, walk LW7 M1): Sassy rockets the player to Thrall at the Final Confrontation hand-in.
-- The 25251 hand-in flips the player to phase 185 (LI-P 01), so the overlook Sassy 371710 who offers Victory! by pop-up
-- leaves view under the pop-up; if the client closes it, the only giver is the dock Sassy 375878, 273 yd away, and nothing
-- tells the player to go there. Now Sassy's 25251 reward (72, id 257: out of the uniform) is followed at once by the rocket
-- jump 74028 to the dock beside Thrall (4.6 yd) and the dock Sassy (39 yd): the player can accept Victory! from the
-- pop-up or from her there, and hand it in to Thrall. The accept no longer jumps (it would only be a hop).
-- Sourced: 25265's text "Thrall is going to want to speak with you first. I'll rocket you over there."; DBC 74028 "Jump
-- to the Gallywix Docks". Ours: the rocket comes with the 25251 hand-in instead of 25265's accept.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38387 AND `source_type` = 0 AND `id` IN (257, 258);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38387,0,257,258,20,0,100,0,25251,0,0,0,0,28,73989,0,0,0,0,0,22,0,0,0,0,0,0,0,0,'Sassy Hardwrench - On Quest 25251 Rewarded - Remove The Ultimate Footbomb Uniform from the invoker''s vehicle'),
(38387,0,258,0,61,0,100,0,0,0,0,0,0,85,74028,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Sassy Hardwrench - Linked - Player casts Rockin'' Powder Infused Rocket Boots (jump to Thrall at the Gallywix Docks)');

-- Lost Isles (LI-Q2): 25265 Victory! - Sassy rockets the player to Thrall (dossier L6 F10, F11).
-- What the player sees: on handing in Final Confrontation he is put out of the Ultimate Footbomb Uniform; on taking
-- Victory! from Sassy he is launched by rocket boots from the overlook onto the dock beside Thrall (74028: jump to the
-- spot, pacified for the flight).
-- Sourced: quest text "Thrall is going to want to speak with you first. I'll rocket you over there."; DBC 74028 "Rockin'
-- Powder Infused Rocket Boots" (description "Jump to the Gallywix Docks.", JUMP_DEST to its spell_target_position
-- 2355.30, 2483.69, 11.17, 4.6 yd from Thrall 375864); TDB both and Wowhead list Sassy as the only giver (F11: Thrall's
-- extra start would skip the rocket).
-- Ours: the dismount at the 25251 hand-in (74916's REMOVE_AURA takes only the player's copy of the ride aura 73989, so he
-- stayed seated, and a jump from a vehicle seat is unsafe): Sassy removes 73989 from the uniform he sits in, whose
-- CONTROL_VEHICLE aura then ejects him.
DELETE FROM `creature_queststarter` WHERE `id` = 38935 AND `quest` = 25265;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38387 AND `source_type` = 0 AND `id` IN (257, 258);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38387,0,257,0,20,0,100,0,25251,0,0,0,0,28,73989,0,0,0,0,0,22,0,0,0,0,0,0,0,0,'Sassy Hardwrench - On Quest 25251 Rewarded - Remove The Ultimate Footbomb Uniform from the invoker''s vehicle'),
(38387,0,258,0,19,0,100,0,25265,0,0,0,0,85,74028,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Sassy Hardwrench - On Quest 25265 Accepted - Player casts Rockin'' Powder Infused Rocket Boots (jump to Thrall)');

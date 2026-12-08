-- Kezan: Waltz Right In (14123) - the Keensnout Potbelly pigs smell through the disguise, and stand where the retail sniff has
-- them (dossier KB, KB-8; plan K-Q "a pig's aggro strips the cap").
--
-- Mop: the four phase-32 pigs (two pairs 2-4 yd apart, wander 3 yd) just pull like any hostile beast; nothing removes
-- Hobart's Ingenious Cap of Mook Foolery 67435 (FORCE_REACTION neutral to the Villa Mooks' faction 960), so the mooks stay
-- neutral whatever the pigs do.
-- Sourced: quest text ("beware the Keensnout Potbelly pigs"), Wowhead 2010-12-12 [+3], 2011-10-30 [+2] (get too close and the
-- disguise drops, the mooks attack), 2010-12-08 reply (leaving and coming back gives the cap again); TDB 4.4.2 / 12.1.0: two
-- pigs, 253115 at -8123.16,1872.96,55.742 (facing 3.97422) and 253251 at -8080.37,1906.44,54.7875 (5.49888, by the pool with
-- mook 253250), MovementType 1, wander 10.
-- Ours: the strip itself (the cap's own server-side trigger 70467 is not in the 5.4.8 Spell.dbc): on aggro the pig removes
-- 67435 from the player it engaged. It does not stay off until the player leaves: spell_area gives it back on the next area /
-- zone change and on ANY quest status change (Player::SendQuestUpdate), e.g. the third 14123 item completing the quest,
-- possibly while the pig still fights. If a pet takes the pig's aggro, the invoker is the pet and nothing is removed. A
-- lasting strip would need C++ (not in this SQL section). The two other
-- pigs (230343, 230511) are removed; KP keeps their phase work off these guids.
DELETE FROM `smart_scripts` WHERE `entryorguid`=35613 AND `source_type`=0 AND `id`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35613,0,1,0,4,0,100,0,0,0,0,0,0,28,67435,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Keensnout Potbelly - On Aggro - Remove Hobart''s Cap of Mook Foolery from the player it engaged');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=35613 AND `ScriptName`='';
UPDATE `creature` SET `position_x`=-8123.16, `position_y`=1872.96, `position_z`=55.742, `orientation`=3.97422, `MovementType`=1, `wander_distance`=10 WHERE `guid`=230336 AND `id`=35613;
UPDATE `creature` SET `position_x`=-8080.37, `position_y`=1906.44, `position_z`=54.7875, `orientation`=5.49888, `MovementType`=1, `wander_distance`=10 WHERE `guid`=230510 AND `id`=35613;
DELETE FROM `creature_addon` WHERE `guid` IN (230343,230511);
DELETE FROM `creature` WHERE `guid` IN (230343,230511) AND `id`=35613;

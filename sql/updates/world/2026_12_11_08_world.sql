-- Kezan: Fourth and Goal (24503 / 28414) - Deathwing appears over the smokestacks and is seen along his whole flight; his
-- lines and the Coach's hints go to the scorer only (dossier KA, F-12 a/b/c, KA-12; plan "Deferred": 69988 sound).
--
-- Mop: quest_fourth_and_goal casts 66322 Summon Deathwing on COMPLETE. Its summon effect is DEST_NEARBY_ENTRY (range index 13,
-- "Anywhere") with no condition, so the nearest object - the player or his shredder - is taken, Deathwing 48572 is created there
-- and flies ~140 yd west to his path's first point above
-- the goal (waypoints 4857200 #1 -8389.7,1482.5,166.7); with normal visibility on a 90 yd map most of his flight is unseen. His
-- yell and boss emote, and the Coach's two boss-emote hints, reach every player around the field.
-- Not used: KA-12's implicit-target condition (66322 -> entry 37203). (An earlier version of this comment said the spell's
-- range is 0 yd so the condition could not work; that read the wrong SpellMisc column - the range is "Anywhere" and the
-- condition would work too. Walk K2-M7.) The teleport below puts him over the stacks either way; it is kept.
-- Sourced: wiki Fourth and Goal ("Deathwing flies into frame toward Mount Kajaro", yell, boss emote "What did that dragon do to
-- Mount Kajaro?!!!"); BroadcastText 48816 (yell), 37041 (emote), 36985 / 37050 (the Coach's hints); 69988 "Fourth and Goal:
-- Deathwing Sound 4" pairs sound 23230 (SoundEntries "Quest - Kezan (Fourth and Goal: Deathwing Sound 4)") with text 37041.
-- Ours: Deathwing starts at his path's first point (teleported there by his own SmartAI the moment he is summoned) instead
-- of on the player; Gigantic visibility (type 4); every line personal (TextRange 5: SmartAI talk falls back to the summoner,
-- the Coach's C++ hints name the player).
-- What the player sees: after the kick Deathwing hangs over the smokestacks, yells, circles west and north, swoops toward the
-- field, the emote and his sound play, and he flies off east.
DELETE FROM `smart_scripts` WHERE `entryorguid`=48572 AND `source_type`=0 AND `id` IN (0,5);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(48572,0,0,5,54,0,100,0,0,0,0,0,0,62,648,0,0,0,0,0,1,0,0,0,0,-8389.72,1482.54,166.736,2.66,'Deathwing - On Just Summoned - Teleport to the first point of his path, over the smokestacks'),
(48572,0,5,1,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Deathwing - Linked - Yell Line 0');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=48572 AND `ScriptName`='';
UPDATE `creature_template_addon` SET `visibilityDistanceType`=4 WHERE `entry`=48572;
UPDATE `creature_text` SET `TextRange`=5, `BroadcastTextId`=48816 WHERE `CreatureID`=48572 AND `GroupID`=0;
UPDATE `creature_text` SET `TextRange`=5, `BroadcastTextId`=37041, `Sound`=23230 WHERE `CreatureID`=48572 AND `GroupID`=1;
UPDATE `creature_text` SET `TextRange`=5, `BroadcastTextId`=36985 WHERE `CreatureID`=37106 AND `GroupID`=3;
UPDATE `creature_text` SET `TextRange`=5, `BroadcastTextId`=37050 WHERE `CreatureID`=37106 AND `GroupID`=4;

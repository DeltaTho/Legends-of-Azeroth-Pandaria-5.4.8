-- Kezan: Megs Dreadshredder's lines for 14071 Rolling with my Homies and 14121 Robbing Hoods (dossier KA, F-08, KA-08; dossier
-- KB, KB-6; hand-off H-5).
--
-- Mop: on accepting 14071 Megs says "Here they are! Okay, you three make sure that you help him out today..." and on the
-- hand-in the key instructions ("Use the Keys to the Hot Rod ... Pick up your friends"): swapped. Her accept rows also add the
-- Lost Isles detections 73593/73595/73597 "Free Their Minds: See Quest Invisibility 01-03" (types 7/8/9), which would keep a
-- picked-up homie visible once the homies are quest-invisible (2026_12_11_06). No line on accepting 14121.
-- Sourced: TDB 4.4.2 / 12.1.0 SmartAI 34874: 14071 taken -> say 0 + boss emote 1; 14071 finished -> say 2; 14121 taken ->
-- boss emote 3 (BroadcastText 48844, already in creature_text); wiki Rolling with my Homies (On accept / On complete) and
-- Robbing Hoods. Group 0 ("Ooh, I think you're gonna like this, boss!") stays on 28349's reward, which auto-offers 14071 in the
-- same moment.
-- Ours: the two boss emotes are personal (TextRange 5), so bystanders at the hub do not get another player's key or loot hint;
-- the 14071 hand-in line is said to the player (target invoker) so $g him : her; follows the player.
UPDATE `smart_scripts` SET `action_param1`=2, `target_type`=7 WHERE `entryorguid`=34874 AND `source_type`=0 AND `id`=1 AND `event_type`=20 AND `event_param1`=14071;
UPDATE `smart_scripts` SET `action_param1`=1 WHERE `entryorguid`=34874 AND `source_type`=0 AND `id`=201 AND `event_type`=19 AND `event_param1`=14071;
DELETE FROM `smart_scripts` WHERE `entryorguid`=34874 AND `source_type`=0 AND `id` IN (5,202,203,204,205,206,207);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34874,0,5,0,19,0,100,0,14121,0,0,0,0,1,3,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Megs Dreadshredder - On Quest 14121 Accepted - Boss Emote Line 3 (Hot Rod hint)');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=34874 AND `ScriptName`='';
UPDATE `creature_text` SET `TextRange`=5 WHERE `CreatureID`=34874 AND `GroupID` IN (1,3);

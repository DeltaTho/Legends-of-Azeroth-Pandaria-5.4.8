-- Azshara, Valormok: Wind Rider Gorsch, the sick pilot beside Jr. Bombardier Hackel (Blacken the Skies 24430: "Gorsch
-- here had a bad experience at the all-you-can-eat seafood joint back in town, and now we're short a pilot").
-- Section C3, dossier C7-valormok-offensive (24430 claim 15). Cosmetic.
-- He has the gossip flag and no menu, so he answered with the default greeting. 5.4.8 broadcast_text holds his greeting
-- 36729 ("<The orc before you looks greener than usual.> ...") and six sick lines 36730-36735 ("*Urp!*", "Shouldn't have
-- had ... the clams ...", "It was ... the chowder.", ...); neither TDB has a menu, npc_text or creature_text for him.
-- Ours: menu 10849 and npc_text 15062 (free here and unused in both TDBs), that he says the lines aloud, and the timer
-- (first after 10-30 s, then every 45-90 s while a player is near).
DELETE FROM `npc_text` WHERE `ID` = 15062;
INSERT INTO `npc_text` (`ID`,`text0_0`,`text0_1`,`BroadcastTextID0`,`lang0`,`Probability0`,`VerifiedBuild`)
SELECT 15062, `Text`, '', 36729, 0, 1, 0 FROM `broadcast_text` WHERE `ID` = 36729;
DELETE FROM `gossip_menu` WHERE `MenuID` = 10849;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`,`VerifiedBuild`) VALUES (10849,15062,0);
UPDATE `creature_template` SET `gossip_menu_id` = 10849, `AIName` = 'SmartAI' WHERE `entry` = 36902;
DELETE FROM `creature_text` WHERE `CreatureID` = 36902;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 36902, 0, `ID` - 36730, `Text`, 12, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Wind Rider Gorsch - sick chatter'
FROM `broadcast_text` WHERE `ID` BETWEEN 36730 AND 36735;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36902 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
  `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,
  `action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,
  `target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36902,0,0,0,1,0,100,0,10000,30000,45000,90000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Wind Rider Gorsch - Out of Combat - Say Line 0 (random sick line)');

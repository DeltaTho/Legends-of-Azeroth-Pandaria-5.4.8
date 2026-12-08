-- Azshara, Rocketway Exchange: Mystery of the Sarcen Stone (14216), the memorial exchange after the turn-in, and
-- Custer Clubnik's faction.
-- Sourced: Wowhead quest 14216 2010-11-25 [+51], npc 35087 2010-11-25 [+56], npc 35088 2010-12-11 [+11]; wiki
-- Mystery_of_the_Sarcen_Stone "On complete" (five says in this order). Broadcast texts 36494 and 36495 (Malynea, female
-- text, emote 1), 36496-36498 (Clubnik). Clubnik's faction 2159 in both TDBs (35 here made him friendly to Alliance).
-- Ours: the gaps between the lines and the 60 s guard (two hand-ins in a row play it once).
-- Malynea keeps her gossip: SmartAI's gossip hello falls through to the default menu 10641.

DELETE FROM `creature_text` WHERE (`CreatureID` = 35087 AND `GroupID` IN (0, 1)) OR (`CreatureID` = 35088 AND `GroupID` IN (0, 1, 2));
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(35087,0,0,'Did you hear that, Clubnik? Those that died defending Lake Mennar are heroes. Their selfless actions may have even saved this entire world! A memorial should be erected.',12,0,100,1,0,0,0,36494,0,'Malynea Skyreaver - 14216 rewarded'),
(35087,1,0,'Clubnik? I hope you die. In a fire.',12,0,100,1,0,0,0,36495,0,'Malynea Skyreaver - 14216 rewarded'),
(35088,0,0,'Sure I hear ya.',12,0,100,0,0,0,0,36496,0,'Custer Clubnik - 14216 rewarded'),
(35088,1,0,'Howsabout a ... Memorial  Fuel Depot?',12,0,100,0,0,0,0,36497,0,'Custer Clubnik - 14216 rewarded'),
(35088,2,0,'It''ll be very tasteful!',12,0,100,0,0,0,0,36498,0,'Custer Clubnik - 14216 rewarded');

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35087 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE (`entryorguid` = 35087 AND `source_type` = 0 AND `id` = 0) OR (`entryorguid` = 3508700 AND `source_type` = 9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
 `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,
 `action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,
 `target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35087,0,0,0,20,0,100,0,14216,60000,60000,0,0,80,3508700,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Malynea Skyreaver - On Reward Mystery of the Sarcen Stone - Run Script'),
(3508700,9,0,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Malynea Skyreaver - Script - Say memorial'),
(3508700,9,1,0,0,0,100,0,7000,7000,0,0,0,1,0,0,0,0,0,0,19,35088,25,0,0,0,0,0,0,'Malynea Skyreaver - Script - Clubnik: Sure I hear ya'),
(3508700,9,2,0,0,0,100,0,3000,3000,0,0,0,1,1,0,0,0,0,0,19,35088,25,0,0,0,0,0,0,'Malynea Skyreaver - Script - Clubnik: Memorial Fuel Depot'),
(3508700,9,3,0,0,0,100,0,3000,3000,0,0,0,1,2,0,0,0,0,0,19,35088,25,0,0,0,0,0,0,'Malynea Skyreaver - Script - Clubnik: very tasteful'),
(3508700,9,4,0,0,0,100,0,4000,4000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Malynea Skyreaver - Script - Say I hope you die');

UPDATE `creature_template` SET `faction` = 2159 WHERE `entry` = 35088;

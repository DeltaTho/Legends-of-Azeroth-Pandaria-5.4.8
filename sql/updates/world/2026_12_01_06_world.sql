-- Stonetalon Mountains (Horde), scope A (optional, flavour): Overlord Krom'gar's address to the grunts at Krom'gar Fortress
-- Comment 2010-11-24 [+12] (full text; broadcast texts 41713-41751: Orcish, emotes as their EmotesID). Neither TDB has it; the interval is ours (10 min).
-- Krom'gar 41023 gets SmartAI here: another scope adding Krom'gar events uses ids from 1 and another action list id.
DELETE FROM `creature_text` WHERE `CreatureID`=41023;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(41023,0,0,'Grunts, ATTENTION!',12,1,100,0,0,0,0,41713,0,'Overlord Krom''gar'),
(41023,1,0,'I am perplexed. Troubled by what I witness...',12,1,100,0,0,0,0,41724,0,'Overlord Krom''gar'),
(41023,2,0,'How has our revered Warchief failed you?',12,1,100,0,0,0,0,41740,0,'Overlord Krom''gar'),
(41023,3,0,'Your families no longer starve.',12,1,100,0,0,0,0,41742,0,'Overlord Krom''gar'),
(41023,4,0,'Your loved ones live with shelter over their heads.',12,1,100,1,0,0,0,41743,0,'Overlord Krom''gar'),
(41023,5,0,'You may walk through the streets of Orgrimmar with pride!',12,1,100,5,0,0,0,41745,0,'Overlord Krom''gar'),
(41023,6,0,'We are the new Horde, and under Warchief Hellscream, we are masters of our own destinies.',12,1,100,0,0,0,0,41746,0,'Overlord Krom''gar'),
(41023,7,0,'WHY THEN, have we failed to take Stonetalon Mountains?',12,1,100,5,0,0,0,41747,0,'Overlord Krom''gar'),
(41023,8,0,'How have the Alliance been able to halt the great Horde war machine?',12,1,100,0,0,0,0,41748,0,'Overlord Krom''gar'),
(41023,9,0,'From this day forth, failure is no longer an option.',12,1,100,0,0,0,0,41749,0,'Overlord Krom''gar'),
(41023,10,0,'Under Hellscream''s watchful guise, live or die, we take Stonetalon.',12,1,100,0,0,0,0,41750,0,'Overlord Krom''gar'),
(41023,11,0,'Do not falter, for Hellscream''s eyes are upon you all!',12,1,100,0,0,0,0,41751,0,'Overlord Krom''gar');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=41023 AND `AIName`='';
DELETE FROM `smart_scripts` WHERE (`entryorguid`=41023 AND `source_type`=0 AND `id`=0) OR (`entryorguid`=4102300 AND `source_type`=9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(41023,0,0,0,1,0,100,0,120000,240000,600000,600000,0,80,4102300,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Overlord Krom''gar - Out of Combat - Run the address (every 10 min, ours)'),
(4102300,9,0,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar address - line 0'),
(4102300,9,1,0,0,0,100,0,4000,4000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar address - line 1'),
(4102300,9,2,0,0,0,100,0,5000,5000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar address - line 2'),
(4102300,9,3,0,0,0,100,0,5000,5000,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar address - line 3'),
(4102300,9,4,0,0,0,100,0,4000,4000,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar address - line 4'),
(4102300,9,5,0,0,0,100,0,5000,5000,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar address - line 5'),
(4102300,9,6,0,0,0,100,0,5000,5000,0,0,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar address - line 6'),
(4102300,9,7,0,0,0,100,0,6000,6000,0,0,0,1,7,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar address - line 7'),
(4102300,9,8,0,0,0,100,0,5000,5000,0,0,0,1,8,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar address - line 8'),
(4102300,9,9,0,0,0,100,0,5000,5000,0,0,0,1,9,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar address - line 9'),
(4102300,9,10,0,0,0,100,0,5000,5000,0,0,0,1,10,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar address - line 10'),
(4102300,9,11,0,0,0,100,0,5000,5000,0,0,0,1,11,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar address - line 11');

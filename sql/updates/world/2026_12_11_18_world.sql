-- Kezan: the lines of Candy Cane, Chip Endale, the FBoK Bank Teller and the Claims Adjuster (dossier KB, KB-3; 14125 claim 6).
--
-- Mop: 35053 Candy Cane, 35054 Chip Endale, 35120 FBoK Bank Teller and 37602 Claims Adjuster have creature_text but no AI, so
-- nobody speaks on 26711 / 26712 Off to the Bank, on 14113 / 14153 Life of the Party, on the bank hand-in or on 447's hand-in.
-- Candy's boss line is misspelt ("You are dresed Impress!"); the Adjuster's is a machine translation with no broadcast text.
-- Sourced: TDB 4.4.2 / 12.1.0 SmartAI: Candy 26712 taken -> say 0, 14113 taken -> say 1 + line 2 to the player, gossip hello
-- random emote; Chip 26711 taken -> say 0, 14153 taken -> say 1, 14110 finished -> emote 4, gossip hello random emote; Teller
-- 26711 / 26712 finished -> say 0 (BroadcastText 49024, "$n is here. $G He's : She's; gonna be the next Trade $G Prince :
-- Princess;!"), OOC 15-60 s say 1 ("Next!"); Claims Adjuster 14125 finished -> yell 0 (BroadcastText 37203 "Another faulty
-- electrical-gas-flammable bed-fireworks accident?!", wiki 447), gossip hello random emote. BroadcastText 35444 "You're dressed
-- to impress!..." (wiki Life of the Party and both TDBs: boss emote, type 41).
-- Ours: Chip also gives the female player the "dressed to impress" line (TDB: Candy only); both copies personal (TextRange 5,
-- the accepting player only, as Megs' boss emotes); the teller's two looted-bank copies
-- (posed dead, 29266) do not call "Next!". The party Ensemble itself comes from spell_area (2026_12_11_16), not from Candy.
-- Note for K-C2 (KB-5, teller withdrawal): rows 0-2 of 35120 are these; use ids 3 and up and do not delete by entry.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (35053,35054,35120,37602) AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (35053,35054,37602) AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=35120 AND `source_type`=0 AND `id` IN (0,1,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35053,0,0,0,19,0,100,0,26712,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Candy Cane - On Quest 26712 Accepted - Say Line 0'),
(35053,0,1,2,19,0,100,0,14113,0,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Candy Cane - On Quest 14113 Accepted - Say Line 1'),
(35053,0,2,0,61,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Candy Cane - Linked - Boss Emote Line 2 (dressed to impress, personal)'),
(35053,0,3,0,64,0,100,0,0,0,0,0,0,10,1,3,5,6,0,0,1,0,0,0,0,0,0,0,0,'Candy Cane - On Gossip Hello - Play Random Emote (1, 3, 5, 6)'),
(35054,0,0,0,19,0,100,0,26711,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Chip Endale - On Quest 26711 Accepted - Say Line 0'),
(35054,0,1,2,19,0,100,0,14153,0,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Chip Endale - On Quest 14153 Accepted - Line 1'),
(35054,0,2,0,61,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Chip Endale - Linked - Boss Emote Line 2 (dressed to impress, personal)'),
(35054,0,3,0,64,0,100,0,0,0,0,0,0,10,1,3,5,6,0,0,1,0,0,0,0,0,0,0,0,'Chip Endale - On Gossip Hello - Play Random Emote (1, 3, 5, 6)'),
(35054,0,4,0,20,0,100,0,14110,0,0,0,0,5,4,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Chip Endale - On Quest 14110 Rewarded - Play Emote 4'),
(35120,0,0,0,20,0,100,0,26712,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'FBoK Bank Teller - On Quest 26712 Rewarded - Say Line 0'),
(35120,0,1,0,20,0,100,0,26711,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'FBoK Bank Teller - On Quest 26711 Rewarded - Say Line 0'),
(35120,0,2,0,1,0,100,0,15000,60000,15000,60000,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'FBoK Bank Teller - Out of Combat - Say Line 1 (Next!)'),
(37602,0,0,0,20,0,100,0,14125,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Claims Adjuster - On Quest 14125 Rewarded - Yell Line 0'),
(37602,0,1,0,64,0,100,0,0,0,0,0,0,10,1,3,5,6,0,0,1,0,0,0,0,0,0,0,0,'Claims Adjuster - On Gossip Hello - Play Random Emote (1, 3, 5, 6)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=35120 AND `SourceGroup`=3 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,3,35120,0,0,1,1,29266,0,0,1,0,0,'','FBoK Bank Teller: a teller posed dead in the looted bank does not call Next!');
DELETE FROM `creature_text` WHERE `CreatureID`=35054 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(35054,2,0,'You''re dressed to impress! Use your new powers below to make your party guests happy!',41,0,100,0,0,0,0,35444,5,'Chip Endale - Life of the Party (female) boss emote (ours: TDB has it on Candy only)');
UPDATE `creature_text` SET `Type`=41, `TextRange`=5, `Text`='You''re dressed to impress! Use your new powers below to make your party guests happy!' WHERE `CreatureID`=35053 AND `GroupID`=2 AND `ID`=0;
UPDATE `creature_text` SET `Text`='You people cool your heels! $n is here. $G He''s : She''s; gonna be the next Trade $G Prince : Princess;!' WHERE `CreatureID`=35120 AND `GroupID`=0 AND `ID`=0;
UPDATE `creature_text` SET `Text`='Another faulty electrical-gas-flammable bed-fireworks accident?!', `BroadcastTextId`=37203, `Type`=14 WHERE `CreatureID`=37602 AND `GroupID`=0 AND `ID`=0;

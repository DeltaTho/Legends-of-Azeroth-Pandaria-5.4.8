-- Kezan: Waltz Right In (14123) - Trade Prince Gallywix yells around his villa and takes a disguised player for one of his
-- mooks (dossier KB, 14123 claims 6-7; plan K-Q "build them").
--
-- Mop: the villa Gallywix (230064, 35222, phase 32) has no AI and no texts for these; his gossip menu 11346 has one text,
-- 15807 ("YOU! You think you can just waltz in here and take my spot?..."), whoever talks to him.
-- Sourced: wiki Waltz Right In ("Gallywix, at random": six yells; "Talking to Gallywix while disguised as a mook": "Yeah?
-- Whatdya want, ya mook? Be on the lookout for that no-good <name>! Now get back to work!"); BroadcastText 35914-35919 (the
-- yells) and 49047 (the mook greeting). Neither TDB has rows for them.
-- Ours: the timing (first yell 10-20 s after a player comes near, then every 30-60 s, out of combat), the yells on the villa
-- spawn only (per-guid script; 35222 has five spawns, which now run SmartAI with no entry rows - no behaviour change for them),
-- and the greeting through npc_text 3150000 (guid-range id of this cycle) shown while the player wears Hobart's Cap 67435
-- (only cast in the villa area 4768), with 15807 kept for everyone else.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=35222 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=-230064 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-230064,0,0,0,1,0,100,0,10000,20000,30000,60000,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Trade Prince Gallywix (villa) - Out of Combat - Yell Line 1');
DELETE FROM `creature_text` WHERE `CreatureID`=35222 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(35222,1,0,'You mooks be on the lookout for any looters. Treat them with extreme prejudice!',14,0,100,0,0,0,0,35914,0,'Trade Prince Gallywix - villa, 14123 (wiki Waltz Right In)'),
(35222,1,1,'I see great profit possibility on the horizon. All of Bilgewater Port''s assets are about to flow to me.',14,0,100,0,0,0,0,35915,0,'Trade Prince Gallywix - villa, 14123 (wiki Waltz Right In)'),
(35222,1,2,'It doesn''t matter that Mount Kajaro has blown. All that matters is that I stay on top!',14,0,100,0,0,0,0,35916,0,'Trade Prince Gallywix - villa, 14123 (wiki Waltz Right In)'),
(35222,1,3,'You brutes make sure that my number one executive doesn''t get anywhere near the villa.',14,0,100,0,0,0,0,35917,0,'Trade Prince Gallywix - villa, 14123 (wiki Waltz Right In)'),
(35222,1,4,'Ready my yacht! We ride with the tide and only the most wealthy and fit will be welcome to come with us!',14,0,100,0,0,0,0,35918,0,'Trade Prince Gallywix - villa, 14123 (wiki Waltz Right In)'),
(35222,1,5,'We shall sail for distant Azshara. There, I will forge a new trade empire. One that will crush the Steamwheedle Cartel! And I shall carve my likeness upon that distant land''s mountains. All will pay tribute to me!',14,0,100,0,0,0,0,35919,0,'Trade Prince Gallywix - villa, 14123 (wiki Waltz Right In)');

-- the mook greeting
DELETE FROM `npc_text` WHERE `ID`=3150000;
INSERT INTO `npc_text` (`ID`,`text0_0`,`text0_1`,`BroadcastTextID0`,`lang0`,`Probability0`) VALUES
(3150000,'Yeah? Whadya want, ya mook? Be on the lookout for that no-good $n!$B$BNow get back to work!','',49047,0,1);
DELETE FROM `gossip_menu` WHERE `MenuID`=11346 AND `TextID`=3150000;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`,`VerifiedBuild`) VALUES (11346,3150000,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=11346 AND `SourceEntry` IN (15807,3150000);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,11346,15807,0,0,1,0,67435,0,0,1,0,0,'','Trade Prince Gallywix: his own text unless the player wears Hobart''s Cap'),
(14,11346,3150000,0,0,1,0,67435,0,0,0,0,0,'','Trade Prince Gallywix: takes a player in Hobart''s Cap for a mook (wiki Waltz Right In)');

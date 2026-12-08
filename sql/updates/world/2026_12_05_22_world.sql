-- Stranglethorn Vale (Cape), 26817 Perfectly Pure: Dask mixes the water and talks on the turn-in
-- (internal notes E2.md F4; plan S2: 44099 SAI id 0, actionlist 4409900, text groups 0-4; S6 takes ids from 1
-- and groups from 5 if it ever needs Dask).
-- Sourced: his five lines, quoted in 2012-06-26 [+3] (broadcast texts 44431-44435, in that order, ending "...150,000 years old?
-- What!? I'm going to need to run another test."; the text column follows broadcast 44435 word for word).
-- Ours: 3 s between lines (no source gives the pace); said to everyone around (no TextRange source); no emote.
-- Walk: reward -> list starts; a second player's turn-in restarts the list; the list pauses while Dask fights (out-of-combat timer).

DELETE FROM `creature_text` WHERE `CreatureID`=44099 AND `GroupID` BETWEEN 0 AND 4;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(44099,0,0,'We just mix these two together...',12,0,100,0,0,0,0,44431,0,'Dask - Perfectly Pure reward 1'),
(44099,1,0,'...give a little swirl...',12,0,100,0,0,0,0,44432,0,'Dask - Perfectly Pure reward 2'),
(44099,2,0,'...alchemy, alchemy, alchemy...',12,0,100,0,0,0,0,44433,0,'Dask - Perfectly Pure reward 3'),
(44099,3,0,'...and, we put the potion on the sample...',12,0,100,0,0,0,0,44434,0,'Dask - Perfectly Pure reward 4'),
(44099,4,0,'There we go.  The substance that you have brought me is approximately... 150,000 years old?  What!?  I''m going to need to run another test.',12,0,100,0,0,0,0,44435,0,'Dask - Perfectly Pure reward 5');

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=44099 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE (`entryorguid`=44099 AND `source_type`=0 AND `id`=0) OR (`entryorguid`=4409900 AND `source_type`=9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44099,0,0,0,20,0,100,0,26817,0,0,0,0,80,4409900,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dask - On Quest ''Perfectly Pure'' Rewarded - Run Actionlist'),
(4409900,9,0,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dask - Actionlist - Say Line 0'),
(4409900,9,1,0,0,0,100,0,3000,3000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dask - Actionlist - Say Line 1'),
(4409900,9,2,0,0,0,100,0,3000,3000,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dask - Actionlist - Say Line 2'),
(4409900,9,3,0,0,0,100,0,3000,3000,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dask - Actionlist - Say Line 3'),
(4409900,9,4,0,0,0,100,0,3000,3000,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dask - Actionlist - Say Line 4');

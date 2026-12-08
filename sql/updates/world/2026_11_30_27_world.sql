-- Ashenvale (Horde) S3: Freedom to Ruul 6482 (dossier C 6482). Sourced: aura 20514 and PvPFlags 1 (both TDBs), farewell BT 8265,
-- three cages in both TDBs on one spot (one is enough: the script opens the nearest).
-- Freedom to Ruul 6482: Ruul in bear form in the cage (template addon aura 20514, PvPFlags 1, both TDBs); his spawn's
-- empty addon row replaces the template addon whole, so it goes.
DELETE FROM `creature_addon` WHERE `guid`=240912;
UPDATE `creature_template_addon` SET `auras`='20514',`PvPFlags`=1 WHERE `entry`=12818;
-- the 4 SmartAI rows of 12818 never run (ScriptName wins, CreatureAISelector.cpp:39-41) and would complete 6482 on accept if they did
DELETE FROM `smart_scripts` WHERE `entryorguid`=12818 AND `source_type`=0;
UPDATE `creature_template` SET `AIName`='' WHERE `entry`=12818;
-- his farewell (broadcast 8265, both TDBs); the C++ must say it (event brief)
DELETE FROM `creature_text` WHERE `CreatureID`=12818;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(12818,0,0,'Thank you for freeing me.  Speak with my sister in Splintertree.  I... I must find a place to rest...',12,0,100,0,10000,0,0,8265,0,'Ruul Snowhoof - end of escort');
-- two cages stacked on one spot and the script opens only the nearest: keep 170091 (TDB orientation, 300 s)
DELETE FROM `gameobject` WHERE `guid`=6157 AND `id`=178147;

-- Northern Stranglethorn (Horde): The Universal Key (26400) - a Venture Co. Shredder's blade opens the Mosh'Ogg Bounty.
--
-- Sourced: the objective text offers two ways to open the bounty, the saw-blade teeth at the Venture mine (spellclick 80277 on
-- 43003, works) or "fighting a Venture Co. Shredder" (2010-11-29; 2013-04-14 [+1]); "You cannot be mounted while letting the
-- shredder attack you" (2010-12-04 [+3]) - the shredder's blade does it. The whisper is broadcast 42897 "The blade cuts into the
-- Mosh'Ogg Bounty, forcing it open!" (the sawblade's line).
-- Ours (no TDB scripts it): when a Venture Co. Shredder 4260 damages a player who has The Universal Key incomplete and the
-- unopened bounty 58205 in the bags, that player casts 80277 (Create Opened Mosh'Ogg Bounty) and gets the line as a boss whisper;
-- 5 s cooldown per shredder. Keyed on 26400 so a The Mosh'Ogg Bounty holder's bounty is not opened (a retail trap in comments).
-- The draft's trigger was the shredder taking damage; the shredder dealing it fits "letting the shredder attack you".
DELETE FROM `smart_scripts` WHERE `entryorguid`=4260 AND `source_type`=0 AND `id` IN (1,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4260,0,1,2,33,0,100,0,1,1000000,5000,5000,0,85,80277,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Venture Co. Shredder - On Damaged Target - Victim casts The Universal Key: Create Opened Mosh''Ogg Bounty'),
(4260,0,2,0,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Venture Co. Shredder - Linked - Whisper Line 0 to the victim');
DELETE FROM `creature_text` WHERE `CreatureID`=4260 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(4260,0,0,'The blade cuts into the Mosh''Ogg Bounty, forcing it open!',42,0,100,0,0,0,0,42897,0,'Venture Co. Shredder - The Universal Key');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry`=4260 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,4260,0,0,9,0,26400,0,0,0,0,0,'','Venture Co. Shredder: only for a player on The Universal Key'),
(22,2,4260,0,0,2,0,58205,1,0,0,0,0,'','Venture Co. Shredder: only while the Mosh''Ogg Bounty is in the bags');
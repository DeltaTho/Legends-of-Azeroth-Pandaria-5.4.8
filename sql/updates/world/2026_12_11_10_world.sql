-- Kezan: Good Help is Hard to Find (14069) - the Defiant Trolls dance, sleep, eat or sit instead of all lying stunned, and the
-- belt says its battery is depleted once the quest is done (dossier KA, F-15 / 14069 #8, KA-15).
--
-- Mop: template addon 34830 carries 62248 "Sleeping Sleep" (MOD_STUN) and emote state 412 (exclaim) on all 28 trolls, and the
-- random actionlists 3483001-3483004 only play one-shot emotes (exclaim, sleep, dance, none): every troll lies asleep. After
-- the 8th troll the spellclick is simply refused.
-- Sourced: TDB 4.4.2 / 12.1.0: template aura 45111 (Enrage, the red trolls of Wowhead 2010-12-07 [+16]) only; actionlists
-- 3483001 emote state 10 (dance), 3483002 cast 62248 (sleep), 3483003 emote state 7 (eat), 3483004 emote state 455 (sit) -
-- Wowhead 2012-02-25 [+1] "dancing trolls and sleeping ones". Wowhead 2012-03-05 [+1]: more clicks after the 8th give "The
-- Goblin All-In-1-Der Belt's battery is depleted." (BroadcastText 35504).
-- Ours: mop's actionlists keep their numbers (the TDB order is dance/sleep/eat/sit; here eat/sleep/dance/sit - the pick is
-- random either way); the shock clears the emote state (state 0) instead of playing emote 0; the battery line is a boss
-- whisper from the clicked troll to the clicker, through a spellclick allowed again while 14069 is complete (its shock row
-- keeps the quest-in-progress check, so a done player's click neither credits nor sends the troll away).
-- Walk K1-W1: template unit_flags carried UNIT_FLAG_STUNNED (0x40000, TDB 12.1.0 only), and Spell::CheckCasterAuras fails every
-- non-triggered cast of a stunned unit, so 3483002's sleep (and the actionlists' Enrage) never landed. Dropped as TDB 4.4.2
-- has it (unit_flags 256 + mop's 32768): 12.1.0's flag is the MOD_STUN of the sniffed sleeping trolls (62248) saved as a
-- template flag, and with it the TDB's own sleep cast would fail the same way. Sleepers still get the stun from 62248.
UPDATE `creature_template_addon` SET `auras`='45111', `emote`=0 WHERE `entry`=34830;
UPDATE `creature_template` SET `unit_flags`=`unit_flags`&~0x40000 WHERE `entry`=34830;
UPDATE `smart_scripts` SET `action_type`=17, `action_param1`=7, `action_param2`=0 WHERE `entryorguid`=3483001 AND `source_type`=9 AND `id`=1;
UPDATE `smart_scripts` SET `action_type`=11, `action_param1`=62248, `action_param2`=0 WHERE `entryorguid`=3483002 AND `source_type`=9 AND `id`=1;
UPDATE `smart_scripts` SET `action_type`=17, `action_param1`=10, `action_param2`=0 WHERE `entryorguid`=3483003 AND `source_type`=9 AND `id`=1;
UPDATE `smart_scripts` SET `action_type`=17, `action_param1`=455, `action_param2`=0 WHERE `entryorguid`=3483004 AND `source_type`=9 AND `id`=1;
UPDATE `smart_scripts` SET `action_type`=17, `action_param1`=0 WHERE `entryorguid`=34830 AND `source_type`=0 AND `id`=2;

-- battery depleted
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=34830 AND `SourceEntry`=66306 AND `ElseGroup`=8;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,34830,66306,0,8,28,0,14069,0,0,0,0,0,'','Defiant Troll: spellclick also while Good Help is Hard to Find is complete (battery depleted line)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=34830 AND `SourceId`=0 AND `SourceGroup` IN (2,8);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,34830,0,0,9,0,14069,0,0,0,0,0,'','Defiant Troll: the shock works on a player with Good Help is Hard to Find in progress'),
(22,8,34830,0,0,28,0,14069,0,0,0,0,0,'','Defiant Troll: battery line for a player whose Good Help is Hard to Find is complete');
DELETE FROM `smart_scripts` WHERE `entryorguid`=34830 AND `source_type`=0 AND `id`=7;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34830,0,7,0,8,0,100,0,66306,0,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Defiant Troll - On Spellhit (Belt Shocker) by a player whose 14069 is complete - Boss Whisper Line 1 (battery depleted)');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=34830 AND `ScriptName`='';
DELETE FROM `creature_text` WHERE `CreatureID`=34830 AND `GroupID`=1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(34830,1,0,'The Goblin All-In-1der Belt''s battery is depleted.',42,0,100,0,0,0,0,35504,0,'Defiant Troll - 14069 complete, belt clicked (Wowhead 2012-03-05)');

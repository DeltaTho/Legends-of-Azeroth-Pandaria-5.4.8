-- Ashenvale, Tweedle's Tiny Package (13974): Flooz tests the powder after the turn-in. Sourced: wiki Notes "Let's put this
-- stuff to the test...", "Just a pinch...", (explosion), "Wahoo!!"; broadcast texts 34830 / 34831 / 34836; spell 65706 Flooz
-- Impact (dummy on self + knock back 55/55 within 15 yd). Neither TDB has text or AI for Flooz.
-- Ours: the timings (3 s, 2.5 s, 1.5 s), 65706 as the "(explosion)", the knock back limited to players (not the Silverwind
-- soldiers). A second hand-in during the list restarts it.
-- Also: the helper RewardSpell 65688 Flooz Interrupt (a dummy) showed on the quest screen as a reward spell; in
-- RewardDisplaySpell it is still cast at reward (Player.cpp 16902-16905) and not shown (lessons, EPL 2026-11-14).
DELETE FROM `creature_text` WHERE `CreatureID`=34569;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(34569,0,0,'Let''s put this stuff to the test...',12,0,100,0,0,0,0,34830,0,'Flooz - Tweedle''s Tiny Package rewarded 1'),
(34569,1,0,'Just a pinch...',12,0,100,0,0,0,0,34831,0,'Flooz - Tweedle''s Tiny Package rewarded 2'),
(34569,2,0,'Wahoo!!',12,0,100,0,0,0,0,34836,0,'Flooz - Tweedle''s Tiny Package rewarded 3');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=34569;
DELETE FROM `smart_scripts` WHERE (`entryorguid`=34569 AND `source_type`=0) OR (`entryorguid`=3456900 AND `source_type`=9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34569,0,0,0,20,0,100,0,13974,0,0,0,0,80,3456900,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Flooz - On Quest Tweedle''s Tiny Package Rewarded - Run Script'),
(3456900,9,0,0,0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Flooz - Script - Say Line 0'),
(3456900,9,1,0,0,0,100,0,3000,3000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Flooz - Script - Say Line 1'),
(3456900,9,2,0,0,0,100,0,2500,2500,0,0,0,11,65706,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Flooz - Script - Cast Flooz Impact'),
(3456900,9,3,0,0,0,100,0,1500,1500,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Flooz - Script - Say Line 2');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=65706;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,2,65706,0,0,31,0,4,0,0,0,0,0,'','Flooz Impact - knock back players only');

UPDATE `quest_template` SET `RewardDisplaySpell`=65688, `RewardSpell`=0 WHERE `ID`=13974;

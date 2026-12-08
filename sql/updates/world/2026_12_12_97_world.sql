-- Lost Isles, 25207 Good-bye, Sweet Oil: pressing the Big Red Button sets the KTC oil platform off (dossier L6 E7; plan LI-C3).
--
-- Sourced: DBC 73888 "Good-bye, Sweet Oil: Summon Explosion Controller Bunny" (SUMMON 39383 at the caster, 10 s, + KILL_CREDIT
-- 39393 - the objective the button already credits) and 73904 / 73890 / 73891 "Explosions 01-03" (orphans until now);
-- comment 2011-01-20 [+2] ("explosion ... a lot of things caught on fire"); the fires are LI-Q2's (L6 F3).
-- Ours: the trigger (the button's SAI has the player cast 73888 while 25207 is in his log), the controller's timing
-- (npc_lovolc_sweet_oil_explosion_controller: six blasts over ~8 s) and the spots (the 14 gigantic bunnies 39375 on the
-- platform, one at random per blast: spell_lovolc_sweet_oil_explosion). The camera shake 73905 (TARGET_UNIT_MASTER of an
-- unowned summon) is not built.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 205061 AND `source_type` = 1 AND `id` = 1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(205061, 1, 1, 0, 64, 0, 100, 0, 2, 0, 0, 0, 0, 85, 73888, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Big Red Button - On Use - Invoker Cast Summon Explosion Controller Bunny');
UPDATE `gameobject_template` SET `AIName` = 'SmartGameObjectAI' WHERE `entry` = 205061;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 2 AND `SourceEntry` = 205061 AND `SourceId` = 1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 2, 205061, 1, 0, 47, 0, 25207, 10, 0, 0, 0, 0, '', 'Big Red Button - explosions only while Good-bye, Sweet Oil is in the log');
UPDATE `creature_template` SET `ScriptName` = 'npc_lovolc_sweet_oil_explosion_controller' WHERE `entry` = 39383;
DELETE FROM `spell_script_names` WHERE `spell_id` IN (73904, 73890, 73891);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(73904, 'spell_lovolc_sweet_oil_explosion'),
(73890, 'spell_lovolc_sweet_oil_explosion'),
(73891, 'spell_lovolc_sweet_oil_explosion');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (73904, 73890, 73891);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 73904, 0, 0, 31, 0, 3, 39375, 0, 0, 0, 0, '', 'Good-bye, Sweet Oil: Explosions 01 - at a gigantic bunny on the KTC oil platform'),
(13, 1, 73890, 0, 0, 31, 0, 3, 39375, 0, 0, 0, 0, '', 'Good-bye, Sweet Oil: Explosions 02 - at a gigantic bunny on the KTC oil platform'),
(13, 1, 73891, 0, 0, 31, 0, 3, 39375, 0, 0, 0, 0, '', 'Good-bye, Sweet Oil: Explosions 03 - at a gigantic bunny on the KTC oil platform');

-- Stonetalon Mountains (Horde), 26067 Jin'Zil's Blessing: Krom'gar Marauder lines (scope D draft, S1)
-- Sourced: broadcast texts 41867-41872 sit between the kobold whip lines and the kobold army yell; comment 2011-11-13 [+3]:
-- 'Krom'gar Marauder says: Death to the Alliance!' then 'Death to the Grimtotem!'. Ours: which line goes with which moment
-- (41867-41869 when empowered, 41870-41872 on aggro at 10%); neither TDB has texts or SmartAI for 41360.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 41360 AND `AIName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 41360 AND `source_type` = 0 AND `id` IN (1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(41360, 0, 1, 0, 8, 0, 100, 0, 78337, 0, 60000, 60000, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Krom''gar Marauder - On SpellHit Voodoo Power - Say Line 0'),
(41360, 0, 2, 0, 4, 0, 10, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Krom''gar Marauder - On Aggro - Say Line 1 (10%)');
DELETE FROM `creature_text` WHERE `CreatureID` = 41360;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(41360, 0, 0, 'Such power! I AM INVINCIBLE!', 12, 1, 100, 0, 0, 0, 0, 41867, 0, 'Krom''gar Marauder - empowered'),
(41360, 0, 1, 'For the Horde!', 12, 1, 100, 0, 0, 0, 0, 41868, 0, 'Krom''gar Marauder - empowered'),
(41360, 0, 2, 'ALL WILL PERISH!', 12, 1, 100, 0, 0, 0, 0, 41869, 0, 'Krom''gar Marauder - empowered'),
(41360, 1, 0, 'Death to the Grimtotem!', 12, 1, 100, 0, 0, 0, 0, 41870, 0, 'Krom''gar Marauder - aggro'),
(41360, 1, 1, 'Death to the Alliance!', 12, 1, 100, 0, 0, 0, 0, 41871, 0, 'Krom''gar Marauder - aggro'),
(41360, 1, 2, 'Cower before the Horde!', 12, 1, 100, 0, 0, 0, 0, 41872, 0, 'Krom''gar Marauder - aggro');

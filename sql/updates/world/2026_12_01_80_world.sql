-- Stonetalon Mountains (Horde), 26068 Kobold Fury!: the army's yell line
-- 2026_12_01_32 makes one summoned Subdued Kobold 42026 yell line 0, but its creature_text row was lost when that file was
-- reworked in fix round 1, so the SmartAI row was skipped at load ("non-existent Text id 0").
-- Sourced: 'KILL PINK SKINS! KILL! KILL!' (wiki notes on 26068; broadcast_text 41873, LanguageID 0 = Universal).
DELETE FROM `creature_text` WHERE `CreatureID` = 42026;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(42026, 0, 0, 'KILL PINK SKINS! KILL! KILL!', 14, 0, 100, 0, 0, 0, 0, 41873, 0, 'Subdued Kobold - Kobold Fury! army');

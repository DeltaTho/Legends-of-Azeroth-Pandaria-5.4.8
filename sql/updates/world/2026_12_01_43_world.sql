-- Stonetalon Mountains (Horde), S4 / E-3: 26082 To Battlescar! - the Krom'gar Demolisher.
-- Zone: stonetalon-mountains
-- Sourced: "take a Krom'gar Demolisher" at the foot of the lift (quest text, comment 2010-11-28); the parked 35163 carry the
-- vehicle cursor; 78374 Summon Krom'gar Demolisher summons 42055 (vehicle 859) in front of the caster; broadcast 41910 is the
-- leave-the-valley warning; both TDBs park 35163 idle (MovementType 0) and give 42055 faction 29.
-- Ours: the spellclick row and its condition (no TDB has one), the bar (78371 Hurl Boulder, 78372 Ram: the demolisher spells
-- beside 78374; dossier W-2), the warning as a boss whisper to the driver, the script.

-- Parked demolishers: right-click summons the player's own while 26082 is in progress; they stand still (mop: wander 3)
UPDATE `creature_template` SET `npcflag` = 16777216 WHERE `entry` = 35163;   -- was 0
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `id` = 35163;

DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 35163 AND `spell_id` = 78374;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(35163, 78374, 3, 0);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 35163 AND `SourceEntry` = 78374;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 35163, 78374, 0, 0, 9, 0, 26082, 0, 0, 0, 0, 0, '', 'Krom''gar Demolisher (parked) - 78374 only with 26082 To Battlescar! in progress');

-- The driven demolisher: its bar, faction 29 (both TDBs; the summon takes the driver's faction anyway), the script
UPDATE `creature_template` SET `spell1` = 78371, `spell2` = 78372, `faction` = 29, `ScriptName` = 'npc_stonetalon_kromgar_demolisher' WHERE `entry` = 42055;

DELETE FROM `creature_text` WHERE `CreatureID` = 42055;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(42055, 0, 0, 'You will be removed from the Krom''gar Demolisher if you do not return to Battlescar Valley.', 42, 0, 100, 0, 0, 0, 0, 41910, 0, 'Krom''gar Demolisher - to the driver on leaving Battlescar Valley');

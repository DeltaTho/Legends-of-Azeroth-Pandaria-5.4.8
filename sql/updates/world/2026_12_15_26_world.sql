-- Azshara, quest 14296 Watch Your Step: the climb of the Arcane Pinnacle works. Ships with zone_azshara_b2.cpp.
-- Sourced: six Energy Conduits (both TDBs; quest text "6 pedestals"); the pads throw you to the next ledge and you land
--          facing the right way (broadcast 50229, Wowhead 2011-03-08, 2012-10-02); orbs fall where you stand and one that
--          catches you hurls you into the sea without fall damage (50230, 2010-11-23 / 24, 2010-12-16): chain 68603 ->
--          68612 -> 68606 -> 68601 (Arcane Detonation 36295, 60 s) -> 67921 / 67926 -> 68602 in the DBC; the quest completes
--          on landing at the top with 6 stacks of Energized (50232, 2011-07-28): 68681 -> 68650; Zoey's and Xylem's lines
--          (wiki; broadcast 36375 / 36376); the instruction lines 50228-50232 (wiki "a series of warnings").
-- Ours:    the landing point of each pad (zone_azshara_b2.cpp, from the pads' own order and the terrain: short of the
--          ledge's conduit, the next pad beyond it); a pad throws on its second catch, a second after the first; an
--          Arcane Detonation that caught nobody is gone after 4.5 s; the summit bunny pulses once a second; the instructions are whispered by the
--          Image at the foot when the quest is taken, one line every 6 s; the two congratulations are heard by the
--          climber only; the trigger bunnies no longer wander (they were spawned with a 3 yd random walk).

-- 1. The three missing Energy Conduits, at the spots of both TDBs (12.1 guids in the comments).
DELETE FROM `gameobject` WHERE `guid` IN (4101900,4101901,4101902);
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(4101900,195365,1,16,4801,1,1,4974.07,-6470.35,133.652,1.36136,0,0,0.629322,0.777145,300,255,1),  -- TDB 210094
(4101901,195365,1,16,4801,1,1,4951.17,-6547.52,37.4788,0.383971,0,0,0.190808,0.981627,300,255,1), -- TDB 210095
(4101902,195365,1,16,4801,1,1,4993.52,-6433.77,83.0947,2.18166,0,0,0.88701,0.461749,300,255,1);   -- TDB 210120

-- 2. Implicit targets. All four spells take "entries" in an area, which without a condition is every unit in reach:
--    the detonation targetting (35171, 30 yd), the orb's pulse (10 yd) and detonation (8 yd, all three effects) and the
--    summit credit (36408, 20 yd) take players only.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (68612,68681,67926,68602);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,68612,0,0,31,0,4,0,0,0,'Arcane Detonation Targetting - players'),
(13,1,68681,0,0,31,0,4,0,0,0,'Arcane Puzzle Credit Forcecast - players'),
(13,1,67926,0,0,31,0,4,0,0,0,'Arcane Detection Pulse - players'),
(13,7,68602,0,0,31,0,4,0,0,0,'Arcane Detonation - players');

-- 3. Scripts.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (66860,68583,68612,67926,68602,68681) AND `ScriptName` IN ('spell_azshara_arcane_detection_pulse','spell_azshara_arcane_detonation','spell_azshara_arcane_detonation_targetting','spell_azshara_arcane_puzzle_credit_forcecast','spell_azshara_energy_jump');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(66860,'spell_azshara_energy_jump'),
(68583,'spell_azshara_energy_jump'),
(68612,'spell_azshara_arcane_detonation_targetting'),
(67926,'spell_azshara_arcane_detection_pulse'),
(68602,'spell_azshara_arcane_detonation'),
(68681,'spell_azshara_arcane_puzzle_credit_forcecast');
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_arcane_detonation' WHERE `entry` = 36295;
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_arcane_credit_bunny' WHERE `entry` = 36408;
UPDATE `quest_template_addon` SET `ScriptName` = 'quest_azshara_watch_your_step' WHERE `ID` = 14296;

-- 4. The Arcane Detonation Bunnies (9) and Arcane Credit Bunnies (4) stand still.
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `id` IN (35171,36408) AND `map` = 1 AND `areaId` = 4801;

-- 5. Texts. The Image at the foot (36334): the five instruction lines as boss whispers. Zoey (36365) and the Image at
--    the summit (36361): one line each, to the climber alone (TextRange 5).
DELETE FROM `creature_text` WHERE (`CreatureID` = 36334 AND `GroupID` BETWEEN 0 AND 4) OR (`CreatureID` IN (36361,36365) AND `GroupID` = 0);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 36334, `ID` - 50228, 0, `Text`, 42, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Image of Archmage Xylem - Watch Your Step instructions'
FROM `broadcast_text` WHERE `ID` BETWEEN 50228 AND 50232;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 36365, 0, 0, `Text1`, 12, 0, 100, 0, 0, 0, 0, `ID`, 5, 'Zoey Wizzlespark - Watch Your Step complete' FROM `broadcast_text` WHERE `ID` = 36375;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 36361, 0, 0, `Text`, 12, 0, 100, 0, 0, 0, 0, `ID`, 5, 'Image of Archmage Xylem - Watch Your Step complete' FROM `broadcast_text` WHERE `ID` = 36376;

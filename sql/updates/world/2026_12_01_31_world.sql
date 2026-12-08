-- Stonetalon Mountains (Horde), 26066 Reinforcements...
-- Sourced: a whipped Boulderslide kobold either turns on the player (wiki: 'Whip make me angry!' etc.) or submits and joins you
-- ('Subdued Kobold' says 'Please no whip me! Me help Horde!'; comments 2010-12-02 [+22] 'the kobolds will tank for you',
-- 2014-08-26 'if you already have your 6 reinforcements no more kobolds will join you'). DBC: 78327 Whipped! summons 42024
-- (SummonProperties 2930: ally, caster's faction) for 3 min and stacks 78334 on the caster (max 6).
-- Ours: the summon is cast by the whipping player on the kobold (SmartAI invoker cast, triggered), the kobold despawns and
-- respawns normally (300 s); the summon (TempSummon owned by the player, with his faction: EffectSummonType ally branch) says
-- one of the four sourced lines, follows and fights for 3 min (spell duration), Ground Spike borrowed from 42026; no more
-- reactions once the quest is complete (event condition instead of the 78334 stack counter, which still lands as a harmless
-- 3-min dummy debuff, up to 6 stacks); once the six are subdued a whipped kobold only gets angry (the 2014 comment: no more join).
-- The followers take one of four spots behind the player (2-4 yd, angle 2-4 rad), so six do not stand in one place. They carry
-- UNIT_FLAG_PVP_ATTACKABLE (template unit_flags 8), so the PvP rules of Unit::IsValidAttackTarget apply through their owner:
-- they fight an Alliance player only when he is PvP-flagged, as a pet would (precedent: the mobilized Andorhal troopers).
-- They stay the whole 3 min (78327's duration, DBC); no source says they leave earlier.
-- Replaces LoA's conversion of the world spawn (faction 35, passive, follow to Devo), which left kobolds stranded for good.

DELETE FROM `smart_scripts` WHERE `entryorguid` = 1191502 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(1191502, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 33, 42024, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Boulderslide Rock Keeper - On Script - Quest Credit Boulderslide Kobold subdued'),
(1191502, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 85, 78327, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Boulderslide Rock Keeper - On Script - Invoker Cast Whipped! (summon Subdued Kobold) on Self'),
(1191502, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Boulderslide Rock Keeper - On Script - Despawn (replaced by the Subdued Kobold)');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 1191702 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(1191702, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 33, 42024, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Boulderslide Geomancer - On Script - Quest Credit Boulderslide Kobold subdued'),
(1191702, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 85, 78327, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Boulderslide Geomancer - On Script - Invoker Cast Whipped! (summon Subdued Kobold) on Self'),
(1191702, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Boulderslide Geomancer - On Script - Despawn (replaced by the Subdued Kobold)');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 1191802 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(1191802, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 33, 42024, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Boulderslide Stonepounder - On Script - Quest Credit Boulderslide Kobold subdued'),
(1191802, 9, 1, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 85, 78327, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Boulderslide Stonepounder - On Script - Invoker Cast Whipped! (summon Subdued Kobold) on Self'),
(1191802, 9, 2, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Boulderslide Stonepounder - On Script - Despawn (replaced by the Subdued Kobold)');

-- Whipping does nothing more once the six are subdued (or without the quest)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` IN (11915, 11917, 11918) AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 11915, 0, 0, 47, 0, 26066, 8, 0, 0, 0, 0, '', 'Boulderslide Rock Keeper - whip reaction only while Reinforcements... is incomplete'),
(22, 1, 11917, 0, 0, 47, 0, 26066, 8, 0, 0, 0, 0, '', 'Boulderslide Geomancer - whip reaction only while Reinforcements... is incomplete'),
(22, 1, 11918, 0, 0, 47, 0, 26066, 8, 0, 0, 0, 0, '', 'Boulderslide Stonepounder - whip reaction only while Reinforcements... is incomplete');

-- After the six (quest complete or rewarded): the whip only angers the kobold (action list -01, LoA's angry reaction; timer
-- type 2 so it runs in combat too)
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND ((`entryorguid` = 11915 AND `id` = 2) OR (`entryorguid` = 11917 AND `id` = 4) OR (`entryorguid` = 11918 AND `id` = 2));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(11915, 0, 2, 0, 8, 0, 100, 0, 78315, 0, 5000, 5000, 0, 80, 1191501, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Boulderslide Rock Keeper - On SpellHit Whip ''Em (Reinforcements done) - Run Script (angry)'),
(11917, 0, 4, 0, 8, 0, 100, 0, 78315, 0, 5000, 5000, 0, 80, 1191701, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Boulderslide Geomancer - On SpellHit Whip ''Em (Reinforcements done) - Run Script (angry)'),
(11918, 0, 2, 0, 8, 0, 100, 0, 78315, 0, 5000, 5000, 0, 80, 1191801, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Boulderslide Stonepounder - On SpellHit Whip ''Em (Reinforcements done) - Run Script (angry)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND ((`SourceGroup` = 3 AND `SourceEntry` IN (11915, 11918)) OR (`SourceGroup` = 5 AND `SourceEntry` = 11917)) AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 3, 11915, 0, 0, 47, 0, 26066, 66, 0, 0, 0, 0, '', 'Boulderslide Rock Keeper - angry only once Reinforcements... is complete or rewarded'),
(22, 5, 11917, 0, 0, 47, 0, 26066, 66, 0, 0, 0, 0, '', 'Boulderslide Geomancer - angry only once Reinforcements... is complete or rewarded'),
(22, 3, 11918, 0, 0, 47, 0, 26066, 66, 0, 0, 0, 0, '', 'Boulderslide Stonepounder - angry only once Reinforcements... is complete or rewarded');

-- Subdued Kobold 42024: level and faction as both TDBs (the summon takes the player's faction anyway), follows and fights
UPDATE `creature_template` SET `minlevel` = 27, `maxlevel` = 28, `faction` = 2265, `unit_flags` = 8, `AIName` = 'SmartAI' WHERE `entry` = 42024;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 42024 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42024, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Subdued Kobold - Just Summoned - Say Line 0 (to summoner)'),
(42024, 0, 1, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 87, 4202400, 4202401, 4202402, 4202403, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Subdued Kobold - Just Summoned - Run Random Script (follow the summoner at one of four spots)'),
(42024, 0, 2, 0, 0, 0, 100, 0, 2000, 4500, 12000, 20000, 0, 11, 81361, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Subdued Kobold - In Combat - Cast Ground Spike (as 42026)');
DELETE FROM `smart_scripts` WHERE `entryorguid` BETWEEN 4202400 AND 4202403 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4202400, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 29, 2, 3, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Subdued Kobold - On Script - Follow Summoner (2 yd, behind)'),
(4202401, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 29, 3, 2, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Subdued Kobold - On Script - Follow Summoner (3 yd, behind left)'),
(4202402, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 29, 3, 4, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Subdued Kobold - On Script - Follow Summoner (3 yd, behind right)'),
(4202403, 9, 0, 0, 0, 0, 100, 0, 0, 0, 0, 0, 0, 29, 4, 3, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Subdued Kobold - On Script - Follow Summoner (4 yd, behind)');
DELETE FROM `creature_text` WHERE `CreatureID` = 42024;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(42024, 0, 0, 'OK! OK! Me do what $r wants!', 12, 0, 100, 0, 0, 0, 0, 41857, 0, 'Subdued Kobold - subdued'),
(42024, 0, 1, 'Please no whip me! Me help Horde!', 12, 0, 100, 0, 0, 0, 0, 41858, 0, 'Subdued Kobold - subdued'),
(42024, 0, 2, 'Hurts! Stop!', 12, 0, 100, 0, 0, 0, 0, 41859, 0, 'Subdued Kobold - subdued'),
(42024, 0, 3, 'No more hurt! Me join you!', 12, 0, 100, 0, 0, 0, 0, 41860, 0, 'Subdued Kobold - subdued');

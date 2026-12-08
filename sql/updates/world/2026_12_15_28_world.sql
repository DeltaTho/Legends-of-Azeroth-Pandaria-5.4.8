-- Azshara, quest 24478 The Trial of Frost (and achievement 5546): orbs, Frostburn, frost runes and chilled ground work.
-- Ships with zone_azshara_b2.cpp (npc_azshara_eye_of_frost, npc_azshara_frost_burst_bunny and the spell scripts below).
-- Sourced: orbs give Essence of Ice when approached and each resets its minute, 20 complete the trial; three rotating
--          Frostburn effects cost a stack each hit; the frost runes fling you into the air; chilled ground slows
--          (broadcast texts 50222-50226; Wowhead 24478 2010-11-26, 2010-12-04, 2011-03-17, 2012-02-26); "nabbed all 20
--          under a minute" and "wait for it to respawn" (2012-09-15, 2010-12-09); spells 68189 (dummy value = the credit
--          68649), 66730 -> 66731 -> 69888, 66746 -> Frost Burst Bunny 35076 -> 66743, 66757, Beam Aura 01 / 02 / 03 (69032,
--          69033, 69036) in the DBC; the two sniffed beam circles.
-- Ours:    orb respawn 30 s and rune respawn 10 s (both were 300 s); the third beam's circle (a copy of the second, moved
--          to the Eye that had none, heights from the terrain); that each Frostburn cone follows its beam bunny, 7 degrees
--          ahead; the beam bunnies run their circles (the sniffed paths carry no speed; "they turn slightly faster than
--          you can run around them", Wowhead 24478 2010-07-08: at a run one turn takes 9.5 s, at the walk they had 30.5 s);
--          Frostburn spares pets and a player more than 4 yd off the ground ("use the rune traps to jump over them"); an
--          orb gives its stack to one player; the five instruction lines are whispered by the platform's Image to each
--          player once, one every 6 s; the Eyes no longer wander (they were spawned with a 3 yd random walk).

-- 1. Frost Burst Bunny 35076 is summoned by a rune (66746, 4 s): the three statics stand exactly on three runes.
DELETE FROM `creature_addon` WHERE `guid` IN (245449,245450,245451);
DELETE FROM `creature` WHERE `guid` IN (245449,245450,245451) AND `id` = 35076;

-- 2. Respawn of the two traps (both go away after one use and return after spawntimesecs).
UPDATE `gameobject` SET `spawntimesecs` = 30 WHERE `id` = 195651 AND `map` = 1 AND `areaId` = 5333;
UPDATE `gameobject` SET `spawntimesecs` = 10 WHERE `id` = 195345 AND `map` = 1 AND `areaId` = 5333;

-- 3. The Eyes of Frost stand still.
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `id` = 35064 AND `map` = 1 AND `areaId` = 5333;

-- 4. Beams. Bunny 245235's own addon row had no aura and so replaced the template's 69032 (Beam Aura 01); 245234 carries
--    69036 (03). The third Eye (311497) gets a bunny with 69033 (02) on a circle of its own.
UPDATE `creature_addon` SET `auras` = '69032' WHERE `guid` = 245235;
DELETE FROM `creature_addon` WHERE `guid` = 4101950;
DELETE FROM `creature` WHERE `guid` = 4101950;
DELETE FROM `waypoint_data` WHERE `id` = 4101950;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`modelid`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`) VALUES
(4101950,35065,1,16,5333,1,1,0,4633.99,-6758.94,215.34,0,300,0,2);
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_flag`,`action`,`action_chance`,`wpguid`) VALUES
(4101950,1,4633.99,-6758.94,215.34,0,0,1,0,100,0),
(4101950,2,4633.53,-6758.30,215.24,0,0,1,0,100,0),
(4101950,3,4629.39,-6754.15,215.20,0,0,1,0,100,0),
(4101950,4,4623.06,-6752.10,215.71,0,0,1,0,100,0),
(4101950,5,4616.91,-6754.44,215.26,0,0,1,0,100,0),
(4101950,6,4612.70,-6758.43,214.85,0,0,1,0,100,0),
(4101950,7,4610.77,-6764.64,215.12,0,0,1,0,100,0),
(4101950,8,4612.72,-6771.00,215.66,0,0,1,0,100,0),
(4101950,9,4616.86,-6774.96,215.49,0,0,1,0,100,0),
(4101950,10,4623.14,-6777.18,214.88,0,0,1,0,100,0),
(4101950,11,4629.37,-6775.16,214.65,0,0,1,0,100,0),
(4101950,12,4633.52,-6770.89,214.60,0,0,1,0,100,0),
(4101950,13,4635.58,-6764.83,215.73,0,0,1,0,100,0);
INSERT INTO `creature_addon` (`guid`,`path_id`,`auras`) VALUES (4101950,4101950,'69033');

-- 4b. Both sniffed circles repeat their first three points as 14-16, so the bunny stepped back 6.5 yd every lap.
DELETE FROM `waypoint_data` WHERE `id` IN (245234,245235) AND `point` > 13;

-- 4c. The beams run (move_flag 1: 8 yd/s on a 76 yd circle, one turn in 9.5 s).
UPDATE `waypoint_data` SET `move_flag` = 1 WHERE `id` IN (245234,245235,4101950);

-- 5. The beam dummies (nearby entry, 20 yd) aim at an Eye of Frost; Frost Burst flings players only.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (66764,69025,69026,66743);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,66764,0,0,31,0,3,35064,0,0,'Eye of Frost Beam Dummy 01 - Eye of Frost'),
(13,1,69025,0,0,31,0,3,35064,0,0,'Eye of Frost Beam Dummy 02 - Eye of Frost'),
(13,1,69026,0,0,31,0,3,35064,0,0,'Eye of Frost Beam Dummy 03 - Eye of Frost'),
(13,1,66743,0,0,31,0,4,0,0,0,'Frost Burst knockback - players');

-- 6. Scripts.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (68189,69888,68653,66764,69025,69026,66731) AND `ScriptName` IN ('spell_azshara_eye_of_frost_beam','spell_azshara_cancel_frost_credit','spell_azshara_trial_arrival','spell_azshara_trial_stack_credit','spell_azshara_essence_of_ice','spell_azshara_frostburn');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(68189,'spell_azshara_trial_stack_credit'),
(68189,'spell_azshara_essence_of_ice'),
(66731,'spell_azshara_frostburn'),
(69888,'spell_azshara_cancel_frost_credit'),
(68653,'spell_azshara_trial_arrival'),
(66764,'spell_azshara_eye_of_frost_beam'),
(69025,'spell_azshara_eye_of_frost_beam'),
(69026,'spell_azshara_eye_of_frost_beam');
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_eye_of_frost' WHERE `entry` = 35064;
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_frost_burst_bunny' WHERE `entry` = 35076;

-- 7. The frost platform's Image (36336): the five instruction lines as boss whispers.
DELETE FROM `creature_text` WHERE `CreatureID` = 36336 AND `GroupID` BETWEEN 0 AND 4;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 36336, `ID` - 50222, 0, `Text`, 42, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Image of Archmage Xylem - Trial of Frost instructions'
FROM `broadcast_text` WHERE `ID` BETWEEN 50222 AND 50226;

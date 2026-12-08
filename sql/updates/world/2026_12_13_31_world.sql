-- Lost Isles (LI-Q2, coverage list / L4 hand-off L3): the town's Goblin Survivors quip about the zombies (24937 / 24940).
-- What the player sees: back in the Town-In-A-Box after Oomlot (from accepting Oomlot Dealt With until Up the Volcano is
-- handed in), a Goblin Survivor he passes yells one of seven quips ("Bull's-eye!", "What do you think? Zombie Kill of the
-- Week?", "Have you heard of Azshara? There are no zombies there." ...), to him only.
-- Sourced: wiki Oomlot Dealt With notes (the seven yells, "survivors ... laying down cover fire with some quips"); comments
-- 24937 2013-07-14 [+5], 24940 2010-12-09 [+15]; BroadcastText 38644-38652 (three already 38409 groups 0-2).
-- Ours: who says them (the Goblin Survivors in the town area 4870, not seated in the B.C. Eliminators), the trigger (a
-- friendly player in line of sight within 30 yd, each survivor at most once per 45-90 s), personal text (TextRange 5:
-- players in the other town phases share the area), and the quest window. Group 14 of 38409 (13 is Morale Boost's pool).
DELETE FROM `creature_text` WHERE `CreatureID` = 38409 AND `GroupID` = 14;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 38409, 14, ROW_NUMBER() OVER (ORDER BY b.ID) - 1, b.Text, 14, 0, 100, 0, 0, 0, 0, b.ID, 5, 'Oomlot Dealt With - town survivor quip'
FROM `broadcast_text` b WHERE b.ID IN (38644, 38645, 38646, 38647, 38648, 38651, 38652);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38409 AND `source_type` = 0 AND `id` = 4;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38409,0,4,0,10,0,100,0,1,30,45000,90000,1,1,14,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Goblin Survivor - OOC LOS friendly player (town, 24937..24940) - Yell Quip (personal)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 5 AND `SourceEntry` = 38409 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,5,38409,0,0,23,1,4870,0,0,0,0,0,'','Goblin Survivor quip - only in the Town-In-A-Box'),
(22,5,38409,0,0,47,0,24937,74,0,0,0,0,'','Goblin Survivor quip - player has taken Oomlot Dealt With'),
(22,5,38409,0,0,47,0,24940,11,0,0,0,0,'','Goblin Survivor quip - player has not handed in Up the Volcano');

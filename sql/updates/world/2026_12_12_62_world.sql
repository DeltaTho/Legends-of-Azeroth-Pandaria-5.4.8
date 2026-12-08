-- Lost Isles (LI-Q2): 25122 Morale Boost - every freed goblin yells an idea, the Kezan Citizens count, the named three
-- stay for the next player (dossier L5 F11).
-- What the player sees: throw a Kaja'Cola Zero-One at a goblin in the mine -> it yells one of the ~57 idea lines; a
-- Goblin Survivor or Kezan Citizen stands up (Intimidated gone) and is gone 6 s later (back after its respawn); Ace,
-- Izzy and Gobber yell, give the credit and stay where they are for the next player.
-- Sourced: objective "6 Goblin Survivors or Kezan Citizens"; progress text ("so that they will run to freedom");
-- comments (throw the cola, they yell an idea from one shared pool; "Kezan Citizen yells: ..."); the pool =
-- broadcast_text 37326-37365 and 37413-37429 (the lines TDB gives 38409 groups 5-12, 38745 1-3, 39198 / 39200).
-- Ours: the pool for every entry (next free groups: 38409 13, 38745 4, Ace 38441 1, Izzy 38647 2, Gobber 38746 1), the
-- 6 s exit (U3: no path out is sourced), the named three not despawning (today they vanish for every player for 5 min on
-- one player's credit) until LI-C2's B2 gives each player his own follower and rewrites their rows 0-1, and the
-- Kaja'Cola Zero-One target condition (the five goblin entries, alive: no cola wasted on brutes or corpses).
-- The 15 mine Kezan Citizens carried the template's NOT_SELECTABLE (the B.C. Eliminator gunner's value, TDB both):
-- their spawn unit_flags now replace it (0x8000 only). Only the mine copies (area 4924, phase 183).
DELETE FROM `creature_text` WHERE (`CreatureID` = 38409 AND `GroupID` = 13) OR (`CreatureID` = 38745 AND `GroupID` = 4)
  OR (`CreatureID` = 38441 AND `GroupID` = 1) OR (`CreatureID` = 38647 AND `GroupID` = 2) OR (`CreatureID` = 38746 AND `GroupID` = 1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT c.e, c.g, ROW_NUMBER() OVER (PARTITION BY c.e ORDER BY b.ID) - 1, b.Text, 14, 0, 100, 0, 0, 0, 0, b.ID, 0, 'Morale Boost - idea after Kaja''Cola Zero-One'
FROM `broadcast_text` b
JOIN (SELECT 38409 e, 13 g UNION ALL SELECT 38745, 4 UNION ALL SELECT 38441, 1 UNION ALL SELECT 38647, 2 UNION ALL SELECT 38746, 1) c
WHERE b.ID BETWEEN 37326 AND 37365 OR b.ID BETWEEN 37413 AND 37429;

UPDATE `creature` SET `unit_flags` = 32768 WHERE `id` = 38745 AND `areaId` = 4924 AND `phaseMask` = 16384
  AND `guid` IN (375830,375831,375840,375841,375842,375843,375844,375845,375846,375849,375850,375851,375852,375853,375855);
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 38745 AND `ScriptName` = '';

DELETE FROM `smart_scripts` WHERE `entryorguid` IN (38409, 38745) AND `source_type` = 0 AND `id` IN (0, 1, 2, 3);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (38441, 38647, 38746) AND `source_type` = 0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38409,0,0,1,8,0,100,1,73583,0,0,0,0,33,38409,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Goblin Survivor - On Spellhit Kaja''Cola Zero-One - Kill Credit (No Repeat)'),
(38409,0,1,2,61,0,100,0,0,0,0,0,0,1,13,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Goblin Survivor - Linked - Yell Idea'),
(38409,0,2,3,61,0,100,0,0,0,0,0,0,28,73617,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Goblin Survivor - Linked - Remove Intimidated'),
(38409,0,3,0,61,0,100,0,0,0,0,0,0,41,6000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Goblin Survivor - Linked - Despawn In 6 s'),
(38745,0,0,1,8,0,100,1,73583,0,0,0,0,33,38409,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kezan Citizen - On Spellhit Kaja''Cola Zero-One - Kill Credit 38409 (No Repeat)'),
(38745,0,1,2,61,0,100,0,0,0,0,0,0,1,4,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kezan Citizen - Linked - Yell Idea'),
(38745,0,2,3,61,0,100,0,0,0,0,0,0,28,73617,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Citizen - Linked - Remove Intimidated'),
(38745,0,3,0,61,0,100,0,0,0,0,0,0,41,6000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Citizen - Linked - Despawn In 6 s'),
(38441,0,0,1,8,0,100,0,73583,0,0,0,0,33,38441,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ace - On Spellhit Kaja''Cola Zero-One - Kill Credit'),
(38441,0,1,0,61,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ace - Linked - Yell Idea'),
(38647,0,0,1,8,0,100,0,73583,0,0,0,0,33,38647,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Izzy - On Spellhit Kaja''Cola Zero-One - Kill Credit'),
(38647,0,1,0,61,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Izzy - Linked - Yell Idea'),
(38746,0,0,1,8,0,100,0,73583,0,0,0,0,33,38746,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gobber - On Spellhit Kaja''Cola Zero-One - Kill Credit'),
(38746,0,1,0,61,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gobber - Linked - Yell Idea');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceEntry` = 73583;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,73583,0,0,31,1,3,38409,0,0,0,0,'','Kaja''Cola Zero-One - target Goblin Survivor'),
(17,0,73583,0,0,36,1,0,0,0,0,0,0,'','Kaja''Cola Zero-One - target alive'),
(17,0,73583,0,1,31,1,3,38745,0,0,0,0,'','Kaja''Cola Zero-One - target Kezan Citizen'),
(17,0,73583,0,1,36,1,0,0,0,0,0,0,'','Kaja''Cola Zero-One - target alive'),
(17,0,73583,0,2,31,1,3,38441,0,0,0,0,'','Kaja''Cola Zero-One - target Ace'),
(17,0,73583,0,3,31,1,3,38647,0,0,0,0,'','Kaja''Cola Zero-One - target Izzy'),
(17,0,73583,0,4,31,1,3,38746,0,0,0,0,'','Kaja''Cola Zero-One - target Gobber');

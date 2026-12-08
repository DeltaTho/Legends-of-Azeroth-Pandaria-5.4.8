-- Azshara, Profitability Scouting (24452): "Heart of Arkkoroc identified" for every scout who reaches the statue.
-- Before: Heart of Arkkoroc Aura Bunny 37143 (guid 242823, by the statue in the Ruins of Eldarath) row 0 was OOC_LOS
-- with noHostile = 1, 40 yd -> CALL_AREAEXPLOREDOREVENTHAPPENS 24452 -> CLOSEST_PLAYER 40. The bunny is faction 14,
-- hostile to players, so the event never fired for a player; it fired when a naga moved in its line of sight (two
-- wandering Battlemasters and a patrolling Enchantress, 34-38 yd away) and then tried only the one nearest player,
-- whether he had the quest or not. No credit while those three were dead, none while a nearer player without the
-- quest stood there, none for the second of two scouts.
-- Now (ours, the mechanism): every 2 s the bunny credits every player within 36 yd. The call does nothing for a player
-- without 24452 in the log and counts the quest's event objective 267397 for one who has it. 36 yd is the radius of
-- DBC AreaTrigger 5606 at the statue, the objective of 24452 in the 4.4.2 TDB; the areatrigger itself is not used
-- (its DBC row carries PhaseID 170 and what the client does with that is not known). No stealth condition: the
-- sources say stealth is the safe way in, not a requirement (Wowhead 24452 2010-11-24 [+4], [+12] "found the heart by
-- walking by").
DELETE FROM `smart_scripts` WHERE `entryorguid` = 37143 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
  `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,
  `action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,
  `target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(37143,0,0,0,1,0,100,0,1000,1000,2000,2000,0,15,24452,0,0,0,0,0,18,36,0,0,0,0,0,0,0,
 'Heart of Arkkoroc Aura Bunny - OOC every 2 s - Quest credit Profitability Scouting to the players within 36 yd');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 37143;

-- Azshara, Farewell, Minnow (14392): Azuregos on the ground at the Northern Rocketway Terminus, and the quest's gate.
-- MUST SHIP WITH the gating section's spell_area rows for 69141 "See Quest Invis 2", which show Azuregos 36676 (49415
-- Generic Quest Invisibility 2) to the players he waits for. With this file alone nobody sees him and 14392 has no
-- giver. The rows, for both areas of the spell's AreaGroup 2143 (he stands in 2497; 4814 begins 40 yd to the north,
-- and a row for 2497 alone would strip the aura there):
--   (69141,2497,24467,14392,0,0,2,1,64,11) and (69141,4814,24467,14392,0,0,2,1,64,11)
-- i.e. from Fade to Black 24467 rewarded until Farewell, Minnow 14392 is rewarded. spell_area is re-read on every
-- quest status change (Player::SendQuestUpdate), so he appears as 24467 is handed in and goes as 14392 is.
--
-- 1. Gate. Sourced (Wowhead 14392: 2010-11-25 [+72], 2010-11-26, 2011-05-16, 2010-11-24 replies; wiki "previous =
--    Fade to Black / Ice Cold / Pro-liberation"): offered only after Pro-liberation 14297 AND Ice Cold 14261, and
--    Azuregos comes down only after Fade to Black 24467. The retail fault "killed Malicion the normal way, Azuregos
--    never lands" (2011-03-06 [+178]) is not reproduced: 24467 rewarded is the key whichever way Malicion died.
--    The quest had no addon row and no conditions.
--    Depends on: 14261 <- 14391 (section A2, 2026_12_14_55) and 14297 <- 14391 (section B5's Northern Rocketway
--    gate). Without those two rows the conditions still hold, but the goblin quests could be done before the chain.
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (14392,24467)
ON DUPLICATE KEY UPDATE `PrevQuestID` = VALUES(`PrevQuestID`);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 14392;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,14392,0,0,8,0,14297,0,0,0,0,0,'','Farewell, Minnow requires Pro-liberation'),
(19,0,14392,0,0,8,0,14261,0,0,0,0,0,'','Farewell, Minnow requires Ice Cold');

-- 2. The landed giver. 36676's only spawn, guid 311484, sat in the sky (z 206) on waypoint path 311484 (seven points
--    down to 4754.5 -7122.4, 15 yd above the ground there), MovementType 2: a looping flyer nobody can talk to.
--    It was also visible to everybody: the spawn had its own creature_addon row (path only), and a spawn's row
--    replaces the template's whole, so the template's 49415 and AnimTier never applied (Creature::GetCreatureAddon).
--    Sourced spot: TDB 12.1 quest_poi_points of 14392 (giver marker) 4627 -7071, Wowhead pins 67/20.4 and 67/20.8,
--    "lying on the ground next to the goblin rocket tower" (2011-03-06), "on the ground with the quest" (2012-04-27),
--    "standing there with Kalec" (2012-06-30). Map area data: the spot is in area 2497.
--    z is the terrain's (111.37). OURS: the orientation (towards Jellix and Feno), and that he stands rather than
--    lies. The spawn's addon row goes, so the template addon (49415, ground animation) applies; the flight path is
--    left in waypoint_data, unused.
UPDATE `creature` SET `position_x` = 4627.0, `position_y` = -7071.0, `position_z` = 111.4, `orientation` = 1.26,
  `MovementType` = 0, `currentwaypoint` = 0, `wander_distance` = 0
WHERE `guid` = 311484 AND `id` = 36676;
DELETE FROM `creature_addon` WHERE `guid` = 311484;
UPDATE `creature_template_addon` SET `AnimTier` = 0 WHERE `entry` = 36676;

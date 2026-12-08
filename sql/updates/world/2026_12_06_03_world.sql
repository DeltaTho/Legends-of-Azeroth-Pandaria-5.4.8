-- Cape of Stranglethorn, Backdoor Dealings (26550 H / 26809 A): incense only for questers, Aboraz no longer credits "Spy on
-- Zanzil" by walking in, and the bat brings its rider back to the Totem of Hir'eek.
--
-- Sourced:
-- * "... then are teleported back to the totem" (26550 2010-12-05 [+6]); "transported to the Ruins of Aboraz to get quest credit,
--   then transported back" (26809 [+126]). mop's Wings of Hir'eek (43241) actionlist 4324101 id 12 only removed the ride aura and
--   left the player on a ruin at Aboraz, ~400 yd from the totem. Player::TeleportTo exits the vehicle; PASSENGER_REMOVED then
--   despawns the bat as before. The spot in front of the totem is ours (terrain z 22.38).
-- * Areatrigger 6063 (the Aboraz ruins box) is Eliminate the Outcast's area credit (26551 2011-03-02 [+3]); it credited the
--   shared objective 43245 for anyone walking in, so Backdoor Dealings' "Spy on Zanzil" came without the bat. Now only with
--   26551 / 26810 in the log.
-- * Map: TDB 12.1.0 has the totem area as objective 0 (Place incense) and Aboraz as 1 (Spy on Zanzil); mop has them swapped
--   ("quest helper points to Aboraz", December 2010 comments). Rows matched by position.
-- * Levels as TDB 4.4.2: Zanzil the Outcast 43245 level 32, Shade of the Hexxer 43246 level 88; Wings of Hir'eek 43241 30 (all
--   level 1 in mop; the actors are friendly faction 35 and only talk).
-- Ours: the incense option needs the quest in the log (an incense quest item; mop let anyone take a 50 s bat ride).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 11711 AND `SourceEntry` = 1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,11711,1,0,0,9,0,26550,0,0,0,0,0,'','Totem of Hir''eek - incense option only with Backdoor Dealings (H) in the log'),
(15,11711,1,0,1,9,0,26809,0,0,0,0,0,'','Totem of Hir''eek - incense option only with Backdoor Dealings (A) in the log');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 6063 AND `SourceId` = 2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,6063,2,0,9,0,26551,0,0,0,0,0,'','Areatrigger 6063 (Ruins of Aboraz) - credit only with Eliminate the Outcast (H)'),
(22,1,6063,2,1,9,0,26810,0,0,0,0,0,'','Areatrigger 6063 (Ruins of Aboraz) - credit only with Eliminate the Outcast (A)');
UPDATE `smart_scripts` SET `action_type` = 62, `action_param1` = 0, `action_param2` = 0, `target_type` = 12, `target_param1` = 1,
  `target_x` = -13347.0, `target_y` = -33.0, `target_z` = 22.4, `target_o` = 0.0,
  `comment` = 'Wings of Hir''eek - Script - Teleport rider back to the Totem of Hir''eek'
  WHERE `entryorguid` = 4324101 AND `source_type` = 9 AND `id` = 12;

UPDATE `quest_poi` SET `ObjectiveIndex` = 0, `QuestObjectiveId` = 267494 WHERE `QuestID` = 26550 AND `Idx1` = 1;
UPDATE `quest_poi` SET `ObjectiveIndex` = 1, `QuestObjectiveId` = 267495 WHERE `QuestID` = 26550 AND `Idx1` = 2;
UPDATE `quest_poi` SET `ObjectiveIndex` = 0, `QuestObjectiveId` = 267301 WHERE `QuestID` = 26809 AND `Idx1` = 1;
UPDATE `quest_poi` SET `ObjectiveIndex` = 1, `QuestObjectiveId` = 267302 WHERE `QuestID` = 26809 AND `Idx1` = 2;

UPDATE `creature_template` SET `minlevel` = 32, `maxlevel` = 32, `exp` = 0 WHERE `entry` = 43245;
UPDATE `creature_template` SET `minlevel` = 88, `maxlevel` = 88, `exp` = 3 WHERE `entry` = 43246;
UPDATE `creature_template` SET `minlevel` = 30, `maxlevel` = 30 WHERE `entry` = 43241;

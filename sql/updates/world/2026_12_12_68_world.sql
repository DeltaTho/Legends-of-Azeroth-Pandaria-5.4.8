-- Lost Isles (LI-Q2): quest order at the lumber yard (dossier L6 F4, F8).
-- F4: Release the Valves 25204 only after Shredder Shutdown 25200 AND The Ultimate Footbomb Uniform 25201.
-- Sourced: TDB 12.1.0 + 4.4.2 (25201 NextQuestID 25204, ExclusiveGroup -25200); wiki 25204 "previous = Shredder
-- Shutdown, The Ultimate Footbomb Uniform". Built as a quest-accept condition (source 19), not TDB's exclusive group:
-- in this core 25200 (25204's PrevQuestID, so one of its dependents) would have to join group -25200 as well, and
-- What Kind of Name is Chip, Anyway? 25203 (PrevQuestID 25200) would then also wait for 25201. Overturns the L6 draft,
-- whose NextQuestID / group rows left 25200 alone satisfying the check.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 25204;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,25204,0,0,8,0,25201,0,0,0,0,0,'','Release the Valves - after The Ultimate Footbomb Uniform');
-- F8: The Slave Pits 25213 only after the Chip quest (25202 for women, 25203 for men) as well as Good-bye, Sweet Oil.
-- Sourced: comment 2011-01-29 [+3] ("You must do the quest 'the fastest way to his heart' before you can get the slave
-- pit"); wiki 25213 "previous = Good-bye, Sweet Oil, What Kind of Name is Chip, Anyway? / The Fastest Way to His Heart";
-- 25243 / 25244 texts ("since you 'dealt' with Chip"). Neither TDB links them.
-- Built as quest-accept conditions (source 19: CanTakeQuest and the '!' both check them), not NextQuestID: 25213's
-- PrevQuestID 25207 is its own dependent at group 0, so NextQuestID links from 25202 / 25203 would change nothing
-- (overturns the L6 draft). 25213 keeps PrevQuestID 25207 (AND) and needs one of 25202 / 25203 (each is gender-locked).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 25213;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,25213,0,0,8,0,25202,0,0,0,0,0,'','The Slave Pits - after The Fastest Way to His Heart (female)'),
(19,0,25213,0,1,8,0,25203,0,0,0,0,0,'','The Slave Pits - or after What Kind of Name is Chip, Anyway? (male)');

-- Azshara: Twilight Skies (28849, 26388) are offered in order: checklist -> check-in -> flight, and the check-in
-- waits for the navy.
--
-- Sourced: Krazz's own 26372 reward text ("Once the ground and naval forces are ready ..."), 28849's description, and
-- the quest's prerequisite list (Beating the Market, Pre-Flight Checklist, Ready the Ground Troops) put the check-in
-- 28849 after the checklist 26372 AND after the navy branch's end 26337; the flight 26388 follows the check-in.
-- Before: 26372 and 28849 both had NextQuestID 26388 and 26388 no PrevQuestID, so Friz offered the flight as soon as
-- the checklist was rewarded (no check-in), and nothing asked for the navy.
-- Ours: the navy gate is a quest-accept condition (the only way to say "this quest and that branch"); both TDBs
-- carry the client's series box instead (26372 and 28849 as alternatives), which lets a player skip either.
UPDATE `quest_template` SET `RewardNextQuest` = 28849 WHERE `ID` = 26372;
UPDATE `quest_template_addon` SET `NextQuestID` = 28849 WHERE `ID` = 26372;
UPDATE `quest_template_addon` SET `PrevQuestID` = 26372, `NextQuestID` = 26388 WHERE `ID` = 28849;
UPDATE `quest_template_addon` SET `PrevQuestID` = 28849 WHERE `ID` = 26388;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 28849;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,28849,0,0,8,0,26337,0,0,0,0,0,'','Twilight Skies (28849) - only after Beating the Market (26337)');

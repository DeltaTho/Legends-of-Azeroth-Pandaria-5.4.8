-- Home Sweet Gnome (26943, Skuerto in Arathi) and Exploring Gnomeregan (26944, Wulfred Harrys at Fort Livingston) are the two
-- breadcrumbs to The G-Team (26939, Murd Doc inside Gnomeregan).
-- Sourced: they are one-of (TDB 4.4.2 and 12.1.0 ExclusiveGroup 26943 on both; Wowhead comments 2011-07-27 [+13] and 2012-03-01
-- [+3]: never both, also after one is done); neither is available once The G-Team has been accepted (comment 2011-07-27 [+13]);
-- Murd Doc 44556 starts only The G-Team and ends the two breadcrumbs (both TDBs; mop also had him start Exploring Gnomeregan,
-- the quest he ends).
-- Inferred: The G-Team needs neither breadcrumb (that comment's author saw both closed after accepting The G-Team, which the
-- one-of rule alone does not explain; and Murd Doc is the dungeon's first quest giver for any group). Ours: the mechanism.
-- NextQuestID 0 on both (the TDBs keep 26939 there, which this core reads as "The G-Team requires one of them") and a "The G-Team
-- never taken" condition (type 14) on each. Their RewardNextQuest 26939 stays, so Murd Doc offers The G-Team at their hand-in.
UPDATE `quest_template_addon` SET `NextQuestID` = 0, `ExclusiveGroup` = 26943 WHERE `ID` IN (26943, 26944);
DELETE FROM `creature_queststarter` WHERE `id` = 44556 AND `quest` = 26944;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceEntry` IN (26943, 26944) AND `ConditionTypeOrReference` = 14 AND `ConditionValue1` = 26939;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,26943,0,0,14,0,26939,0,0,0,0,0,'','Home Sweet Gnome - only while The G-Team has never been taken'),
(19,0,26944,0,0,14,0,26939,0,0,0,0,0,'','Exploring Gnomeregan - only while The G-Team has never been taken');

-- Stonetalon Mountains (Horde), Malaka'jin chain order (scope D draft, S1)
-- Sources: warcraft.wiki.gg (26060/26061 both follow 26059; 26062 and 26066 follow 26060 + 26061; 26073 follows 26067 + 26068),
-- Wowhead comments (26066 "do with Resonite Crystal, also in the cave"; 26073 "Jin'Zil's Blessing is required"), TDB 12.1/4.4.2
-- creature_queststarter (26073 only from Jin'Zil 3995).

-- Da Voodoo: Ram Horns is offered beside Stormer Heart (both after Eyes and Ears: Malaka'jin), not after it
UPDATE `quest_template_addon` SET `PrevQuestID` = 26059 WHERE `ID` = 26061;

-- Reinforcements... opens with Resonite Crystal (after 26060 + 26061), not after Jin'Zil's Blessing
UPDATE `quest_template_addon` SET `PrevQuestID` = 26061 WHERE `ID` = 26066;

-- The second prerequisite of 26062, 26066 and 26073 (PrevQuestID holds one): quest-accept conditions
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` IN (26062, 26066, 26073) AND `ConditionTypeOrReference` = 8;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 26062, 0, 0, 8, 0, 26060, 0, 0, 0, 0, 0, '', 'Da Voodoo: Resonite Crystal also needs Da Voodoo: Stormer Heart rewarded'),
(19, 0, 26066, 0, 0, 8, 0, 26060, 0, 0, 0, 0, 0, '', 'Reinforcements... also needs Da Voodoo: Stormer Heart rewarded'),
(19, 0, 26073, 0, 0, 8, 0, 26067, 0, 0, 0, 0, 0, '', 'All''s Quiet on the Southern Front also needs Jin''Zil''s Blessing rewarded');

-- All's Quiet on the Southern Front is given by Witch Doctor Jin'Zil only (Krom'gar is its ender)
DELETE FROM `creature_queststarter` WHERE `id` = 41023 AND `quest` = 26073;

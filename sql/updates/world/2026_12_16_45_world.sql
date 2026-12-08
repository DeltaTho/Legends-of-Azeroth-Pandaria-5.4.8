-- Azshara, 14485 Ticker Required: the runestone event (zone_azshara_c2.cpp) has the Runestone Bunnies 36843 of a
-- Spitelash Runestone cast Exploding Runestone 69417 when Ticker's charge goes off. The spell knocks back every unit
-- within 10 yd of the caster (its target is "units by entry" and it had no entry condition, which this core reads as
-- everything in range: the squad, the naga and the bunnies themselves).
-- Ours: the knockback is for players who have Ticker Required 14485 open (the squad's owner and whoever does the quest
-- beside him). No source says whom the explosion threw; the squad and the naga keep fighting where they stand, and
-- bystanders and party bots without the quest are left alone.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 69417;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 69417, 0, 0, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Exploding Runestone - knocks back players only'),
(13, 1, 69417, 0, 0, 9, 0, 14485, 0, 0, 0, 0, 0, '', 'Exploding Runestone - knocks back players with Ticker Required open only');

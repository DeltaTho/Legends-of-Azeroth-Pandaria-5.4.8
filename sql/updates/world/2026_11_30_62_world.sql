-- Ashenvale, Tweedle's Tiny Package (13974), fix round 1: Flooz Impact 65706 keeps its explosion visual (SpellMisc visual
-- 9548, on the dummy self effect) but its knock back (effect 1, src area entry 15 yd) hits nobody: no source mentions a knock
-- back. Ours: the condition (negated TYPE_MASK unit, which also covers players) replaces the players-only row of _37.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=65706;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,2,65706,0,0,32,0,8,0,0,1,0,0,'','Flooz Impact - no knock back targets (visual only)');

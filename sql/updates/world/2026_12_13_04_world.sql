-- Lost Isles: a snapped painting's marker stays gone while Capturing the Unknown is in progress (delta review minor; completes
-- 2026_12_13_02).
--
-- 13_02 removes a marker's detection aura on capture, but spell_area recasts every missing autocast aura on each area / quest
-- status update in the cave (Player::UpdateAreaDependentAuras -> CastSpell(this, spell, true)), so a captured marker came back.
-- The recast goes through Spell::CheckCast, whose spell conditions (source 17) are checked for triggered casts too
-- (Spell.cpp:6407): each detection aura now refuses while its own objective is complete (CONDITION_QUEST_OBJECTIVE_COMPLETE 48,
-- negated; quest_objective 264961-264964 = Cave Painting 1-3 / Pygmy Altar Captured, objectIds 37872 / 37895 / 37896 / 37897).
-- Ours: the mechanism (retail "Remove See Invis 1-4" spells name the effect, not how it held).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceEntry` IN (70661, 70678, 70680, 70681);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,70661,0,0,48,0,264961,0,0,1,0,0,'','See Invis Target Bunny 1: not once Cave Painting 1 is captured'),
(17,0,70678,0,0,48,0,264962,0,0,1,0,0,'','See Invis Target Bunny 2: not once Cave Painting 2 is captured'),
(17,0,70680,0,0,48,0,264963,0,0,1,0,0,'','See Invis Target Bunny 3: not once Cave Painting 3 is captured'),
(17,0,70681,0,0,48,0,264964,0,0,1,0,0,'','See Invis Target Bunny 4: not once the Pygmy Altar is captured');

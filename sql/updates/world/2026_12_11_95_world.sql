-- Kezan: Life of the Party (14113 / 14153) is offered only after the player's level 3 class quest (user ruling 2026-12-01 on
-- hand-off H-4).
--
-- Mop (and both TDBs): Candy Cane / Chip Endale offer 14113 / 14153 once The New You (14109 / 14110) and Give Sassy the News
-- (24520) are rewarded, whatever the class quest's state.
-- Sourced: wiki Give Sassy the News / Do it Yourself Notes ("do the level three class quest before Candy or Chip continue the
-- chain"); Wowhead 24520 2010-12-11 [+3] ("you have to complete your quest log INCLUDING the trainer. Once this is done the
-- quest is revealed"), 2010-09-15 [+0] ("You must do the level 3 class quests first").
-- Ours: the mechanism. Reference template -3150000 (this cycle's id range) is true when the player's own class quest is
-- rewarded - one else-group per goblin class: warrior 14013, hunter 14007, rogue 14010, priest 14009, shaman 14011, mage 14008,
-- warlock 14012 (AllowableClasses 1 / 4 / 8 / 16 / 64 / 128 / 256) - or when the player's class has none of them (else-group
-- 7: class not in mask 477), so no class is locked out (goblin death knights start elsewhere; the other playable goblin
-- classes are exactly these seven). Each quest's existing accept conditions get one more AND row pointing at the reference.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=-3150000;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(-3150000,0,0,0,0,15,0,1,0,0,0,0,0,'','Kezan class quest done: warrior'),
(-3150000,0,0,0,0,8,0,14013,0,1,0,0,0,'','Kezan class quest done: Charge'),
(-3150000,0,0,0,1,15,0,4,0,0,0,0,0,'','Kezan class quest done: hunter'),
(-3150000,0,0,0,1,8,0,14007,0,1,0,0,0,'','Kezan class quest done: Steady Shot'),
(-3150000,0,0,0,2,15,0,8,0,0,0,0,0,'','Kezan class quest done: rogue'),
(-3150000,0,0,0,2,8,0,14010,0,1,0,0,0,'','Kezan class quest done: Eviscerate'),
(-3150000,0,0,0,3,15,0,16,0,0,0,0,0,'','Kezan class quest done: priest'),
(-3150000,0,0,0,3,8,0,14009,0,1,0,0,0,'','Kezan class quest done: Learning the Word'),
(-3150000,0,0,0,4,15,0,64,0,0,0,0,0,'','Kezan class quest done: shaman'),
(-3150000,0,0,0,4,8,0,14011,0,1,0,0,0,'','Kezan class quest done: Primal Strike'),
(-3150000,0,0,0,5,15,0,128,0,0,0,0,0,'','Kezan class quest done: mage'),
(-3150000,0,0,0,5,8,0,14008,0,1,0,0,0,'','Kezan class quest done: Frost Nova'),
(-3150000,0,0,0,6,15,0,256,0,0,0,0,0,'','Kezan class quest done: warlock'),
(-3150000,0,0,0,6,8,0,14012,0,1,0,0,0,'','Kezan class quest done: Corruption'),
(-3150000,0,0,0,7,15,0,477,0,0,1,0,0,'','Kezan class quest done: a class with no Kezan class quest');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry` IN (14113,14153) AND `ConditionTypeOrReference`=-3150000;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,14113,0,0,-3150000,0,0,0,0,0,0,0,'','Life of the Party (male): the level 3 class quest is done (user ruling H-4)'),
(19,0,14153,0,0,-3150000,0,0,0,0,0,0,0,'','Life of the Party (female): the level 3 class quest is done (user ruling H-4)');

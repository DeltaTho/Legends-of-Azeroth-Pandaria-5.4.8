-- Stranglethorn Vale (Cape), Bloodsail arc I in the sourced order; 26630 survives an abandoned 26629; Duncan's paid swab only with the
-- quest (internal notes F1.md F1-30a, F1-44a, F1-47b, F1-48d, F1-50a, F1-50b, F1-11b, F1-24b, F1-33b; plan S2).
-- Sourced:
-- [F1-30a] 26630 Looks Like a Tauren Pirate to Me is a sub-quest offered again while 26629 is not done, e.g. after an abandon (2011-02-26
--   replies [+3], 2011-03-31 reply), and only to players carrying 26629 (2011-01-23 [+10], 2010-11-29 [+30]). Today it is not
--   repeatable and has no gate: abandon 26629 after it and the head (a bind-quest item) is destroyed - the chain is dead for good.
--   Repeatable + 26629 in the log (incomplete) + not while the head is in the bags.
-- [F1-44a] Keelhaul gives 26644 only after Swabbing Duty, Cannonball Swim and The Bane of Many A Pirate (2010-11-29 [+92],
--   2011-08-14 [+7], 2010-11-24 [+20]); 26633 is PrevQuestID already.
-- [F1-47b / F1-48d] Ol' Blasty and Our Mortal Enemies after Attracting Attention (2010-11-24 [+9]).
-- [F1-50a] Firallon gives 26650 after Drive-By Piracy and Our Mortal Enemies (2010-11-29 [+92], 2012-09-02 [+4], 2014-03-20).
--   Ship-together G7: 26649 needs S7's boat (stv-s7) or 26650 and the whole arc behind it never open.
-- [F1-50b] 26650 from Firallon only, the charts stay its ender; chart faction 0 (both TDBs; GO givers have no faction check here).
-- [F1-11b / F1-24b] Revilgaz no giver of 26611, Yancey no giver of 26624 (both TDBs; complete-on-accept quests they end).
-- [F1-33b] "Some could pay before ever trying" (2011-06-25, 2010-11-26 reply [+4]): Duncan's pay-a-gold option only while Swabbing
--   Duty is in the log and not complete (QUESTSTATE mask 8 = incomplete); today anyone, even without the quest, pays a gold for
--   nothing. S7's swabbing round (stv-s7) handles a payment in the middle of a round; its menu is untouched there.
-- Kept (pending Q11, default keep mop): 26648 and 26662-26664 are handed in at their NPC / the charts, not from the log.

INSERT INTO `quest_template_addon` (`ID`,`SpecialFlags`) VALUES (26630,1) ON DUPLICATE KEY UPDATE `SpecialFlags`=`SpecialFlags`|1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceEntry` IN (26630,26644,26647,26648,26650);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,26630,0,0,9,0,26629,0,0,0,0,0,'','Looks Like a Tauren Pirate to Me - only while Seeing Where Your Loyalties Lie is in the log'),
(19,0,26630,0,0,2,0,59146,1,0,1,0,0,'','Looks Like a Tauren Pirate to Me - not while the Head of Fleet Master Seahorn is in the bags'),
(19,0,26644,0,0,8,0,26634,0,0,0,0,0,'','Attracting Attention - requires The Bane of Many A Pirate'),
(19,0,26644,0,0,8,0,26635,0,0,0,0,0,'','Attracting Attention - requires Cannonball Swim'),
(19,0,26647,0,0,8,0,26644,0,0,0,0,0,'','Ol'' Blasty - requires Attracting Attention'),
(19,0,26648,0,0,8,0,26644,0,0,0,0,0,'','Our Mortal Enemies - requires Attracting Attention'),
(19,0,26650,0,0,8,0,26649,0,0,0,0,0,'','The Damsel''s Luck - requires Drive-By Piracy'),
(19,0,26650,0,0,8,0,26648,0,0,0,0,0,'','The Damsel''s Luck - requires Our Mortal Enemies');

DELETE FROM `gameobject_queststarter` WHERE `id`=204450 AND `quest`=26650;
UPDATE `gameobject_template_addon` SET `faction`=0 WHERE `entry`=204450;
DELETE FROM `creature_queststarter` WHERE (`id`=43504 AND `quest`=26624) OR (`id`=2496 AND `quest`=26611);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12723 AND `SourceEntry`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12723,0,0,0,47,0,26633,8,0,0,0,0,'','"Pretty Boy" Duncan - pay to swab only while Swabbing Duty is incomplete');

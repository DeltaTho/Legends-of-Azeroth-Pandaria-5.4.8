-- Kezan phasing KP-1 (BLOCKS, female): phase 2 (retail 379 "Chapter 2") waits for 24520 and 14070 as it does for males.
--
-- Today ElseGroup 1 of entry 1 (zone 4737) is only "14110 rewarded AND 14153 not rewarded": a female who hands in
-- The New You (14110) before Do it Yourself (14070) or Give Sassy the News (24520) drops to phasemask 2 and loses every
-- mask-1 spawn: Coach Crosscheck 37106 (24567/24488/24502/24503/24520 givers/enders) and Bruno/Frankie/Jack/Sudsy
-- 34835/34876/34877/34878 (the 14070 targets). The chain stops.
-- Sourced: both TDBs (12.1, 4.4.2) gate phase 379 on 24520 + 14070 + the New You quest for both genders (their female
-- row checks the male quest 14109, a TDB bug we do not copy: our female check stays 14110).
-- Ours: nothing; the rows are the male ElseGroup 0 minus its male-only terms.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=25 AND `SourceGroup`=4737 AND `SourceEntry`=1 AND `ElseGroup`=1
  AND `ConditionTypeOrReference`=8 AND `ConditionValue1` IN (14070,24520);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(25,4737,1,0,1,8,0,14070,0,0,0,0,0,'','Kezan phase 2 (female): 14070 Do it Yourself rewarded (retail 379)'),
(25,4737,1,0,1,8,0,24520,0,0,0,0,0,'','Kezan phase 2 (female): 24520 Give Sassy the News rewarded (retail 379)');

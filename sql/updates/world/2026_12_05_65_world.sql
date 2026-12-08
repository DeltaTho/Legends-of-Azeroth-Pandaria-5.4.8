-- Northern Stranglethorn: the Lashtail hatchling chain in order (both factions).
--
-- Ours from the wiki progression and comments (both TDBs leave these links at 0):
-- - Favored Skull (H 26323) after I Think She's Hungry (H 26321); A Nose for This Sort of Thing (H 26325) after Favored Skull
--   ("the cauldron will now offer", 2011-05-08 [+45]); Bloodlord Mandokir (H 26334) after Skullsplitter Mojo 26332; Priestess
--   Hu'rala 26350 after Bloodlord Mandokir ("Followup from Bloodlord Mandokir", 2010-12-06 [+14]).
-- - Favored Skull (A 26745) after I Think She's Hungry (A 26739) and Spared from Madness 26736 rewarded (2010-12-12 [+12],
--   2011-05-03 [+26]); Bloodlord Mandokir (A 26748) after A Physical Specimen 26747; Priestess Thaalia 26749 after Bloodlord
--   Mandokir (A) ("offered by Osborn after Bloodlord Mandokir", 2010-11-25 [+4]).
-- - Priestess Hu'rala is not a starter of 26350 in either TDB (a talk-to quest that ends at her).
-- - The two openers A Lashtail Hatchling 26317 / Just Hatched 26738 need their launching quest at least taken (wiki "Previous:
--   Raptor Risk"; hotfix 2010-12-07 for Just Hatched: Sethman offers it if the pop-up failed). Mask 74 = incomplete, complete
--   or rewarded. Both also start by themselves (26317: the egg death script in the F9/F10 file; 26738: the zone script).
-- QUESTREWARDED rows use ConditionValue3 1 (no race shortcut in ConditionMgr).
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES
(26323,26321),(26325,26323),(26334,26332),(26350,26334),(26745,26739),(26748,26747),(26749,26748)
  ON DUPLICATE KEY UPDATE `PrevQuestID`=VALUES(`PrevQuestID`);
DELETE FROM `creature_queststarter` WHERE `id`=42812 AND `quest`=26350;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry` IN (26745,26317,26738);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,26745,0,0,8,0,26736,0,1,0,0,0,'','Favored Skull (A) - needs Spared from Madness rewarded'),
(19,0,26317,0,0,47,0,26278,74,0,0,0,0,'','A Lashtail Hatchling - needs Raptor Risk taken, complete or rewarded'),
(19,0,26738,0,0,47,0,26732,74,0,0,0,0,'','Just Hatched - needs Bad Medicine taken, complete or rewarded');
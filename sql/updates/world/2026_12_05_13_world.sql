-- Northern Stranglethorn: quest order and givers of the Nesingwary camp, Skeezy, Wulfred and the quest flights.
--
-- D-1 Welcome to the Jungle 583: Horde needed The Hunt 26340 rewarded (conditions 19/583: team 67 AND 26340 rewarded, OR team
--   469), so a Horde player who reached Nesingwary's camp without The Hunt could take neither 583 nor the 13 camp quests behind it.
--   Sourced: The Hunt is a Horde breadcrumb to 583, not a gate ("probably why you cant get it: you already started or did
--   Nesingwary's quests", 26340 2013-01-09 [+10]; three 2012 comments "Nemeth isn't offering the quest"); 583 is "Side: Both".
--   Both TDBs give 583 PrevQuestID 26340 for everyone, which would lock out the Alliance: not adopted. The conditions go and
--   26340 becomes a breadcrumb for 583 (no longer offered once 583 is taken or done).
-- D-3 Skeezy (Bambala): The Mosh'Ogg Bounty 26399 opens with Mosh'Ogg Handiwork 26407 (26399 2010-12-01 [+23], npc 42814 [+10],
--   Mok'thardin's tip in the text); Venture Company Mining 26403 after the Bounty (26403 2011-02-20 [+4]). Neither TDB has these.
-- D-4 Above My Pay Grade 26404: Skeezy 42814 only (both TDBs, Wowhead); Sassy Hardwrench 43095, its ender, also offered it.
-- D-5 The Mosh'Ogg Bounty 26782 / 26783 (Alliance, Wulfred Harrys): two identical quests offered at once, one loot satisfied both,
--   a double reward. Ours: one at a time (exclusive group); which one retail kept is unknown.
-- D-6 The "already paid" flight options of Raskha 43052 (gossip 11789 option 1, Bambala -> Hardwrench) and Robert Rhodes 43042
--   (11791 option 1, Fort Livingston -> the Digsite) had no condition. Sourced: they belong to Above My Pay Grade / To the Cape!
--   (26805 2011-03-02 [+3] "abandon and re-accept to get the flight"): only with the quest in the log (complete on accept: mask 10).
--   The core still charges the path price for these flights (internal notes _core-issues.md).
-- Held (single or late comments, commented out): 26304 after 26359, 26780 after 26773, 26352 after 26407.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=583;
INSERT INTO `quest_template_addon` (`ID`,`BreadcrumbForQuestId`) VALUES (26340,583)
  ON DUPLICATE KEY UPDATE `BreadcrumbForQuestId`=583;
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (26399,26407),(26403,26399)
  ON DUPLICATE KEY UPDATE `PrevQuestID`=VALUES(`PrevQuestID`);
DELETE FROM `creature_queststarter` WHERE `id`=43095 AND `quest`=26404;
INSERT INTO `quest_template_addon` (`ID`,`ExclusiveGroup`) VALUES (26782,26782),(26783,26782)
  ON DUPLICATE KEY UPDATE `ExclusiveGroup`=26782;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup` IN (11789,11791) AND `SourceEntry`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,11789,1,0,0,47,0,26404,10,0,0,0,0,'','Raskha: paid flight to Hardwrench Hideaway only with Above My Pay Grade in the log'),
(15,11791,1,0,0,47,0,26805,10,0,0,0,0,'','Robert Rhodes: paid flight to the Digsite only with To the Cape! in the log');
-- INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (26304,26359),(26780,26773),(26352,26407)
--   ON DUPLICATE KEY UPDATE `PrevQuestID`=VALUES(`PrevQuestID`);
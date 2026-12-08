-- Azshara: the Bilgewater line is offered hub by hub, each hub only after the one before it.
-- Section E, dossier E-phase-and-visibility ("Zone gating model"); drafts E-gating and C-sequencing (its 14462 line).
--
-- What the player sees: every giver stands in the world for everybody (both TDBs: all of them in no phase, no
-- phase_area / spell_area / quest condition) and offers nothing until the earlier quests are handed in. Before, mop
-- offered Another Warm Body, the three Forlorn Ridge quests, In The Face!, Profitability Scouting, the Operation
-- Fishgut poster, Halo Drops, First Come First Served, Field Promotion, the five Ruins of Eldarath quests, Airborne
-- Again and Where's My Head? to anyone of the right level.
--
-- Sourced (era comments and wiki infoboxes; the TDBs have no curated addon rows for these quests):
--   14468 Another Warm Body       after Refleshification 14194, Basilisk Bashin' 14161 and A Quota to Meet 14197
--                                 (wiki: previous = all three; 14468 2010-11-27 [+7] and reply [+4]; 24449 2010-12-13 [+52])
--   14469 / 14470 / 14471         after 14468 (wiki; [+52] step 3; 14469 2014-04-12 [+5])
--   14472 In The Face!            after all three (wiki: previous = all three)
--   24452 Profitability Scouting  after 14472 (wiki; 14472 reply; [+52])
--   14478 Operation Fishgut       after 24452 (14478 2011-05-15 [+9] "complete 24452 ... then a Poster")
--   24436 / 24437                 after There Are Many Like It 14479 (wiki; 24436 2013-05-13 [+2]; [+52] step 5)
--   24448 Field Promotion         after Mop Up 24435 and Halo Drops 24436, not First Come, First Served
--                                 ([+52]; 24437 2010-11-30 [+9] got it before finishing First Come)
--   14480 / 14484-14487           all five together after 24448 ([+52] step 6; 14486 reply; sephyre 2012-03-18)
--   24497 Airborne Again          after Shore Leave 24449 and Farewell, Minnow 14392 (24497 2010-11-25 [+7],
--                                 2011-03-03 [+10]; either one alone did not open it: 2011-01-06 reply [+2], 2011-01-03 [+1])
--   14462 Where's My Head?        after 24497 (Chawg ends Airborne Again and gives it; wiki)
-- The Rear Gate does not lock the zone (orchestrator ruling on review W1). 14468's condition on Basilisk Bashin' 14161
-- is sourced, and so are 14161 <- Report to Horzak 14162 (both TDBs) and 14162 <- Arborcide 14155 (2026_12_14_27), but
-- together they put the whole gate battle in front of 34 quests, and a 5.4 player skipped the gate and still did the
-- line (Wowhead 24449 2014-05-23 [+3]). 14162 is a go-to quest with no objectives, so it becomes the breadcrumb of
-- 14161: still offered by Grabbit after Arborcide (its PrevQuestID 14155 stays), only while Basilisk Bashin' can
-- still be taken, and never required. 14161 then stands open at Horzak like 14165 and 14197. Ours: that reading.
-- Where sources disagree (the file follows the first of each pair): Field Promotion without First Come, First Served
-- (24437 2010-11-30 [+9]) against the wiki's "previous"; the ridge trio straight after 14468 against 14469 2014-04-12
-- [+5] (14468 done, no ridge quests until later: here 14468 itself carries the three requirements); the Fishgut
-- poster after 24452 against 24436 2013-05-13 [+2] (reached it by way of A Hello to Arms).
-- This file owns every accept condition (source 19) of 14468, 14472, 24448 and 24497: the DELETE clears them all.
-- Ours: the form of each AND (PrevQuestID for one predecessor, CONDITION_QUESTREWARDED rows of source 19 for the
-- others, so that no other quest's NextQuestID / ExclusiveGroup changes). All quests are Horde-only and the rows are
-- positive. Kept as they are: the five Eldarath quests' NextQuestID 24449 / ExclusiveGroup -14480 (Shore Leave needs
-- all five), 24435 <- 14479, 24453 <- 24452.
-- Not written here, owned by other sections with the same values: 24433 / 24434 <- 24497 and the gate of 24430
-- (2026_12_16_60), 24458 <- 14388 and 24467 <- 14391 (2026_12_16_83), 14201 / 14202 <- 24453 (2026_12_14_50),
-- 14392 (2026_12_15_43). 14308 When Science Attacks gets no prerequisite (2026_12_15_61 made 14424 its breadcrumb).
-- Idempotent: INSERT .. ON DUPLICATE KEY UPDATE of one column; DELETE + INSERT.

INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES
(14468,14194),
(14469,14468),(14470,14468),(14471,14468),
(14472,14470),
(24452,14472),
(14478,24452),
(24436,14479),(24437,14479),
(24448,24435),
(14480,24448),(14484,24448),(14485,24448),(14486,24448),(14487,24448),
(24497,24449),
(14462,24497)
ON DUPLICATE KEY UPDATE `PrevQuestID` = VALUES(`PrevQuestID`);

-- Report to Horzak is a breadcrumb for Basilisk Bashin', not its key (must stay after 2026_12_14_27).
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId` = 14161, `NextQuestID` = 0 WHERE `ID` = 14162;
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 14161;

-- Source 19 = CONDITION_SOURCE_TYPE_QUEST_ACCEPT (the quest is not offered while a row fails); type 8 = quest rewarded.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceId` = 0
  AND `SourceEntry` IN (14468, 14472, 24448, 24497);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,14468,0,0,8,0,14161,0,0,0,0,0,'','Another Warm Body requires Basilisk Bashin'''),
(19,0,14468,0,0,8,0,14197,0,0,0,0,0,'','Another Warm Body requires A Quota to Meet'),
(19,0,14472,0,0,8,0,14469,0,0,0,0,0,'','In The Face! requires Hand-me-downs'),
(19,0,14472,0,0,8,0,14471,0,0,0,0,0,'','In The Face! requires First Degree Mortar'),
(19,0,24448,0,0,8,0,24436,0,0,0,0,0,'','Field Promotion requires Halo Drops'),
(19,0,24497,0,0,8,0,14392,0,0,0,0,0,'','Airborne Again requires Farewell, Minnow');

-- Azshara, 25648 Beyond Durotar and 28496 Warchief's Command: Azshara!: offered to the races they are for.
-- Smoke test 2026-12-07 (re-smoke, run 1a): Gor the Enforcer 39379 never offered Beyond Durotar to an orc, at any level
-- (accept refused, QUEST_INVALID); the board quest carries the same row.
-- Cause: 2026_12_14_21 wrote "Report to the Labor Captain 25275 not rewarded" on both as a negated
-- CONDITION_QUESTREWARDED (8) with ConditionValue3 0. 25275 is goblin-only (AllowableRaces 256), and Condition::Meets
-- (ConditionMgr.cpp, CONDITION_QUESTREWARDED) answers such a row with "condMeets = NegativeCondition" for a player whose
-- race cannot take the quest, which the negation then turns to false: the row failed for every orc, troll, tauren,
-- undead, blood elf and pandaren, always. ConditionValue3 1 makes the row read the reward status itself (false for a
-- race that can never have it, so the negated row holds); the loader accepts value3 on type 8 (ConditionMgr.cpp
-- isConditionTypeValid: only the other quest conditions log "useless data in value3"). Goblins: unchanged, the row
-- reads their own reward status either way.
-- Only the two rows on 25275 change. The other rows of both quests are stated again as they are live: their quests
-- (25648, 28496, 14117, 14118, 14127) are open to every Horde race, and no Alliance character is offered these quests.
-- 25275's own rows (on 25648 and 28496, both all-Horde) are right and are not touched.
-- Sourced / ours: as 2026_12_14_21 (the exclusion of the three breadcrumbs is sourced from the Wowhead comments named
-- there; this file changes no rule, only makes the written rule hold).
-- Idempotent: DELETE + INSERT.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` IN (25648, 28496);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 25648, 0, 0, 8, 0, 25275, 0, 1, 1, 0, 0, '', 'Beyond Durotar - Report to the Labor Captain not rewarded (value3 1: goblin-only quest, read the status for every race)'),
(19, 0, 25648, 0, 0, 8, 0, 28496, 0, 0, 1, 0, 0, '', 'Beyond Durotar - Warchief''s Command: Azshara! not rewarded'),
(19, 0, 28496, 0, 0, 8, 0, 25275, 0, 1, 1, 0, 0, '', 'Warchief''s Command: Azshara! - Report to the Labor Captain not rewarded (value3 1: goblin-only quest, read the status for every race)'),
(19, 0, 28496, 0, 0, 8, 0, 25648, 0, 0, 1, 0, 0, '', 'Warchief''s Command: Azshara! - Beyond Durotar not rewarded'),
(19, 0, 28496, 0, 0, 14, 0, 14117, 0, 0, 0, 0, 0, '', 'Warchief''s Command: Azshara! - The Eyes of Ashenvale not started'),
(19, 0, 28496, 0, 0, 14, 0, 14118, 0, 0, 0, 0, 0, '', 'Warchief''s Command: Azshara! - Venison for the Troops not started'),
(19, 0, 28496, 0, 0, 14, 0, 14127, 0, 0, 0, 0, 0, '', 'Warchief''s Command: Azshara! - Return of the Highborne? (orders) not started');

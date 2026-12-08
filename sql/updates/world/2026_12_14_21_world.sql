-- Azshara: the three breadcrumbs to the Orgrimmar Rear Gate are one-of-three, and 14129 Runaway Shredder! needs none.
-- Section A1, dossier A1 (25275 claim 3, 28496 claims 2-3, 25648 claims 2-3); review A1 round 1, B1.
-- 25275 Report to the Labor Captain (goblins, Garrosh), 28496 Warchief's Command: Azshara! (boards),
-- 25648 Beyond Durotar (Gor).
-- Sourced: Wowhead: 25275 2011-06-01 (holding the board quest
-- greys out the goblin one, abandoning brings it back); 25648 2011-05-30 [+15] and 28496 2012-02-12 [+3] (board and
-- Beyond Durotar exclude each other, both ways); 28496 reply (Beyond Durotar alone opened Runaway Shredder!);
-- 28496 2012-09-04 [+6] (a Warchief's Command goes away once any chain of its zone is started, no level cap) and
-- 2010-11-29 [+3] (a player who already knows Azshara is not offered it: he goes on without it).
-- Not copied: TDB PrevQuestID 25267 on 28496 (it would make the Horde board goblin-only, against the comments by
-- other races). 25275 needs no PrevQuestID: 25267's NextQuestID 25275 already gates it (ObjectMgr dependent quests).
-- Not copied either: the TDBs' ExclusiveGroup 25275 and NextQuestID 14129 on 25275 / 28496. This core keeps
-- breadcrumbs apart by BreadcrumbForQuestId and logs an sql.sql error at every start for a breadcrumb that also has
-- a NextQuestID or an exclusive group (ObjectMgr::LoadQuests). What the group did after a hand-in is done by
-- conditions below.
-- Ours: 25648 as a breadcrumb like the other two (the TDBs have no row for it; the comments describe the exclusion),
-- the choice of the three quests that count as "a chain started", and that Grabbit offers 14129 to a player who walks in
-- without a breadcrumb. No source says he refused such a player; the TDBs' NextQuestID 14129 on 25275 / 28496 is the
-- only hint of a requirement, and as a requirement it locks out everyone who starts with Ag'tor's quests, 10 yd away.
-- Mechanism (this core's breadcrumbs, as 28493 -> 13612 in the Northern Barrens):
--  * BreadcrumbForQuestId 14129 and no NextQuestID: nothing is a "dependent previous quest" of 14129, which is a
--    walk-in (MinLevel 9, Horde).
--  * Player::SatisfyQuestBreadcrumbQuest: a breadcrumb is offered only while 14129 could be taken, so all three go
--    for good once 14129 is in the log or done, and none is offered while another is in the log (14129 is held back
--    then, next point): taking one hides the other two, abandoning it brings them back.
--    Known limit: 14129 has MinLevel 9, so Beyond Durotar (MinLevel 8) is not offered to a level 8 character until
--    he is 9. Honouring it would need 14129 at MinLevel 8 (not sourced) or a core change; left.
--  * Player::SatisfyQuestDependentBreadcrumbQuests: 14129 is not offered while a breadcrumb is in the log; the player
--    hands it in first (25275 / 28496 at Grabbit, 25648 at Ag'tor, both at the gate; none has an objective).
-- Idempotent: absolute UPDATEs; DELETE + INSERT.
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId` = 14129, `NextQuestID` = 0, `ExclusiveGroup` = 0 WHERE `ID` IN (25275, 28496, 25648);

-- Conditions (source 19: the quest is offered only while they hold).
--  * One breadcrumb is enough: once any of the three is rewarded the other two are no longer offered (the sources
--    describe the exclusion both ways; this is what the TDBs' exclusive group did after a hand-in). While one is in the
--    log the breadcrumb rule above already hides the others.
--  * The board quest also goes once one of Ag'tor's quests is started (2012-09-04). CONDITION_QUEST_NONE (14) is true
--    only for status NONE, so abandoning that quest brings the board quest back. Nothing depends on the board quest,
--    so this hides a pointer, never a chain.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` IN (25275, 28496, 25648);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`,
    `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`,
    `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 25275, 0, 0, 8, 0, 28496, 0, 0, 1, 0, 0, '', 'Report to the Labor Captain - Warchief''s Command: Azshara! not rewarded'),
(19, 0, 25275, 0, 0, 8, 0, 25648, 0, 0, 1, 0, 0, '', 'Report to the Labor Captain - Beyond Durotar not rewarded'),
(19, 0, 25648, 0, 0, 8, 0, 25275, 0, 0, 1, 0, 0, '', 'Beyond Durotar - Report to the Labor Captain not rewarded'),
(19, 0, 25648, 0, 0, 8, 0, 28496, 0, 0, 1, 0, 0, '', 'Beyond Durotar - Warchief''s Command: Azshara! not rewarded'),
(19, 0, 28496, 0, 0, 8, 0, 25275, 0, 0, 1, 0, 0, '', 'Warchief''s Command: Azshara! - Report to the Labor Captain not rewarded'),
(19, 0, 28496, 0, 0, 8, 0, 25648, 0, 0, 1, 0, 0, '', 'Warchief''s Command: Azshara! - Beyond Durotar not rewarded'),
(19, 0, 28496, 0, 0, 14, 0, 14117, 0, 0, 0, 0, 0, '', 'Warchief''s Command: Azshara! - The Eyes of Ashenvale not started'),
(19, 0, 28496, 0, 0, 14, 0, 14118, 0, 0, 0, 0, 0, '', 'Warchief''s Command: Azshara! - Venison for the Troops not started'),
(19, 0, 28496, 0, 0, 14, 0, 14127, 0, 0, 0, 0, 0, '', 'Warchief''s Command: Azshara! - Return of the Highborne? (orders) not started');

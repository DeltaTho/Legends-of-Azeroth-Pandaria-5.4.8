-- Arathi Highlands: The Stone Shards, Alliance (26341, Skuerto) and Horde (26909, Zaruk), become real breadcrumbs to The Princess Trapped
-- (26039, started at the Shards of Myzrael 138492, which also end both breadcrumbs), with quest_template_addon.BreadcrumbForQuestId
-- (2026_11_28_00). Sourced: breadcrumbs per Wowhead 26909 (2011-07-24 [+4] "A breadcrumb quest", 2013-05-27 [+8] "If you start
-- The Princess Trapped before you start this quest, it will become unavailable", 2020-02-20 "It's just a breadcrumb"), as decided in
-- 2026_11_25_60. Both TDBs say otherwise: BreadcrumbForQuestId 0, NextQuestID 26039 and ExclusiveGroup 26341 on both, so TrinityCore's
-- data makes The Princess Trapped require one of them.
--
-- Until now they were emulated (2026_11_25_60): NextQuestID 0 on both and a quest-accept condition "The Princess Trapped never taken"
-- (type 14). The conditions go; NextQuestID stays 0 (a breadcrumb must not also unlock its target) and RewardNextQuest 26039 stays.
--
-- Who is offered what, per state (the same for players and bots; one breadcrumb per faction):
--   nothing done           breadcrumb offered at Skuerto / Zaruk once The Princess Trapped could be taken (MinLevel 27, as the
--                          breadcrumbs), The Princess Trapped offered at the Shards.
--   breadcrumb in the log  The Princess Trapped NOT offered at the Shards (new: the condition allowed both); the Shards show the
--                          breadcrumb's "?", and handing it in offers The Princess Trapped at once (RewardNextQuest).
--   breadcrumb rewarded    The Princess Trapped offered at the Shards; the breadcrumb is not offered again.
--   target taken first     breadcrumb not offered (as with the condition); offered again if 26039 is abandoned.
--   target rewarded        breadcrumb not offered (as with the condition).
--   both in the log        (possible under the condition) the breadcrumb can still be handed in at the Shards, with its "?".
UPDATE `quest_template_addon` SET `BreadcrumbForQuestId` = 26039 WHERE `ID` IN (26341, 26909);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` IN (26341, 26909) AND `SourceId` = 0
    AND `ElseGroup` = 0 AND `ConditionTypeOrReference` = 14 AND `ConditionValue1` = 26039;

-- Azshara, Secret Lab: Need More Science (14424) is an optional breadcrumb to When Science Attacks (14308).
-- Section B4, dossier B05-secret-lab (14424 claim 1).
-- Sourced: Wowhead 2011-02-27 [+6] (14424 is no longer offered once When Science Attacks is done) and 2012-02-07 [+3]
-- (a player without the breadcrumb took When Science Attacks straight from the goblin at the lab); both TDBs have
-- Custer Clubnik 35088 as the only starter of 14424.
-- Not copied: the TDBs' PrevQuestID 14424 on 14308, which makes the breadcrumb compulsory against both comments.
-- Mechanism: quest_template_addon.BreadcrumbForQuestId (Player::SatisfyQuestBreadcrumbQuest): the breadcrumb is offered
-- only while its target can still be taken, and the target is held back while the breadcrumb is in the log. The loader
-- drops a NextQuestID / PrevQuestID link between the two with an error, so both are cleared. RewardNextQuest 14308
-- stays: Greely offers When Science Attacks at the turn-in.
UPDATE `quest_template_addon` SET `NextQuestID` = 0, `BreadcrumbForQuestId` = 14308 WHERE `ID` = 14424;
UPDATE `quest_template_addon` SET `PrevQuestID` = 0 WHERE `ID` = 14308;
-- Assistant Greely 36077 is the breadcrumb's ender; as a starter she sent the player to herself.
DELETE FROM `creature_queststarter` WHERE `id` = 36077 AND `quest` = 14424;

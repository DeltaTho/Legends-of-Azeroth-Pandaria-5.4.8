-- Kezan: Kaja'Cola (25473) only after both mine quests, and only from Foreman Dampwick (dossier KA, F-01 / F-02, KA-01 / KA-02).
--
-- Mop: 14069 Good Help is Hard to Find and 14075 Trouble in the Mines both name 25473 as NextQuestID with ExclusiveGroup 0, so
-- the first of them handed in satisfies 25473 (Player::SatisfyQuestDependentPreviousQuests: a dependent prev with group >= 0
-- counts alone) and 14069's RewardNextQuest auto-accepts it (flag 0x80000): 14075 becomes optional. Sassy Hardwrench also
-- offers 25473, a six-pack meant for herself.
-- Sourced: TDB 4.4.2 and TDB 12.1.0 (identical): ExclusiveGroup -14069 on 14069 and 14075 (both must be rewarded);
-- creature_queststarter 25473 = 34872 Foreman Dampwick only. The follow-up offer after a turn-in is checked with CanTakeQuest
-- (Player::RewardQuest), so 25473 is offered after the second of the two.
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-14069 WHERE `ID` IN (14069,14075);
DELETE FROM `creature_queststarter` WHERE `id`=34668 AND `quest`=25473;

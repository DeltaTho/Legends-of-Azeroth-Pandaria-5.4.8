-- Lost Isles (LI-Q2, dossier L4 A1/A2): quest order at Oomlot and Lost Peak.
-- Sourced: TDB 4.4.2 + 12.1.0 quest_template_addon (24937 after 24925 and 24929; 24952 after 24945 and 24946, group
-- -24945), wiki "previous" of 24937 / 24952, 24952's text ("you're going to need it for what's coming up").
-- Adapted to this core: Player::SatisfyQuestDependentPreviousQuests returns true at the first REWARDED dependent whose
-- ExclusiveGroup >= 0, and a quest's own positive PrevQuestID is one of its dependents (ObjectMgr::LoadQuests). So every
-- dependent of the gated quest sits in the negative ("all of") group, 24942 included (24952's PrevQuestID). TDB's +24925
-- would make 24925 / 24929 mutually exclusive here (SatisfyQuestExclusiveGroup), hence -24925.
-- A1: Oomlot Dealt With only after Free the Captives AND Send a Message (else the player reaches Lost Peak in phase 181).
UPDATE `quest_template_addon` SET `NextQuestID` = 24937, `ExclusiveGroup` = -24925 WHERE `ID` IN (24925, 24929);
-- A2: Rocket Boot Boost only after Zombies vs. Super Booster Rocket Boots, Three Little Pygmies AND Rockin' Powder.
UPDATE `quest_template_addon` SET `NextQuestID` = 24952, `ExclusiveGroup` = -24945 WHERE `ID` IN (24942, 24945, 24946);

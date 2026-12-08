-- Ashenvale, Silverwind Refuge chain order (fix round 1, orchestrator ruling): Tweedle's Tiny Package (13974) only after
-- Blastranaar! (13947) - wiki order, and Flooz's completion text "This stuff blew up Astranaar"; Mass Production (13977) only
-- after 13974 (wiki). Both TDBs and Wowhead's series have no prerequisite on either (dossier E): the ruling follows the
-- quest text. 13977 -> 13980 (PrevQuestID 13977) is unchanged; 13983 keeps no prerequisite.
UPDATE `quest_template_addon` SET `PrevQuestID`=13947 WHERE `ID`=13974;
UPDATE `quest_template_addon` SET `PrevQuestID`=13974 WHERE `ID`=13977;

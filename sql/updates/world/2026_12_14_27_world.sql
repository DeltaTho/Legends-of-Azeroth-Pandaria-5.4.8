-- Azshara: 14162 Report to Horzak is Grabbit's send-off after Arborcide. Section A1, dossier A3 (14162 claim 1).
-- Sourced: quest text (Grabbit sends the player on once the lumber and the gate are dealt with), the wiki's zone
-- progression (after Arborcide), Wowhead 14155 2011-11-18 [+3] ("Report to Horzak follows"); both TDBs list Grabbit
-- 35086 as the only starter. Neither TDB has a PrevQuestID: the link to 14155 is taken from the texts.
-- It ships now that the Rear Gate finale can be completed (2026_12_14_23 .. 26). 14165 Stone Cold keeps no
-- prerequisite (both TDBs, Wowhead; orchestrator ruling 2026-12-05), so most of the quarry stays open to a player who
-- skips the gate: Horzak still gives 14165 (then 14190, 14192, 14194), Fisk 14197. 14161 Basilisk Bashin' has
-- PrevQuestID 14162 (both TDBs) and so now needs the gate chain.
-- Idempotent: absolute UPDATE; DELETE.
UPDATE `quest_template_addon` SET `PrevQuestID` = 14155 WHERE `ID` = 14162;
DELETE FROM `creature_queststarter` WHERE `id` = 35091 AND `quest` = 14162;

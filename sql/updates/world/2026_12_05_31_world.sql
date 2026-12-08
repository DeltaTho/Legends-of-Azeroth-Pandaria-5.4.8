-- Stranglethorn Vale (Cape), Gurubashi Arena: the static wandering challenger goes (internal notes G.md H-H 43117 /
-- G-M; plan S2).
-- Gurubashi Arena Challenger 43117, guid 358635: level 1, friendly, wandering in the Battle Ring with curhealth 77490 - a sniffed copy
-- of a summoned challenger; stale-c: gone in retail. Nothing else references the guid (no per-guid SmartAI, formation, pool or
-- game_event rows; one creature_addon row).

DELETE FROM `creature_addon` WHERE `guid`=358635;
DELETE FROM `creature` WHERE `guid`=358635 AND `id`=43117;

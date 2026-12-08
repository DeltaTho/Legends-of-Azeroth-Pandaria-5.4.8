-- Lost Isles, 25251 Final Confrontation: Thrall and Gallywix are already fighting when the player arrives (dossier L6 E6b;
-- plan LI-C3).
--
-- Sourced: quest text and wiki ("Thrall is locked in combat with Gallywix"), comment 2014-08-05 ("Thrall there, fighting
-- him"). The C++ (npc_Prince) starts the sparring and keeps Gallywix above 90 % until a uniformed player comes.
-- Ours: Thrall never drops below 80 % to NPC damage (he spars without end and cannot die to Gallywix in the real fight
-- either). Apply after LI-Q2's 2026_12_12_71 (Thrall's SmartAI, defensive); independent of it.
DELETE FROM `creature_sparring_template` WHERE `creature_id` = 39594;
INSERT INTO `creature_sparring_template` (`creature_id`, `health_limit_pct`, `comment`) VALUES
(39594, 80, 'Thrall - spars with Trade Prince Gallywix at the Gallywix Docks (Final Confrontation), never falls');

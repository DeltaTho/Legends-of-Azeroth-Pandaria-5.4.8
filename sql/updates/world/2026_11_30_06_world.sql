-- Ashenvale, Warsong Labor Camp: Gorka 33421 has her sniffed quest invisibility and is gone from the camp once she has
-- ridden to her death in 13653 Crisis at Splintertree (dossier A F-A7; held hand-off of Northern Barrens; plan.md S1).
--
-- Sourced: both TDBs give her template the aura 65050 "Quest Invisibility 1" (invisibility type 7, 1000) and both spawn
--   her, i.e. the sniffing characters could see her; in 13653 she rides to the Mor'shan Rampart and dies there.
-- Ours / inferred: who sees her. 65051 "See Quest Invisibility 1" (the next spell id; detect type 7, 1000) for every
--   player in the Warsong Labor Camp (area 3177) whose 13653 is not taken, incomplete or failed (quest_end_status 41),
--   spell_area autocast. Once the ride has credited 13653 she is invisible to that player; abandoning the completed quest
--   brings her back. Nothing she starts or ends (13628 13640 13651 13653) is open once 13653 is complete: 13653 needs
--   13651, which needs 13640, which needs 13628. The ride option of npc_nb_gorka needs 13653 incomplete, inside her window.
--   65051 already has a spell_area row for area 484 (quest 25871); SpellInfo::CheckLocation accepts the aura where any row
--   fits, and no other type-7 quest invisibility stands in area 3177 (Astranaar's fire bunnies and Bolyun's camp are
--   elsewhere). The area reaches 80-100 yd around her.
-- Choice point: drop this file and she stands there for everybody, as before.

UPDATE `creature_template_addon` SET `auras` = '65050' WHERE `entry` = 33421;

DELETE FROM `spell_area` WHERE `spell` = 65051 AND `area` = 3177;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(65051, 3177, 0, 13653, 0, 0, 2, 1, 0, 41);

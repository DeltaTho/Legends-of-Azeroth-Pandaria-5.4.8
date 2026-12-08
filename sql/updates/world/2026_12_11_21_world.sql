-- Kezan: Liberate the Kaja'mite (14124) - the six Rebellious Trolls posed dead cannot be attacked or looted (dossier KB, KB-9;
-- plan R3: KP-5 sets their phaseMask separately).
--
-- Mop: spawns 230538 230539 230636 230637 230663 230664 (35294, spawn aura 29266 Permanent Feign Death, idle) carry
-- unit_flags 0, so the template's 32768 applies: faction 14, attackable, lootable - a "corpse" that fights back.
-- Ours (as the earlier zones' posed corpses): IMMUNE_TO_PC | IMMUNE_TO_NPC on the spawns, keeping the template's 32768
-- (a non-zero spawn value replaces the template's): 33536.
UPDATE `creature` SET `unit_flags`=33536 WHERE `guid` IN (230538,230539,230636,230637,230663,230664) AND `id`=35294;

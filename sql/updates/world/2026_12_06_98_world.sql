-- DB/Stranglethorn Vale: Crank Fizzlebub shows no empty quest marker
-- Sourced: both TDBs (12.1.0 and 4.4.2) give Crank Fizzlebub 2498 npcflag 0; mop adds QUESTGIVER (2). He starts no quest and
-- only ends 1127 Fool's Stout, which has no starter (retired), so the flag only drew an empty "!"/"?" over him in Booty Bay.
-- (Stranglethorn coverage audit 2026-11-23, item 2.3; dossier G.)
UPDATE `creature_template` SET `npcflag` = 0 WHERE `entry` = 2498;

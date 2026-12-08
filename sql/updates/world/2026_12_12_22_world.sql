-- Lost Isles: quest givers neither TDB nor Wowhead MoP Classic has (dossier L1 F3).
--
-- 14031 Capturing the Unknown: Foreman Dampwick only (Wowhead "Start: Foreman Dampwick"; both TDBs [35769]); Sassy also offered it.
-- 14233 Orcs Can Write?: the Dead Orc Scout only (Wowhead "Start: Dead Orc Scout"; both TDBs [35837]); Sassy also offered it at
--   the hub, so the cave and its pygmy guard could be skipped.
-- 14248 Help Wanted: Sassy only (Wowhead "Start: Sassy"; both TDBs [35650]); Dampwick, its ender, also offered it.
-- Every quest keeps a giver: 14031 Dampwick 35769, 14233 Dead Orc Scout 35837, 14248 Sassy 35650 (all in phase mask 2/6).
DELETE FROM `creature_queststarter` WHERE (`id`, `quest`) IN ((35650, 14031), (35650, 14233), (35769, 14248));

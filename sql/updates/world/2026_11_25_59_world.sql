-- Faldir's Cove: remove the six Blackwater Deckhands (2636) on and below the deck of the Maiden's Folly wreck site. They are the pre-Cataclysm
-- crew: neither TDB 4.4.2 nor TDB 12.1.0 spawns 2636 anywhere, and the 4.x/5.x Wowhead comments that list who stands at the cove (2011-10-22,
-- 2013-11-26: Shakes, Nilzlix, Moishe, Draxlegauge, Steelgut) name no deckhand; the one that does is from 2008. Sourced. No quest, script,
-- formation, pool, SmartAI or addon row uses these spawns; the template stays (Death From Below's flag change on it, 2026_11_07_77, is harmless).
DELETE FROM `creature` WHERE `id` = 2636 AND `guid` IN (161162,161294,161295,161296,161299,161350);

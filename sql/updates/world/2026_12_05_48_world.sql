-- Booty Bay attack: the Wild Shore fleet is empty while a player is in the attack phase (Q1 A, pending; default hide).
--
-- Sourced: "Fleet Master Firallon and/or The Crimson Veil will still appear at their old location but will phase out when you get
-- there" (2012-05-19 [+33]); Duncan "no where to be found" when phased; "the Bloodsail ship behind Booty Bay is also PHASED! no one is
-- in the ship" (2011-04-10). The 61 creatures in areas 1757-1759 (The Crimson Veil, The Riptide, The Damsel's Luck: Firallon,
-- Ironpatch, Duncan, Keelhaul, Garr Salthoof, Brutus, Dead-Eye, Ol' Blasty, Long John / Enormous Shawn / Wailing Mary, Harry /
-- Gary / Gurlgrl, deckhands, swabbies, corsairs, buzzards) go to phaseMask 4: shown by definition (5287,2) / (5339,2) to everyone
-- outside the attack (previous file), hidden in the attack (mask 3). The ships' objects (charts, chests, barrels, mops) stay.
-- Quests: every fleet giver / ender belongs to the Bloodsail chain that the attack needs done (26631-26650 -> 26662-26664 -> 26665
-- -> 26678), except the old Bloodsail quests 1036 / 4621 / 9272. In the attack S8's phase-2 Firallon (guid 3157200, entry 2546)
-- gives and ends 4621 / 9272 and ends 1036, and Bruce (S2's F2-J) gives 1036. SHIPS ONLY WITH S8's 3157200 (G4).
UPDATE `creature` SET `phaseMask`=4 WHERE `map`=0 AND `areaId` IN (1757,1758,1759)
  AND `id` IN (2546,2547,4505,4506,43556,43562,43636,43660,44179,2545,2548,2549,43661,43853,44178,2551,43659,44182)
  AND `guid` IN (
  183971,183972,183973,183978,183979,183980,183981,183983,183984,183985,183986,183987,184031,184033,184034,184035,184036,184037,184038,184039,
  184040,184041,184042,184043,184044,184045,184046,184047,184048,184049,184050,184051,184052,184115,184116,184117,184118,184119,184120,184121,
  184122,184123,184124,184158,184159,184160,184161,184432,184454,184603,184604,184606,184609,184610,184612,184613,184614,184615,184617,184618,
  184619);

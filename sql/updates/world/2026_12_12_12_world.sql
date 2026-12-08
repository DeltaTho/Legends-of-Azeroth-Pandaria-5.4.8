-- The Lost Isles, 24868 Surrender or Else!: the static Faceless of the Deep leaves the players' phases. L3 H1 option (a), plan R2.
-- 233496 (mask 14336 = 180+181+182, z 8.44, faction 14, SmartAI) stands on the event spot: it pulls players (IMMUNE_TO_PC is
-- dropped on entering combat), can be killed before Ace's scene - which completes the quest - doubles the Faceless the script
-- summons (zone_lost_isles.cpp, loi_npc_crack: SummonCreature 38448 at 131.56 1938.32 10.6) and stays hostile in 181 / 182
-- after the hand-in. Retail has him in phase 180 only, 10.9 yd lower (z -2.43, "appears from below").
-- Option (a) of the dossier: retire the static from every player mask (phaseMask 1, like the other retired sniff copies of
-- this zone) and show his Void Zone 38450 in 180 (2026_12_12_02 gives 233497 mask 2048). The scripted summon is the only
-- Faceless: one fight, no free kill.
-- Plan R2 prefers option (b) - the static as the submerged scene actor - IF LI-C2's scene (L3 B1) uses it. LI-C2 runs after
-- this section; if it does, its own SQL sets this row to mask 2048, z -2.43 (TDB 392856) and makes it passive until Ace calls.
-- Without that script the row would only move the free kill under water, so (a) ships here.
-- Sourced: the retail phase and height (TDB 12.1.0 / 4.4.2). Ours: hiding the row rather than deleting it.
-- Idempotent: absolute UPDATE by guid AND id.

UPDATE `creature` SET `phaseMask` = 1 WHERE `guid` = 233496 AND `id` = 38448 AND `phaseMask` IN (1, 14336);

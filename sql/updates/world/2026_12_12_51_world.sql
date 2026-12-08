-- Lost Isles (LI-Q2): quest givers no source has (dossiers L4 A3, L5 F3, L6 F1 / F7).
-- Sourced: TDB 4.4.2 + 12.1.0 creature_queststarter and the Wowhead quest pins list only the giver kept below.
-- 24924 Oomlot Village: Sassy only (Izzy is its ender).            24937 Oomlot Dealt With: Izzy only (Sassy is its ender).
-- 24940 Up the Volcano: Sassy only (Coach is its ender).           24952 Rocket Boot Boost: Coach only (Hobart is its ender;
--   taken from Hobart in the caldera the boots cannot be used: the spell needs Coach's focus object).
-- 25100 Let's Ride: Kilag only (Slinky at Sky Falls let a player skip the ride).
-- 25125 Light at the End of the Tunnel: Greely only (the cart is its ender).
-- 25184 Wild Mine Cart Ride: the Mine Cart only. Taken from Greely 375827 no cart is summoned (only the cart's script
--   summons it on accept) and the cart then offers nothing: the quest could not be completed until abandoned.
-- 25213 The Slave Pits: Greely only (Sassy is its ender).
-- Every quest keeps a giver in every state (walked in LI-Q2.md).
DELETE FROM `creature_queststarter` WHERE (`id`, `quest`) IN ((38647, 24924), (38387, 24937), (38738, 24940), (38120, 24952),
  (38517, 25100), (39341, 25125), (38124, 25184), (38387, 25213));

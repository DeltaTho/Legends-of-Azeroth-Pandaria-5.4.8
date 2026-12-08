-- Lost Isles (LI-Q2, coverage list / L6 H7): the Southsea Mercenaries in the Slave Pits are not fought.
-- What the player sees: the 19 Southsea Mercenaries 39449 in the Slave Pits stand as guards that cannot be targeted; the
-- Orc Battlesworn LI-P makes visible in phase 184 beside them no longer fight them, and players are not pulled.
-- Sourced: TDB 4.4.2 and 12.1.0 creature_template 39449 both IMMUNE_TO_PC | IMMUNE_TO_NPC | NOT_SELECTABLE (12.1.0 also
-- STUNNED, not taken: 4.4.2 lacks it). The 2010 comments about killing pirates for cage keys predate both.
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 256 | 512 | 33554432 WHERE `entry` = 39449;

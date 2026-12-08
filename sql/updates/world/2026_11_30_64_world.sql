-- Ashenvale (Horde), S6 fix round 2: Innkeeper Duras 43606 at Zoram'gar immune to players as both TDBs (coverage audit).
-- Sourced: TDB 12.1.0 and 4.4.2 both unit_flags 768 (IMMUNE_TO_PC | IMMUNE_TO_NPC); mop 512 (IMMUNE_TO_NPC only), so Alliance
--   players could kill the innkeeper. His one spawn (239963) has no own unit_flags.
UPDATE `creature_template` SET `unit_flags`=`unit_flags`|256 WHERE `entry`=43606;

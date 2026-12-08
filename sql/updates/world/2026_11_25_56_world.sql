-- The Princess Trapped (26039): Drywhisker Digger no longer spawns with UNIT_FLAG_FLEEING (0x800000) in its template. Sourced: unit_flags 0 in
-- TDB 4.4.2 and 12.1.0. It is a runtime state the core sets and clears itself while a creature flees (the kobolds' SmartAI flee at 15/30 %).
UPDATE `creature_template` SET `unit_flags` = 0 WHERE `entry` = 2574;

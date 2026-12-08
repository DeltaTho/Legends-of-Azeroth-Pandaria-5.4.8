-- Azshara, 14480 Extermination: the Spitelash Enchantress 7886 channels Arcane Missiles 34446 (5 s, one bolt 34447 a
-- second), as both TDBs (7886,0,0: cast 34446). The local row cast the single triggered bolt 34447 every 3.4-4.7 s.
-- Sourced: both TDBs. Sets AIName itself (the row is SmartAI).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 7886 AND `ScriptName` = '';
UPDATE `smart_scripts` SET `action_param1` = 34446,
  `comment` = 'Spitelash Enchantress - In Combat - Cast ''Arcane Missiles'''
WHERE `entryorguid` = 7886 AND `source_type` = 0 AND `id` = 0 AND `action_type` = 11;

-- Ashenvale, The Essence of Aku'Mai (26890): every Sapphire of Aku'Mai cluster gives 2-5 sapphires. Sourced: both TDBs give
-- all three cluster templates (178184 178185 178186) one loot table, 16784 x2-5; comment 2010-11-27 [+10] "2 or 4 every
-- time ... can also drop 5". mop had 2-5 on 178184 only and 1 on the other two. (The template addon flags 4 the dossier asked
-- for are already set on all three.)
UPDATE `gameobject_loot_template` SET `mincountOrRef`=2, `maxcount`=5 WHERE `entry` IN (178185,178186) AND `item`=16784;

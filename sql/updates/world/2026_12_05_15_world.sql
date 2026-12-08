-- Northern Stranglethorn: Drizzlik's skins and Page 14 at the rates the sources give.
--
-- Supply and Demand 26343 / Some Assembly Required 26344: Large River Crocolisk Skin 4053 from River Crocolisk 1150 at 26 % and
--   Snapjaw Crocolisk Skin 4104 from Snapjaw Crocolisk 1152 at 31 % in mop, 38 % in both TDBs: the less grindy 38 (not certain).
-- The Green Hills of Stranglethorn 26269: Page 14 (57990) is rolled by 105 Stranglethorn creatures at 0.0006-9.65 % (Wowhead's
--   diluted figures; neither TDB has a row). Comments: it drops "from almost any Stranglethorn mob" within 1-10 kills
--   (2010-11-26 [+8], 2011-01-26 [+40], 2012-06-07 [+5], 2012-10-25 [+4], 2014-06-16 [+1] "about 95 %"). Not certain: the less
--   grindy 100 (quest drop, so it stops after the one page). Every one of the 105 entries spawns only in the Stranglethorn zones.
UPDATE `creature_loot_template` SET `ChanceOrQuestChance`=-38 WHERE `entry`=1150 AND `item`=4053;
UPDATE `creature_loot_template` SET `ChanceOrQuestChance`=-38 WHERE `entry`=1152 AND `item`=4104;
UPDATE `creature_loot_template` SET `ChanceOrQuestChance`=-100 WHERE `item`=57990;
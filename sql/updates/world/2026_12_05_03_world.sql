-- Northern Stranglethorn: Bloodscalp quest drops as both TDBs (less grindy, and both agree).
--
-- Bloodscalp Insight 9436 / 26742: Bloodscalp Totem 23679 from Bloodscalp Shaman 697 at 25 % in mop, 100 % (quest drop) in TDB
--   4.4.2 and 12.1.0. Comments split ("dropped on my second Shaman" 2010-12-18 [+4], "third respawn" 2011-05-13 [+4], "not 100%"
--   2011-01-30 [+8]); not certain, so the less grindy value: 100.
-- Hunt for Yenniku 26298: Bloodscalp Tusk 3901 at 50 % in mop on the nine Bloodscalp entries both TDBs list at 80 %: 80. The two
--   entries the TDBs do not list (694 Axe Thrower, 702 Scavenger) keep mop's 50 %.
-- Headhunting 26299: Shrunken Head 1532 1-3 at 100 % only from Bloodscalp Headhunter 671 in mop; both TDBs also from Berserker 597
--   and Witch Doctor 660 at 100 %, 1-3 ("drop 4-5 at a time", 2011-04-19 [+5]).
UPDATE `creature_loot_template` SET `ChanceOrQuestChance`=-100 WHERE `entry`=697 AND `item`=23679;
UPDATE `creature_loot_template` SET `ChanceOrQuestChance`=-80 WHERE `item`=3901 AND `entry` IN (587,588,595,597,660,671,697,699,701);
DELETE FROM `creature_loot_template` WHERE `item`=1532 AND `entry` IN (597,660);
INSERT INTO `creature_loot_template` (`entry`,`item`,`ChanceOrQuestChance`,`groupid`,`mincountOrRef`,`maxcount`) VALUES
(597,1532,-100,0,1,3),
(660,1532,-100,0,1,3);

-- Tender Strider Meat 33009 (11129 Kyle's Gone Missing!) and junk quest-item loot rows (dossier B F7, F8).
-- Sourced: F7 quest drop 50 % from Adult / Elder Plainstrider 2956 / 2957 and Mazzranache 3068 in both TDBs (mop 10 %);
-- Wowhead 2008-03-12 [+105], 2009-05-04 [+10], 2011-01-20 [+2], 2011-07-19 [+11] describe a frequent drop ("5 tops").
-- F8: positive-chance rows of the quest items 4805 / 4819 / 33009 on unrelated mobs are Wowhead noise (0.0052-0.0762 %), in
-- neither TDB; positive chance means they drop without the quest.
-- Ours: nothing. Not touched: the same junk row 4819 on Talrendis Scout 35095 (Ashenvale, another session's zone): hand-off.
UPDATE `creature_loot_template` SET `ChanceOrQuestChance`=-50 WHERE `item`=33009 AND `entry` IN (2956,2957,3068);
DELETE FROM `creature_loot_template` WHERE (`item`=4805 AND `entry` IN (36845,37062))
  OR (`item`=4819 AND `entry` IN (36832,36845,37062)) OR (`item`=33009 AND `entry` IN (36827,36845));

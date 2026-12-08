-- Ashenvale (Horde) S3 (dossier C 6546/6547). Sourced: wiki (removed 4.0.3a), TDB 12.1.0 disables, both TDBs' outrider spot.
-- 6546 Warsong Outrider Update / 6547 Warsong Scout Update: removed in 4.0.3a (wiki both pages; comment 2012-05-26 [+8]);
-- TDB 12.1.0 disables 6543 and 6547; 6546 needs 6543 in the log (PrevQuestID -6543), which nothing starts. Retire both.
DELETE FROM `disables` WHERE `sourceType`=1 AND `entry` IN (6546,6547);
INSERT INTO `disables` (`sourceType`,`entry`,`flags`,`params_0`,`params_1`,`comment`) VALUES
(1,6546,0,'','','Deprecated quest: Warsong Outrider Update (removed 4.0.3a)'),
(1,6547,0,'','','Deprecated quest: Warsong Scout Update (removed 4.0.3a)');
-- Warsong Outrider 12864: the sniffed spot (both TDBs) is 600 yd from mop's
UPDATE `creature` SET `position_x`=2776.79,`position_y`=-3392.93,`position_z`=120.945,`orientation`=2.05627 WHERE `guid`=237740 AND `id`=12864;

-- Ashenvale, 13842 Dread Head Redemption: Durak 33760 no longer despawns himself for five minutes when a player starts the
-- scene (dossier B A-req-5, agreed by A; plan.md S1 "drop the 13842 despawn of 33760").
--
-- Why: 33760 is the normal-state Durak of everybody: ender of 13751 13797 13803, starter of 13797 13798 13805, and the
--   lost-disguise option of 13798. His gossip script (credit 44416, summon the scene's Durak 44414, despawn self) took him
--   away from all of them for his 300 s respawn each time one player ran the scene, and the starting player could not
--   retry before that either.
-- Ours: he stays; the scene's Durak 44414 steps out of him (two Duraks for the ~30 s until the summon has walked off and
--   transformed). The option is hidden, and the script does nothing, while a living 44414 is within 100 yd (the despawn
--   was also what kept a second click from summoning a second one): one scene at a time, as when he was gone, but for
--   about a minute instead of five. Choice point: the 100 yd in the two condition rows.

UPDATE `smart_scripts` SET `link` = 0 WHERE `entryorguid` = 33760 AND `source_type` = 0 AND `id` = 2;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 33760 AND `source_type` = 0 AND `id` = 3 AND `action_type` = 41;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10396 AND `SourceEntry` = 0 AND `ConditionTypeOrReference` = 29;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 33760 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 10396, 0, 0, 0, 29, 0, 44414, 100, 0, 1, 0, 0, '', 'Durak - Dread Head Redemption option not while the scene''s Durak 44414 is out'),
(22, 1, 33760, 0, 0, 29, 1, 44414, 100, 0, 1, 0, 0, '', 'Durak - start the Dread Head Redemption scene only when no Durak 44414 is out');

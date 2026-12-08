-- Ashenvale (Horde): the Thunder Peak chain in order. 13879 Thunder Peak after 13947 Blastranaar! (ruling R4: the quest text
-- "Congratulations on your victorious assault on Astranaar", comments 2014-05-30 [+7], 2010-11-28; neither TDB has a
-- prerequisite, so the link itself is ours). 13880 Hot Lava and 13884 Put Out The Fire after Thunder Peak (Horde) or Go With
-- The Flow 13877 (Alliance); 13888 Vortex after both (comments 2010-11-27 [+7] x2, 2010-12-05, 2014-05-30; wiki "previous").
-- Accept conditions (type 8, positive): with ConditionValue3 0 the other faction's row is simply false (ConditionMgr ~231-244),
-- which is what an OR of the two faction quests needs; PrevQuestID could not express it (dossier F, F-1).
-- 13879 had no quest_template_addon row; the upsert keeps any other column another file may set.
INSERT INTO `quest_template_addon` (`ID`,`PrevQuestID`) VALUES (13879,13947) ON DUPLICATE KEY UPDATE `PrevQuestID`=13947;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry` IN (13880,13884,13888);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,13880,0,0,8,0,13879,0,0,0,0,0,'','Hot Lava - available after Thunder Peak (Horde) rewarded'),
(19,0,13880,0,1,8,0,13877,0,0,0,0,0,'','Hot Lava - or after Go With The Flow (Alliance) rewarded'),
(19,0,13884,0,0,8,0,13879,0,0,0,0,0,'','Put Out The Fire - available after Thunder Peak (Horde) rewarded'),
(19,0,13884,0,1,8,0,13877,0,0,0,0,0,'','Put Out The Fire - or after Go With The Flow (Alliance) rewarded'),
(19,0,13888,0,0,8,0,13880,0,0,0,0,0,'','Vortex (H) - Hot Lava rewarded'),
(19,0,13888,0,0,8,0,13884,0,0,0,0,0,'','Vortex (H) - and Put Out The Fire rewarded');

-- Lost Isles: only a player on It's a Town-In-A-Box can set off the plunger (dossier L2 F10, 14245).
--
-- GO 201938 (type 22, phase 1024) makes its user cast 68938 "Town-In-A-Box Plunger - Cover" (launch + parachute + phase 2048 +
-- credit 38024). Anyone in phase 1024 - a player who had handed in 14244 but not taken 14245 - could launch himself into the
-- town phase without the quest. Condition source 17 is checked in Spell::CheckCast (ConditionTarget 0 = the caster = the user).
-- Ours: the condition (status incomplete: once the plunger has credited him the quest is complete and the plunger refuses).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceEntry` = 68938;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,68938,0,0,9,0,14245,0,0,0,0,0,'','Town-In-A-Box Plunger - Cover: only with It''s a Town-In-A-Box in the log, incomplete');

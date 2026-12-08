-- Lost Isles (LI-Q2, review round 1 M7): Blastshadow's Soulstone works only on his corpse.
-- Sourced: comment 2010-12-10 [+71] ("target his corpse and use the soulstone"). mop_world already had this row
-- (17/73702 CONDITION_ALIVE negated on the target, ElseGroup 0 with 65's entry row, so both must hold); it is re-written
-- here so the rule has an owner in this file set and survives any later rewrite of 73702's conditions.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceEntry` = 73702 AND `ConditionTypeOrReference` = 36;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,73702,0,0,36,1,0,0,0,1,0,0,'','Blastshadow''s Soulstone - only on a dead target (his corpse)');

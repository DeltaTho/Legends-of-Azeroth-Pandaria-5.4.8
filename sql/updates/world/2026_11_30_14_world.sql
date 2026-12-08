-- Ashenvale, 13798 Rain of Destruction: Throw Accursed Ore (64074, item 45598) works only in imp form.
-- Ours (the sources only say the ore is used while disguised). Without the disguise the player is back in phaseMask 1; the
-- projectile bunny 33965 he summons copies his mask and would kill the default-phase level 35 Raging Ancients 33688 (they carry
-- the same "data 1 -> die" SmartAI as the attack-phase 33912), and anything later placed in mask 1 with the same handlers. Condition target 0 of a spell source is the caster.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=64074;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,64074,0,0,1,0,63704,0,0,0,0,0,'','Throw Accursed Ore - only while wearing Imp Disguise');

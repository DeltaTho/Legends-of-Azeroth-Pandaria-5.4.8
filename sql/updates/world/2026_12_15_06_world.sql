-- Azshara, quest 14340 Dressed to Impress: only Sorata gives it, and only a player wearing the hat is credited.
-- Sourced: wiki Dressed_to_Impress: start = Sorata Firespinner; objective "Approach Archmage Xylem while wearing your
--          Wizard Hat" (the hat 49201 has the on-equip aura 68531). Both TDBs: starter 36210 only.
-- mop: the Image of Archmage Xylem 35187 (the ender) also started it, and his aura 68543 force-casts the credit
--      68536 -> 68537 on everyone within 25 yd, hat or not, quest or not (EffectQuestComplete completes a quest the
--      player could take).
-- Ours: the two conditions (no TDB has them; the DBC gives the hat aura no other use).
DELETE FROM `creature_queststarter` WHERE `id`=35187 AND `quest`=14340;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=68536;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,
 `ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,68536,0,0,1,0,68531,0,0,0,0,0,'','Dressed to Impress Credit Force Cast - target wears the Dingy Wizard Hat (aura 68531)'),
(13,1,68536,0,0,9,0,14340,0,0,0,0,0,'','Dressed to Impress Credit Force Cast - target has quest 14340 in progress');

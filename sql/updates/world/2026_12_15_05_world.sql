-- Azshara, Sorata Firespinner 36210: the Bilgewater Harbor copy is hidden until Farewell, Minnow 14392.
-- mop has two copies: 244276 Ruins of Nordressa (TDB 283754; ends Wash Out 14345, starts Dressed to Impress 14340) and
-- 572204 Bilgewater Harbor (in no TDB; the Farewell, Minnow ender: wiki, TDB POI at 3543,-6310). Both were always
-- visible, so the harbor copy ended 14345 and offered 14340 there and the Nordressa trip could be skipped.
-- Ours (no sniffed phase): the harbor copy shows only once 14392 is taken, complete or rewarded (mask 2|8|64 = 74; the
-- quest has no objectives, so it is COMPLETE from accept). Phase 127 "Blank Phase" (Phase.dbc flags 0, granted by no
-- spell, unused in mop_world), zone-wide so she is seen from outside her area. The Nordressa copy stays visible.
-- Not added: aura 78718 on 244276 (both TDBs): nothing in Azshara detects invisibility type 16, it would hide her.
UPDATE `creature` SET `phaseId`=127 WHERE `guid`=572204 AND `id`=36210;
DELETE FROM `phase_area` WHERE `AreaId`=16 AND `PhaseId`=127;
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES (16,127,'Azshara - Sorata in Bilgewater Harbor (Farewell, Minnow)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND `SourceGroup`=127 AND `SourceEntry`=16;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,
 `ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`)
VALUES (26,127,16,0,0,47,0,14392,74,0,0,0,0,'','Azshara phase 127 - Farewell, Minnow taken, complete or rewarded');

-- Azshara, Storm Cliffs: the Artillery Signals (item 49042 x5) that Mortar the Point (14258) rewards did nothing.
-- Ships with npc_azshara_mortar_barrage (zone_azshara_a2.cpp).
-- Sourced: 14258's completion text "Use these markers to call in an artillery strike anywhere on the cliffs, and I'll
-- splatter the whole area with fiery hurt"; spell texts 67923 "Call in an artillery strike at the target area", 67916
-- "Throws a mortar shell at a random location on the nearby ground", 67928 "An explosive shell pounds the target".
-- Chain (DBC): item 49042 -> 67923 Target Mortar Barrage (ground target, 60 yd, AreaGroup 2632 = Storm Cliffs 4827 only,
-- 25 s ground marker) -> 67914 Summon Mortar bunny (35761, wild, 60 s) -> the bunny had no AI in any database. Its
-- missing step is 67916 Mortar Missile (lands within 5 yd of the bunny) -> 67928 Mortar Damage (400, 12 yd,
-- TARGET_UNIT_DEST_AREA_ENTRY). An ENTRY target without conditions falls back to every unit in range, players and
-- goblins too, so 67928 gets its list here.
-- Ours: the list itself (the Spitelash of the cliffs and the Seacallers' Shipwrecker), and in the script the rhythm,
-- the 25 s length (that of the ground marker) and the shells counting as the caller's own damage.
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_azshara_mortar_barrage' WHERE `entry` = 35761;
-- The bunny has two displays, 328 (a rabbit) and 27823 (invisible), both with Probability 1, and the core picks by
-- weight (CreatureTemplate::GetRandomValidModel): every other barrage had a rabbit standing in the shells. Both TDBs
-- have Probability 0 on 328 and flags_extra 0.
UPDATE `creature_template_model` SET `Probability` = 0 WHERE `CreatureID` = 35761 AND `Idx` = 0 AND `CreatureDisplayID` = 328;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 67928;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,67928,0,0,31,0,3,35831,0,0,0,0,'','Mortar Damage - Spitelash Stormfury'),
(13,1,67928,0,1,31,0,3,35832,0,0,0,0,'','Mortar Damage - Spitelash Seacaller'),
(13,1,67928,0,2,31,0,3,35833,0,0,0,0,'','Mortar Damage - Spitelash Priestess'),
(13,1,67928,0,3,31,0,3,36989,0,0,0,0,'','Mortar Damage - Spitelash Invader'),
(13,1,67928,0,4,31,0,3,35835,0,0,0,0,'','Mortar Damage - Shipwrecker');

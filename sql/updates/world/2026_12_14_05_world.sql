-- Bilgewater Harbor class trainers: the own-class greeting only for that class.
-- Menus 12048 (Bamm Megabomb 49894, hunter; also Dankin Farsnipe 45713), 12052 (Maxx Avalanche 49900, shaman; also
-- Environmental Engineer Linza 45718) and 12532 (Warrior-Matic NX-01 49902, warrior) each have two npc_text rows and
-- had no condition. Player::GetGossipTextId keeps the last row whose conditions pass, so everyone was greeted as a
-- member of the class: a mage read "Warrior-Matic NX-01 online. Please insert coins for training."
--   12048: 16878 "No offense, but you don't look like you could shoot..." (others) / 16879 "Yo. Up for a little target
--          practice?" (hunters)
--   12052: 16886 "You need somethin'? Too bad. I got nothin' for ya, $c." (others) / 16887 "Controlling the Elements
--          for Fun and Profit..." (shamans)
--   12532: 15000 "...is currently offline." (others) / 15001 "...online. Please insert coins for training." (warriors)
-- Sourced: which text is for whom follows from the texts and the trainers' trainer_class; the pattern is the TDBs'
-- two-text class trainer menus (CONDITION_CLASS 15 on both texts). Ours: the other-class row is the same mask negated
-- instead of the TDBs' complement masks, which leave out monks.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` IN (12048, 12052, 12532)
  AND `SourceEntry` IN (16878, 16879, 16886, 16887, 15000, 15001);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,12048,16879,0,0,15,0,4,0,0,0,0,0,'','Hunter trainer menu 12048 - hunter greeting for hunters only'),
(14,12048,16878,0,0,15,0,4,0,0,1,0,0,'','Hunter trainer menu 12048 - other-class greeting for non-hunters'),
(14,12052,16887,0,0,15,0,64,0,0,0,0,0,'','Shaman trainer menu 12052 - shaman greeting for shamans only'),
(14,12052,16886,0,0,15,0,64,0,0,1,0,0,'','Shaman trainer menu 12052 - other-class greeting for non-shamans'),
(14,12532,15001,0,0,15,0,1,0,0,0,0,0,'','Warrior-Matic NX-01 - "online" for warriors only'),
(14,12532,15000,0,0,15,0,1,0,0,1,0,0,'','Warrior-Matic NX-01 - "offline" for non-warriors');

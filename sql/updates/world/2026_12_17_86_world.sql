-- Azshara, Bilgewater Harbor: Grit of the Gob Squad carries his Oil Canister.
-- Section E, dossier E (cluster "Grit 36972 / Oil Canister 36787"), draft E-visibility D3; consistency ruling 5.
--
-- What the player sees: Grit 36972 (one spawn, 194751, moved onto the sniffed spot by 2026_12_14_01) has an Oil
-- Canister (Small) 36787 on his back. Before, three Grits each had a canister standing as a separate spawn at their
-- feet; section F retired the doubles and the three static canisters (2026_12_14_01), which left him without one.
-- Sourced: both TDBs, vehicle_template_accessory (36972, 36787, seat 0, minion 1, summon type 5); Grit is VehicleId
-- 547 with the one seat 6426; the single canister spawn in the TDBs is that passenger as sniffed. TDB 4.4.2 also has
-- the boarding row npc_spellclick_spells (36972, 46598).
-- Ours: cast_flags 1 on that row (the TDB has 0, with which Grit would cast the ride spell on himself and the
-- canister would never sit down: in this core an accessory boards through Unit::HandleSpellClick and is unsummoned
-- if no row is usable), and the condition that only the canister may board, as 2026_12_14_01 does for the Skychaser
-- Hippogryph. Not seen in game: how the canister sits on him.
-- No static canister is deleted here: none is left after 2026_12_14_01 (0 rows of 36787).
-- Idempotent: DELETE + INSERT.

DELETE FROM `vehicle_template_accessory` WHERE `entry` = 36972 AND `seat_id` = 0;
INSERT INTO `vehicle_template_accessory` (`entry`,`accessory_entry`,`seat_id`,`minion`,`description`,`summontype`,`summontimer`) VALUES
(36972,36787,0,1,'Grit - Oil Canister (Small)',5,0);

DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 36972 AND `spell_id` = 46598;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES
(36972,46598,1,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 36972 AND `SourceEntry` = 46598;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,36972,46598,0,0,31,0,3,36787,0,0,0,0,'','Grit: only his Oil Canister may ride him');

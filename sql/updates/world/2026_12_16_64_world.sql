-- Azshara, Blacken the Skies (24430): the Valormok Wind Rider is scripted, the Grounded Wind Rider stays where it is.
-- Section C3, dossier C7-valormok-offensive (24430 claims 2, 9, 12; findings F1 and F3).
-- Ships with src/server/scripts/Kalimdor/zone_azshara_c3.cpp (npc_azshara_valormok_wind_rider); needs a restart, not a reload.
--
-- Grounded Wind Rider 36900 (beside Jr. Bombardier Hackel). Its click casts Mounting 69328, which summons a Valormok Wind
-- Rider 36793 in front of the clicker and seats the clicker on it (SummonProperties 161 is a vehicle summon:
-- Spell::EffectSummonType). The three SmartAI rows on top of that
--   0  cross-cast Ride Vehicle on "the closest 36793 within 5 yd of 36900": the clicker already sits on his own; with two
--      players at the pad the closest one could be the other player's
--   1  Set Data 0 1 on that wind rider (flight aura): now done by the wind rider's script when its pilot is seated
--   2  despawn 36900: it was gone for its 300 s respawn after every click, so the next player, or the same one after a
--      glaive, found no mount (both TDBs spawn it permanently; Wowhead 2011-05-13 "you can go back and get a new mount")
-- go. AIName stays SmartAI with no rows: a spellclick creature without an AI gets NullCreatureAI and could no longer run
-- to the grunts' help as Wowhead 2012-09-16 saw it do.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36900;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36900 AND `source_type` = 0;

-- Mounting 69328 effect 1 is a dummy on every unit of "an entry" within 10 yd of the clicker, and nothing named the entry:
-- it landed on whoever stood at the pad. Ours (the reading, no source): it is meant for the Grounded Wind Rider.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 69328;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,2,69328,0,0,31,0,3,36900,0,0,0,0,'','Mounting (effect 1, dummy) - only the Grounded Wind Rider');

-- Valormok Wind Rider 36793: C++ (a seat that steers charms the vehicle, and only a VehicleAI survives that).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36793 AND `source_type` = 0;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_azshara_valormok_wind_rider' WHERE `entry` = 36793;

-- Ours: nobody but the summoner rides. The spellclick row (neither TDB has it) let any player click himself into the
-- bombardier's seat of somebody else's wind rider, to fall when its pilot left.
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 36793;

-- broadcast_text 44533, said to the pilot when he leaves Talrendis Point. Ours: the type (42, raid boss whisper: red text
-- in the middle of the screen, to the pilot only); no source shows how it was displayed.
DELETE FROM `creature_text` WHERE `CreatureID` = 36793;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(36793,0,0,'You must stay within the Talrendis Point attack area!',42,0,100,0,0,0,0,44533,0,'Valormok Wind Rider - to the pilot outside the attack area');

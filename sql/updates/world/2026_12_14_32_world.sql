-- Azshara: 14165 Stone Cold, a dropped Mountainfoot Miner shatters. Section A1, dossier A3 (14165 claims 4, 5, 6 and
-- its event brief). Scripts in src/server/scripts/Kalimdor/zone_azshara_a1.cpp.
--
-- What the player sees: with a stone miner on his back, mounting, clicking the "Lugging a Goblin" buff off, shifting
-- into an animal or flight form, boarding a vehicle, dying, logging out or abandoning the quest drops the miner: it
-- says "Oops." and is gone a moment later (back in the mine after 5 minutes); another one has to be fetched. Setting a
-- miner down at Horzak is unchanged.
-- A carried miner can no longer be clicked off its carrier's back by another player, and a carrier who leaves the map
-- (portal, dungeon finder, summon) no longer leaves a stone miner standing where he left: it is gone within 5 s.
-- At Horzak the miner on a player's back is set down for that player: the old rows credited "the closest player
-- within 5 yd" of the miner, which with a party member or a bot beside the carrier was often someone else or nobody.
--
-- Sourced: Wowhead 2010-11-23 [+50] ("if you mount up the goblin on your back will fall off and shatter ... Oops"),
-- 2014-05-13 [+1] (removing the buff shatters him); broadcast text 36768 "Oops."; DBC 67032 Lugging a Goblin (its
-- periodic 83023 "Shapeshift Check", a script effect nothing handled), 69621 Goblin Shatter Cue (dummy on a nearby
-- entry, which takes its target from conditions).
-- Ours: the look of the shatter (the cue, the line said by the miner, gone after 1.5 s) and the shapeshift rule
-- (the forms 67032 itself cannot be cast in).
-- Idempotent: DELETE + INSERT.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (67032, 83023) AND `ScriptName` IN ('spell_azshara_lugging_a_goblin', 'spell_azshara_lugging_pickup', 'spell_azshara_lugging_shapeshift_check');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(67032,'spell_azshara_lugging_a_goblin'),
(67032,'spell_azshara_lugging_pickup'),
(83023,'spell_azshara_lugging_shapeshift_check');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 69621;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,69621,0,0,31,0,3,35257,0,0,'Goblin Shatter Cue - on a Mountainfoot Miner');

DELETE FROM `creature_text` WHERE `CreatureID` = 35257 AND `GroupID` = 1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(35257,1,0,'Oops.',12,0,100,0,0,0,0,36768,0,'Mountainfoot Miner - dropped by its carrier (14165)');

-- The miner's pickup row (id 0: on spellhit 67032, cast Ride Vehicle on the invoker) and its delivery rows (ids 1-4:
-- within 10 yd of Horzak, take the miner off, remove 67032 from and credit the closest player within 5 yd, despawn)
-- are replaced by the scripts: spell_azshara_lugging_pickup refuses a miner that is already carried, and the
-- Shapeshift Check delivers each carrier's own miner. Rows 5-6 (Refleshification) stay.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35257 AND `source_type` = 0 AND `id` IN (0, 1, 2, 3, 4);

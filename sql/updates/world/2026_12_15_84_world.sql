-- Azshara: Raptor Raptor Rocket 14422 - data half of the carry / deliver / launch event.
-- Ships with src/server/scripts/Kalimdor/zone_azshara_b5.cpp (npc_azshara_experimental_raptor, _nines_baby_raptor,
-- _velocistar, _subject_nine and the SpellScripts below): this file removes the SmartAI stand-in that gave credit before.
-- Sourced (DBC, wiki "Raptor Raptor Rocket", Wowhead quest comments): the spell chain, five seats, what drops the
-- raptors, the delivery at the rocket, Nine's three lines and her leaving. Ours: respawn times, see each block.

-- 1. The stand-in: the cage summoned two extra Experimental Raptors at its opener and told every raptor within 5 yd to
--    follow him and credit within 5 yd of Subject Nine: up to three credits per cage, nothing rode the player and
--    mounting or stealth dropped nothing.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 196486 AND `source_type` = 1;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 1964860 AND `source_type` = 9;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36509 AND `source_type` = 0;
UPDATE `gameobject_template` SET `AIName` = '', `ScriptName` = 'go_azshara_specimen_cage' WHERE `entry` = 196486;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_azshara_experimental_raptor' WHERE `entry` = 36509;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_azshara_nines_baby_raptor' WHERE `entry` = 36984;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_azshara_velocistar' WHERE `entry` = 36527;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_azshara_subject_nine' WHERE `entry` = 36500;

DELETE FROM `spell_script_names` WHERE `spell_id` IN (69704,68823,68836);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(69704,'spell_azshara_babysitting_raptors'),
(68823,'spell_azshara_cue_from_player_to_raptors'),
(68836,'spell_azshara_cancel_player_vehicle_aura');

-- 2. Caged raptors stand still in their cages (both TDBs: MovementType 0, wander 0, 120 s; they wandered 3 yd through
--    the bars). A raptor that is let out does not use this time: a despawned living spawn comes back after
--    spawntimesecs plus the 60 s corpse time (Creature::setDeathState), so the script sets its return itself, 118 s
--    after the opening, two seconds before the cage closes again (auto-close 120 s).
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0, `spawntimesecs` = 120 WHERE `id` = 36509;

-- 3. The retail layout has eight Specimen Cages, each with its raptor (both TDBs); the two extra cages here lost their
--    raptors to the layout port (2026_12_14_01) and would open on nothing. They go, unless a raptor still sits in them.
--    171116 at 2608.18 -5754.90 77.67 and 171128 at 2571.61 -5759.89 77.64.
DELETE FROM `gameobject` WHERE `guid` IN (171116,171128) AND `id` = 196486
  AND NOT EXISTS (SELECT 1 FROM `creature` c WHERE c.`id` = 36509
                  AND ABS(c.`position_x` - `gameobject`.`position_x`) < 3 AND ABS(c.`position_y` - `gameobject`.`position_y`) < 3);

-- 4. Static Nine's Baby Raptors: sniffed copies of 69704's summon, one on each caged raptor's spot (the ten cage
--    positions; 2026_12_14_02 already retires them by guid, repeated here by entry because a static one would now stand
--    for ever with the summon's script). The baby of the event appears on the caged raptor that was let out.
DELETE ca FROM `creature_addon` ca JOIN `creature` c ON c.`guid` = ca.`guid` WHERE c.`id` = 36984;
DELETE FROM `creature` WHERE `id` = 36984;

-- 5. Implicit targets. 68801 "Raptor Cage: Cue from Player" (dummy around the opener): caged Experimental Raptors only.
--    It takes one raptor at random within 10 yd (MaxAffectedTargets 1) and four cages stand 13 yd from a neighbour, so
--    the cue does not decide who jumps: the opened cage tells its own raptor (go_azshara_specimen_cage).
--    69704 "Babysitting Raptors" effect 1 summons the baby at TARGET_DEST_NEARBY_ENTRY (13 yd): an Experimental Raptor.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (68801,69704);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,68801,0,0,31,0,3,36509,0,0,0,0,'','Raptor Cage: Cue from Player - Experimental Raptor only'),
(13,2,69704,0,0,31,0,3,36509,0,0,0,0,'','Babysitting Raptors - baby appears at an Experimental Raptor');

-- 6. 69704 would be saved at logout but its babies are not: a relog would leave stacks and a vehicle kit with nobody to
--    deliver. Sourced: logging out drops them (Wowhead 2010-12-09).
DELETE FROM `spell_custom_attribute` WHERE `spell` = 69704 AND `attribute` = 'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB';
INSERT INTO `spell_custom_attribute` (`spell`,`attribute`,`comment`) VALUES
(69704,'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB','Babysitting Raptors - the babies are not saved, so neither is the aura');

-- 7. Nine's lines (BroadcastText 36487, 36489, 36490; wiki notes; Wowhead 2010-11-23 reply, 2012-03-01).
DELETE FROM `creature_text` WHERE `CreatureID` = 36500;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(36500,0,0,'My sweet, adorable progeny!',12,0,100,0,0,0,36487,0,'Subject Nine - a player carrying baby raptors comes near'),
(36500,1,0,'Farewell, Azeroth. I leave behind a world steeped in filth and wracked by cataclysm.',12,0,100,0,0,0,36489,0,'Subject Nine - Raptor Raptor Rocket rewarded'),
(36500,2,0,'Let''s light this candle!',12,0,100,0,0,0,36490,0,'Subject Nine - at the rocket');

-- 8. The rocket's flame 66110 "Rocket Scouting: Rocket Blast" was a template aura here only (neither TDB has a template
--    addon for 36527); the launch casts it. The parked spawn keeps its own addon (31539 Self Stun Forever).
UPDATE `creature_template_addon` SET `auras` = NULL WHERE `entry` = 36527;

-- 9. After a launch ("eventually she respawned", Wowhead 2012-08-05; "she reappeared right away", 2010-11-23 reply) the
--    script sets both returns itself (ours): the rocket 20 s after it left the sky, Nine 40 s after she boarded. No
--    spawn time is changed here: spawntimesecs would count on top of the 60 s corpse time.

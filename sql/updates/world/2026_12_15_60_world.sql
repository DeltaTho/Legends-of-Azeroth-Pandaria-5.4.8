-- Azshara, Rocketway Exchange: Dozercism (14423). The Blessed Flaregun calls an Airborne Goblin Priest onto Clubnik's Dozer.
-- Section B4, dossier B05-secret-lab (14423 claims 1-8). Ships with src/server/scripts/Kalimdor/zone_azshara_b4.cpp
-- (npc_azshara_airborne_goblin_priest: the descent, the walk, the lines, the boarding, the dozer's jumps;
-- spell_azshara_airdrop_a_priest: the flare is refused when the dozer cannot take a priest).
--
-- Shared actor Clubnik's Dozer 35526: this file owns SmartAI ids 0 and 2-17 (2-15 used), the id-0 event condition and
-- creature_text group 2. Section A2 (2026_12_14_52, quest 14209) owns id 1, action list 3552600, creature_text groups
-- 0-1 and the 67688 spellclick; nothing of that is touched here.
--
-- SmartAI event phases of the dozer:
--   1 idle (green, stunned by 67685, immune): fresh spawn, respawn, and from the moment an evade starts. The flare
--     (id 0, mask 1) works only here.
--   3 priest inbound (still green and stunned): from the flare's hit until the priest boards. A2's id 1 (mask 5,
--     phases 1 and 3) answers the Tinkering here too; while the dozer is enraged (2), walking home or dead it does not.
--   2 enraged (faction 14, attackable): from the boarding until death or evade.
-- What puts it back: SmartScript::OnReset (spawn, respawn, evade start, reached home) zeroes the phase and fires
-- SMART_EVENT_RESET -> ids 13-15 (default faction, IMMUNE_TO_PC, phase 1). The stun comes back with the template addon
-- aura (Creature::LoadCreaturesAddon on respawn and on reaching home). This core keeps unit_flags through a respawn,
-- hence id 14. The evade row (id 12) takes the stun off for the walk home: HomeMovementGenerator does not move a
-- stunned creature and would report it home where it stands.
-- Id 11 (summon despawned, phase 3 only) is the net under the one state no reset reaches: the priest is gone before
-- he boarded (despawned or killed by a GM, the 180 s cap), and the dozer, immune and out of combat, would wait in
-- phase 3 for ever, deaf to the flare and to A2's tinkering. It carries no entry filter: SmartAI::SummonedCreatureDespawn
-- passes no entry to the event, so a filter never matches in this core; the dozer summons nothing else. Nor can the
-- event tell this priest from the one of the attempt before, who stands 4 s after a reset and lies 10 s as a corpse:
-- the flare's SpellScript therefore refuses a new priest while any priest is still near the dozer, and with the same
-- check refuses, instead of spending, a flare at a dozer that is enraged, walking home, dead or already waiting for a
-- priest ("You can't do that right now"; no dozer within 20 yd: "Out of range").
--
-- Sourced: the flare summons a priest who parachutes in beside the dozer (wiki; Wowhead 2010-12-02; sniffed drop
-- point 2900.53,-5027.48 from z 164.4 to 127.3); the dozer is green and cannot be attacked until the priest is on it,
-- then "Clubnik's Dozer becomes enraged!" (2013-08-02, 2011-08-16, 2024-05-04); the priest's lines and their order
-- (2024-06-26, broadcast_text 36503-36509, 36514); he dies if the dozer outlives the script and the dozer can still be
-- killed (2024-06-26, 2010-11-25); 36511/36512 and 36513 from the same text block; the flare can be fired again after
-- a reset (2010-11-30); 68944 Bulldozer Exorcism Kill Credit (DBC: KILL_CREDIT2 35526, 60 yd).
-- Ours: faction 14 while enraged, the generic "%s becomes enraged!" broadcast id 7798, the 180 s cap on the summon,
-- the third phase, the aura condition on the flare row (no new event while the dozer walks home), the order
-- 36511 -> 36512, the refusal messages, and no copy of the retail fault where the dozer went green again mid-fight.
-- Searched and not found, so not built: the "fire in a cone" of the wiki. creature_template spell1 is 67689 Ghostly
-- Backfire (quest 14209) and nothing else, neither TDB has SmartAI or template spells for 35526, Wowhead's abilities
-- tab lists 67689 only, and the DBC blocks around 67685-67690, 68007 and 68880-68950 hold no cone, breath or leap;
-- 68918 "Forcecast Player to Taunt Bulldozer" -> 68923 "Anger the Dozer" (a dummy on the dozer) is how retail set it
-- on the player. The jumping is built in the C++ (sourced as behaviour, no spell).

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35526;

DELETE FROM `smart_scripts` WHERE `entryorguid` = 35526 AND `source_type` = 0 AND `id` IN (0,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35526,0,0,2,8,1,100,0,68007,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Clubnik''s Dozer - On Spellhit Airdrop a Priest (idle) - Store the flare''s user'),
(35526,0,2,3,61,0,100,0,0,0,0,0,0,22,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Clubnik''s Dozer - Linked - Set phase 3 (priest inbound)'),
(35526,0,3,0,61,0,100,0,0,0,0,0,0,12,36552,3,180000,0,0,0,8,0,0,0,0,2900.53,-5027.48,164.439,5.72,'Clubnik''s Dozer - Linked - Summon Airborne Goblin Priest at the sniffed drop point'),
(35526,0,4,5,38,4,100,0,1,1,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Clubnik''s Dozer - On Data 1 1 (priest aboard) - Set phase 2 (enraged)'),
(35526,0,5,6,61,0,100,0,0,0,0,0,0,28,67685,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Clubnik''s Dozer - Linked - Remove Mechanical Difficulties'),
(35526,0,6,7,61,0,100,0,0,0,0,0,0,19,262400,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Clubnik''s Dozer - Linked - Remove IMMUNE_TO_PC and STUNNED'),
(35526,0,7,8,61,0,100,0,0,0,0,0,0,2,14,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Clubnik''s Dozer - Linked - Set faction 14'),
(35526,0,8,9,61,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Clubnik''s Dozer - Linked - Emote becomes enraged'),
(35526,0,9,0,61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Clubnik''s Dozer - Linked - Attack the flare''s user'),
(35526,0,10,0,6,0,100,0,0,0,0,0,0,11,68944,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Clubnik''s Dozer - On Death - Cast Bulldozer Exorcism Kill Credit'),
(35526,0,11,0,35,4,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Clubnik''s Dozer - On Summon Despawned (priest never boarded) - Set phase 1'),
(35526,0,12,0,7,0,100,0,0,0,0,0,0,28,67685,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Clubnik''s Dozer - On Evade - Remove Mechanical Difficulties for the way home'),
(35526,0,13,14,25,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Clubnik''s Dozer - On Reset - Default faction'),
(35526,0,14,15,61,0,100,0,0,0,0,0,0,18,256,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Clubnik''s Dozer - Linked - Set IMMUNE_TO_PC'),
(35526,0,15,0,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Clubnik''s Dozer - Linked - Set phase 1 (idle)');

-- the flare starts the event only on a dozer that stands stunned at home (SourceGroup = event id + 1, target 1 = the dozer)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 35526 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,35526,0,0,1,1,67685,0,0,0,0,0,'','Clubnik''s Dozer - the flare works while it has Mechanical Difficulties');

DELETE FROM `spell_script_names` WHERE `spell_id` = 68007;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (68007,'spell_azshara_airdrop_a_priest');

DELETE FROM `creature_text` WHERE `CreatureID` = 35526 AND `GroupID` = 2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(35526,2,0,'%s becomes enraged!',16,0,100,0,0,0,0,7798,0,'Clubnik''s Dozer - 14423 enraged');

-- the priest: a summon of the dozer, scripted in C++ (the static spawns went with section F, 2026_12_14_0x)
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_azshara_airborne_goblin_priest' WHERE `entry` = 36552;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36552 AND `source_type` = 0;
DELETE FROM `creature_text` WHERE `CreatureID` = 36552;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(36552,0,0,'Praise to the Light, $gbrother:sister; $n! Let''s take a look here...',12,0,100,0,0,0,0,36503,0,'Airborne Goblin Priest - 14423 landed'),
(36552,1,0,'Well, there''s your problem! You have what we call a ghost in the machine.',12,0,100,0,0,0,0,36504,0,'Airborne Goblin Priest - 14423'),
(36552,2,0,'This calls for an old-fashioned bulldozer exorcism! Give me a hand if she gets uppity, will ya?',12,0,100,0,0,0,0,36505,0,'Airborne Goblin Priest - 14423'),
(36552,3,0,'Whoa! We got a live one here!',12,0,100,0,0,0,0,36506,0,'Airborne Goblin Priest - 14423 aboard'),
(36552,4,0,'I cast you out! Unclean spirit - Begone!',12,0,100,0,0,0,0,36507,0,'Airborne Goblin Priest - 14423'),
(36552,5,0,'The power tools compel you! The power tools compel you!',12,0,100,0,0,0,0,36508,0,'Airborne Goblin Priest - 14423'),
(36552,6,0,'I cleanse thee with holy fire!',12,0,100,0,0,0,0,36509,0,'Airborne Goblin Priest - 14423'),
(36552,7,0,'I uh - I could use a little help here?',12,0,100,0,0,0,0,36514,0,'Airborne Goblin Priest - 14423, dies 4 s later'),
(36552,8,0,'Terrific! That went down nice and clean.',12,0,100,0,0,0,0,36511,0,'Airborne Goblin Priest - 14423 dozer killed'),
(36552,9,0,'Let Clubnik know that the priesthood will be sending him a bill. For the Light!',12,0,100,0,0,0,0,36512,0,'Airborne Goblin Priest - 14423 dozer killed'),
(36552,10,0,'Hmmm, once again I''ve forgotten who I am and what I''m doing here. Call me back if anything comes up.',12,0,100,0,0,0,0,36513,0,'Airborne Goblin Priest - 14423 dozer reset');

-- Azshara, Rocketway Exchange: Gunk in the Trunk (14209). Clubnik's Dozer 35526 gets its Tinkering click.
-- DEPENDS ON the Dozercism file of section B4 (quest 14423, 2026_12_15_60): row id 1 below has event_phase_mask 5
-- (SmartAI phases 1 idle and 3 priest inbound; consistency ruling 12 keeps it out of phase 2, the enraged dozer), and
-- phase 1 is set only by B4's rows (id 15, the end of its On Reset chain, which SmartAI::InitializeAI and JustAppeared
-- run for a fresh spawn; id 11 after a priest that never boarded). Without B4's rows the dozer stays in phase 0 and a
-- masked event never fires (SmartScript::IsInPhase): the click then casts Tinkering and nothing answers.
-- Phase 3 lasts the 17 s a Dozercism priest is on its way; the dozer's only live rows then are B4's id 4 and id 11, and
-- the list below changes no phase, flag or stun, so the tinkering of one player and the flare of another do not collide.
-- Shared actor: this file owns SmartAI id 1, action list 3552600, creature_text groups 0-1 and the 67688 spellclick;
-- B4 owns ids 0 and 2-17 (2-15 used) and text group 2.
--
-- Sourced (DBC block 67685-67690): 67685 Mechanical Difficulties = the dozer's permanent stun; 67688 Tinkering = 1.7 s
-- cast, not in combat, nearby entry 8 yd, dummy; 67689 Ghostly Backfire = force cast 67687 on the target, usable while
-- stunned; 67687 He slimed me = summon Ectoplasmic Exhaust 35558 at a database position, 300 s; 67690 Smoke, usable
-- while stunned. Texts 35867 and 35868 in this order, cast bar "Tinkering" and "An Ectoplasmic Exhaust spawns" (wiki).
-- Ours: the click being a spellclick (no TDB row; sniffs do not show the flag to players who cannot click), the 2 s gap,
-- the 3 s guard against a second click restarting the list, the summon spot (the static Exhaust 243865, read as a sniff
-- copy of the summon), the Exhaust attacking its summoner and leaving when it evades.

UPDATE `creature_template` SET `AIName` = 'SmartAI', `npcflag` = `npcflag` | 0x01000000 WHERE `entry` = 35526;
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35558 AND `ScriptName` = '';

-- the click: shown and usable only while 14209 is incomplete (CONDITION_QUESTTAKEN is INCOMPLETE only)
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 35526 AND `spell_id` = 67688;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES (35526,67688,1,0);
DELETE FROM `conditions` WHERE (`SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 35526 AND `SourceEntry` = 67688)
 OR (`SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 67688);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,
 `ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,35526,67688,0,0,9,0,14209,0,0,0,0,0,'','Clubnik''s Dozer: Tinkering spellclick only while Gunk in the Trunk is incomplete'),
(13,1,67688,0,0,31,0,3,35526,0,0,0,0,'','Tinkering targets Clubnik''s Dozer');

-- the dozer's answer
DELETE FROM `smart_scripts` WHERE (`entryorguid` = 35526 AND `source_type` = 0 AND `id` = 1) OR (`entryorguid` = 3552600 AND `source_type` = 9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
 `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,
 `action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,
 `target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35526,0,1,0,8,5,100,0,67688,0,3000,3000,0,80,3552600,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Clubnik''s Dozer - On Spellhit Tinkering (idle or priest inbound) - Run Script'),
(3552600,9,0,0,0,0,100,0,0,0,0,0,0,1,0,0,1,0,0,0,7,0,0,0,0,0,0,0,0,'Clubnik''s Dozer - Script - Emote 35867 at invoker'),
(3552600,9,1,0,0,0,100,0,2000,2000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Clubnik''s Dozer - Script - Emote 35868'),
(3552600,9,2,0,0,0,100,0,0,0,0,0,0,11,67690,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Clubnik''s Dozer - Script - Cast Smoke'),
(3552600,9,3,0,0,0,100,0,0,0,0,0,0,11,67689,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Clubnik''s Dozer - Script - Cast Ghostly Backfire on invoker (forces 67687)');
DELETE FROM `creature_text` WHERE `CreatureID` = 35526 AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(35526,0,0,'$n pops open the engine hatch and mucks around with the machine''s innards...',16,0,100,0,0,0,0,35867,0,'Clubnik''s Dozer - Tinkering'),
(35526,1,0,'%s shudders as piles of green sludge ooze out of the exhaust pipes!',16,0,100,0,0,0,0,35868,0,'Clubnik''s Dozer - exhaust');

-- 67687 summons at TARGET_DEST_DB; neither TDB has the row. The static Exhaust 243865 stands here, a yard from the dozer.
DELETE FROM `spell_target_position` WHERE `id` = 67687 AND `effIndex` = 0;
INSERT INTO `spell_target_position` (`id`,`effIndex`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`)
VALUES (67687,0,1,2910.2,-5032.4,127.0,0);

-- the Exhaust goes for whoever raised it (the force-cast player is its summoner) and does not loiter once it has reset
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35558 AND `source_type` = 0 AND `id` IN (1, 2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
 `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,
 `action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,
 `target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35558,0,1,0,54,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,23,0,0,0,0,0,0,0,0,'Ectoplasmic Exhaust - On Just Summoned - Attack summoner'),
(35558,0,2,0,7,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ectoplasmic Exhaust - On Evade - Despawn');

-- The two static Exhausts are copies of the summon (neither TDB spawns 35558): they go now that the summon exists.
DELETE FROM `creature_addon` WHERE `guid` IN (243859, 243865);
DELETE FROM `creature_movement_override` WHERE `SpawnId` IN (243859, 243865);
DELETE FROM `creature` WHERE `guid` IN (243859, 243865) AND `id` = 35558;

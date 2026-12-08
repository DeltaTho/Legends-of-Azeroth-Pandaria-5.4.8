-- The Battleboars 14459 / Feed of Evil 14461: boars at a torched trough catch fire, run off and die, each counting for The
-- Battleboars.
--
-- What the player should see: torch a trough, and each Armored Battleboar within 5 yd of it bursts into flames, stops fighting,
-- runs off and drops dead about 7 s later; each counts at once toward The Battleboars, and one the player had already been
-- fighting also gives its kill (XP, loot, a second count).
-- Sourced (behaviour): Wowhead comments on 14459/14461/36696 2010-11-24 [+8] and replies, 2011-01-11 [+9], 2011-05-09 [+4],
-- 2013-11-23, 2010-12-02 [+15] "They die after 7 seconds ON THE DOT"; warcraft.wiki.gg notes on 14459 and 14461. The 5 yd:
-- Throw Torch 69228 effect 2 is TARGET_UNIT_DEST_AREA_ENTRY, radius index 8 = 5 yd, around effect 0's destination (the nearest
-- trough, DBC). Mop's condition (SourceGroup 7) kept all three effects on troughs, so nothing else was ever hit; neither TDB
-- scripts the boars (both condition only effect 0, mask 1).
-- Ours: effects 0 and 1 (mask 3) keep the troughs, effect 2 (mask 4) takes living Armored Battleboars; the boar's reaction:
-- credit the thrower (KilledMonsterCredit 36696), fire on the body (71597 Low Poly Fire, 10 s; the real visual is unknown),
-- passive and no auto-attack (a passive creature keeps its victim and SmartAI::UpdateAI would still swing at a player beside it),
-- run 20 yd back from its facing (MOVE_OFFSET target_y -20; the trough-side boars face their trough, a fighting boar faces its
-- foe), die 7 s after the hit (actionlist 3669600, Unit::Kill(me, me)). A 10 s spell-hit cooldown, so one boar counts once.
-- MOVE_OFFSET works on a boar that has a victim: MotionMaster::MovePoint takes MOTION_SLOT_ACTIVE from the chase, and a passive
-- creature never calls AttackStart again (CreatureAI::UpdateVictim), so nothing re-chases.
-- Ours, the kill: flags_extra NO_PLAYER_DAMAGE_REQ (0x400000) on 36696, so a boar the player had pulled (tapped) still rewards
-- him when the fire kills it (Unit::Kill -> IsDamageEnoughForLootingAndReward -> loot recipient): a second count, loot and XP for
-- his share of the damage (KillRewarder scales XP by it). Untapped boars have no loot recipient: the torch count only. Nothing
-- but players fights these boars, so ordinary kills are unchanged (players deal all the damage).
-- States: the respawn clears the burn actionlist (a call to the row-less list 3669601 empties it, SmartScript::SetScript9).
-- A boar killed inside its 7 s keeps the list frozen (Creature::Update calls UpdateAI only while alive) and would resume it
-- after the respawn and drop dead. The clear sits on the respawn, not on death: the list's own DIE kills the boar from inside
-- SmartScript::OnUpdate's loop over mTimedActionList, and an On Death call to SetScript9 there would clear that list under the
-- loop's iterator. On Respawn runs from Creature::Update -> SmartAI::JustAppeared, before the first UpdateAI. The respawn also
-- restores the react state (Creature::Respawn -> InitializeReactState; row 8 sets it again) and row 9 turns auto-attack back on
-- (the AI object and its auto-attack flag survive the respawn). An evade inside the 7 s keeps the fire (SmartAI::RemoveAuras
-- keeps self-cast auras) and walks the boar home; the list pauses during the walk (Creature::Update skips UpdateAI while
-- evading) and kills it at home.
-- Sourced spawns: four boars standing at the troughs, so a torch finds one within 5 yd (mop's nearest to the First Trough is
-- 7.7 yd and all wander 3 yd). TDB 4.4.2 and TDB 12.1.0 spawns 295882 295885 (First Trough), 295913 (Second), 295910 (Third):
-- positions and facing as sniffed (each faces its trough, 3.1-3.7 yd away), idle as in both TDBs; respawn 60 s as mop's other
-- boars (TDBs 120, their sniff default).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 69228;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
 `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 3, 69228, 0, 0, 31, 0, 3, 36727, 0, 0, 0, 0, '', 'Throw Torch effects 0-1 target First Trough'),
(13, 3, 69228, 0, 1, 31, 0, 3, 37155, 0, 0, 0, 0, '', 'Throw Torch effects 0-1 target Second Trough'),
(13, 3, 69228, 0, 2, 31, 0, 3, 37156, 0, 0, 0, 0, '', 'Throw Torch effects 0-1 target Third Trough'),
(13, 4, 69228, 0, 0, 31, 0, 3, 36696, 0, 0, 0, 0, '', 'Throw Torch effect 2 targets Armored Battleboar'),
(13, 4, 69228, 0, 0, 36, 0, 0, 0, 0, 0, 0, 0, '', 'Throw Torch effect 2 target must be alive');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36696 AND `ScriptName` = '';
UPDATE `creature_template` SET `flags_extra` = 4194304 WHERE `entry` = 36696;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36696 AND `source_type` = 0 AND `id` BETWEEN 1 AND 10;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (3669600, 3669601) AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`,
 `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`,
 `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(36696, 0, 1, 2, 8, 0, 100, 0, 69228, 0, 10000, 10000, 0, 33, 36696, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Armored Battleboar - On Spellhit Throw Torch - Credit the thrower'),
(36696, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 71597, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Armored Battleboar - Linked - Cast Low Poly Fire on self'),
(36696, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Armored Battleboar - Linked - React Passive'),
(36696, 0, 4, 5, 61, 0, 100, 0, 0, 0, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Armored Battleboar - Linked - Auto Attack Off'),
(36696, 0, 5, 6, 61, 0, 100, 0, 0, 0, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Armored Battleboar - Linked - Set Run'),
(36696, 0, 6, 7, 61, 0, 100, 0, 0, 0, 0, 0, 0, 114, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, -20, 0, 0, 'Armored Battleboar - Linked - Run 20 yd back (target_y -20)'),
(36696, 0, 7, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3669600, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Armored Battleboar - Linked - Run Script (die in 7 s)'),
(36696, 0, 8, 9, 11, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Armored Battleboar - On Respawn - React Aggressive'),
(36696, 0, 9, 10, 61, 0, 100, 0, 0, 0, 0, 0, 0, 20, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Armored Battleboar - Linked - Auto Attack On'),
(36696, 0, 10, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3669601, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Armored Battleboar - Linked - Clear a frozen burn script (3669601 has no rows)'),
(3669600, 9, 0, 0, 0, 0, 100, 0, 7000, 7000, 0, 0, 0, 37, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Armored Battleboar - Script - Die');
DELETE FROM `creature` WHERE `guid` BETWEEN 3166000 AND 3166003;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `phaseId`, `phaseGroup`, `modelid`, `equipment_id`,
 `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawntimesecs_max`, `wander_distance`, `currentwaypoint`, `curhealth`,
 `curmana`, `MovementType`, `npcflag`, `npcflag2`, `unit_flags`, `unit_flags2`, `dynamicflags`, `ScriptName`, `walk_mode`, `VerifiedBuild`) VALUES
(3166000, 36696, 1, 6452, 4879, 1, 1, 0, 0, 0, 0, -3361.36, -233.743, 61.4824, 0.15708, 60, 0, 0, 0, 71, 100, 0, 0, 0, 0, 0, 0, '', 0, 0),
(3166001, 36696, 1, 6452, 4879, 1, 1, 0, 0, 0, 0, -3355.31, -231.285, 61.8713, 3.36848, 60, 0, 0, 0, 71, 100, 0, 0, 0, 0, 0, 0, '', 0, 0),
(3166002, 36696, 1, 6452, 4879, 1, 1, 0, 0, 0, 0, -3391.91, -206.99, 61.8971, 4.69494, 60, 0, 0, 0, 71, 100, 0, 0, 0, 0, 0, 0, '', 0, 0),
(3166003, 36696, 1, 6452, 4879, 1, 1, 0, 0, 0, 0, -3405.19, -261.84, 61.7222, 4.17134, 60, 0, 0, 0, 71, 100, 0, 0, 0, 0, 0, 0, '', 0, 0);

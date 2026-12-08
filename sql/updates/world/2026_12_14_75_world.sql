-- Azshara, quest 14226 Trouble Under Foot: the Personal Arcane Assistant and its Polymorph Insect.
-- Ships with src/server/scripts/Kalimdor/zone_azshara_a3.cpp (npc_azshara_arcane_assistant, player_azshara_arcane_assistant,
-- spell_azshara_forcecast_arcane_assistant, spell_azshara_polymorph_insect, spell_azshara_summon_cockroach). Part 4 must never be applied without that code: the 12 static cockroaches are the only
-- killable Polymorphed Cockroaches 35628 until a Legashi demon summons one.
--
-- Sourced (Wowhead comments 2010-11-24 +150, 2010-12-02 +42, 2010-12-04 +66, 2013-01-18 +17; both TDBs; 5.4.8 DBC):
--   talking to the Image of Archmage Xylem gives the assistant, and another one when it is lost; its bar holds Polymorph
--   Insect and Return to Camp; 35178 spell 67794 (TDB creature_template_spell index 0); the polymorph is for the Legashi
--   demons; no TDB spawns 35628 or gives it a spellclick; 67843 force-casts 67842 (summon 35178 as the player's guardian
--   pet); 68945 teleports the master to a database position; with a hunter or warlock pet out there is no assistant
--   until the pet is dismissed (2010-11-27 +14 and reply, 2024-05-04).
-- Ours: the assistant on quest accept as well as on talking; the Return to Camp spot; the conditions that keep Polymorph
--   Insect to the three Legashi entries; SmartAI row ids 10 and 11 on the Image; the Image's line to a player whose pet
--   is in the way (text group 10; retail refused silently).

-- 1. The assistant 35178: pet bar spells and AI.
UPDATE `creature_template` SET `spell1` = 67794, `spell2` = 68945, `ScriptName` = 'npc_azshara_arcane_assistant' WHERE `entry` = 35178;

DELETE FROM `spell_script_names` WHERE `spell_id` IN (67843, 67794, 67822);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(67843, 'spell_azshara_forcecast_arcane_assistant'),
(67794, 'spell_azshara_polymorph_insect'),
(67822, 'spell_azshara_summon_cockroach');

-- Polymorph Insect works on Legashi Satyr 6200, Rogue 6201 and Hellcaller 6202 only (ConditionTarget 1 = the spell's target).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceGroup` = 0 AND `SourceEntry` = 67794;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 67794, 0, 0, 31, 1, 3, 6200, 0, 0, 0, 0, '', 'Polymorph Insect - target is Legashi Satyr'),
(17, 0, 67794, 0, 1, 31, 1, 3, 6201, 0, 0, 0, 0, '', 'Polymorph Insect - target is Legashi Rogue'),
(17, 0, 67794, 0, 2, 31, 1, 3, 6202, 0, 0, 0, 0, '', 'Polymorph Insect - target is Legashi Hellcaller');

-- 2. Return to Camp 68945 lands on the camp platform beside the Image 35187 (4614.46, -5977.62, 155.321), clear of the
--    four errand givers.
DELETE FROM `spell_target_position` WHERE `id` = 68945 AND `effIndex` = 0;
INSERT INTO `spell_target_position` (`id`, `effIndex`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(68945, 0, 1, 4609.9, -5970.9, 155.321, 5.5);

-- 3. The Image of Archmage Xylem 35187 hands the assistant out: 67843 Forcecast Summon Personal Arcane Assistant on the
--    player, on every hello while 14226 is in the log (in progress or complete) and on accepting 14226. The spell's
--    script decides: nothing while a live assistant is within 100 yd of the player; otherwise whatever is left of an old
--    one is cleared and a new one is summoned; a player with a class pet out gets text group 10 instead.
--    Only ids 10 and 11 are touched: id 0 and others belong to the sections that script the Image's later quests.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35187 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35187 AND `source_type` = 0 AND `id` IN (10, 11);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35187, 0, 10, 0, 64, 0, 100, 0, 0, 0, 0, 0, 0, 11, 67843, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Image of Archmage Xylem - On Gossip Hello - Cast ''Forcecast Summon Personal Arcane Assistant'' on Invoker (14226 in the log)'),
(35187, 0, 11, 0, 19, 0, 100, 0, 14226, 0, 0, 0, 0, 11, 67843, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Image of Archmage Xylem - On Quest ''Trouble Under Foot'' Accepted - Cast ''Forcecast Summon Personal Arcane Assistant'' on Invoker');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 11 AND `SourceEntry` = 35187 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 11, 35187, 0, 0, 47, 0, 14226, 10, 0, 0, 0, 0, '', 'Image of Archmage Xylem id 10 - invoker has Trouble Under Foot in the log (in progress or complete)');

-- The Image to a player whose own pet keeps the assistant away (whisper; ours, no broadcast text).
DELETE FROM `creature_text` WHERE `CreatureID` = 35187 AND `GroupID` = 10;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(35187, 10, 0, 'My assistant will not serve beside another pet. Dismiss yours and speak to me again.', 15, 0, 100, 0, 0, 0, 0, 0, 0, 'Image of Archmage Xylem - 14226 Trouble Under Foot, player has a pet out');

-- 4. Retire the stand-ins: 12 static Polymorphed Cockroaches and their spellclick, which made the clicking player cast
--    67822 (another cockroach, and the player wearing the Invisible Stalker model for 60 s).
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 35628 AND `spell_id` = 67822;
UPDATE `creature_template` SET `npcflag` = 0 WHERE `entry` = 35628;
DELETE FROM `creature_addon` WHERE `guid` IN (245197,245199,245200,245201,245202,245203,245204,245205,245206,245207,245208,245209);
DELETE FROM `creature` WHERE `id` = 35628 AND `guid` IN (245197,245199,245200,245201,245202,245203,245204,245205,245206,245207,245208,245209);

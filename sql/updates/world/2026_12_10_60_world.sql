-- Mulgore, 24540 War Dance: Orno Grimtotem 36931, the scene's Baine Bloodhoof 37058 and the Grimtotem Ambushers 37062 move from the
-- repack's SmartAI to C++ (zone_mulgore.cpp: npc_orno_grimtotem, npc_war_dance_baine, npc_grimtotem_ambusher).
-- Sourced (Wowhead comments 2010-11-24 [+40], 2010-11-26 [+8], 2011-02-11 [+16]; wiki "War Dance"; broadcast_text): the lines,
-- their speakers and order, Baine's sounds 21166/21161/21162/21163, the shout on "GET HIM!" (broadcast 36896 EmoteID1 22), Orno's
-- laugh before "You will die in shame" ("-laugh-" in the 2010 script), War Stomp 69847 hitting the ambushers (spell target
-- SRC_AREA_ENTRY: entries chosen by a condition), Baine red but unattackable for the Alliance.
-- Ours: the War Stomp condition's entry (37062: the comment's "killing any remaining Grimtotem Ambushers"; the watching player is
-- not launched), SPELL_ATTR0_CU_DONT_SET_IN_COMBAT_STATE on 69847 (the scene's Baine must never enter combat, which would drop his
-- IMMUNE_TO_PC in Unit::SetInCombatState), Baine's template unit_flags 768 (IMMUNE_TO_PC | IMMUNE_TO_NPC; the script also keeps
-- them, ClearInCombat restores IMMUNE_TO_PC from the template), creature_text groups 10+ replacing the repack's groups 0-5.

-- The repack's scene (SmartAI and its two actionlists, Baine's one-point path) is replaced by the scripts
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (36931, 37058, 37062) AND `source_type` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (3693100, 3705800) AND `source_type` = 9;
DELETE FROM `waypoints` WHERE `entry` = 37058;

UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_orno_grimtotem' WHERE `entry` = 36931;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_war_dance_baine', `unit_flags` = 768 WHERE `entry` = 37058;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_grimtotem_ambusher' WHERE `entry` = 37062;

-- The repack's groups 0-3 / 0-5 (same texts, unused by the script) go; groups 10+ replace them
DELETE FROM `creature_text` WHERE `CreatureID` IN (36931, 37058);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(36931, 10, 0, 'I''ve had enough of this!', 12, 0, 100, 0, 0, 0, 0, 36893, 0, 'Orno Grimtotem - War Dance - gives up'),
(36931, 11, 0, 'Baine! You''ve shown yourself! GET HIM!', 12, 0, 100, 22, 0, 0, 0, 36896, 0, 'Orno Grimtotem - War Dance - calls the ambushers'),
(36931, 12, 0, 'You will die in shame like your pathetic father.', 12, 0, 100, 11, 0, 0, 0, 36899, 0, 'Orno Grimtotem - War Dance - taunts Baine'),
(36931, 13, 0, 'This isn''t over, Baine...', 12, 0, 100, 0, 0, 0, 0, 36917, 0, 'Orno Grimtotem - War Dance - at 1 health'),
(37058, 10, 0, 'So have I, Grimtotem.', 12, 0, 100, 0, 0, 21166, 0, 36894, 0, 'Baine Bloodhoof - War Dance - arrives'),
(37058, 11, 0, 'It took a coward''s poison and the fury of Hellscream to bring my father down.', 12, 0, 100, 0, 0, 21161, 0, 36900, 0, 'Baine Bloodhoof - War Dance - answers'),
(37058, 12, 0, 'WHAT CHANCE HAVE YOU?', 12, 0, 100, 0, 0, 21162, 0, 36901, 0, 'Baine Bloodhoof - War Dance - War Stomp'),
(37058, 13, 0, 'It is for you.', 12, 0, 100, 0, 0, 21163, 0, 36916, 0, 'Baine Bloodhoof - War Dance - final blow'),
(37058, 14, 0, 'We''re done here. Mulgore will no longer suffer the hatred of the Grimtotem.', 12, 0, 100, 0, 0, 0, 0, 42893, 0, 'Baine Bloodhoof - War Dance - after Orno''s death'),
(37058, 15, 0, 'I will meet you again in Thunder Bluff.', 12, 0, 100, 0, 0, 0, 0, 42894, 0, 'Baine Bloodhoof - War Dance - leaves');

-- War Stomp: only the Grimtotem Ambushers, and nobody is put in combat by it
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 69847;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 69847, 0, 0, 31, 0, 3, 37062, 0, 0, 0, 0, '', 'War Stomp (Baine, War Dance) hits only Grimtotem Ambusher');

DELETE FROM `spell_custom_attribute` WHERE `spell` = 69847;
INSERT INTO `spell_custom_attribute` (`spell`, `attribute`, `comment`) VALUES
(69847, 'SPELL_ATTR0_CU_DONT_SET_IN_COMBAT_STATE', 'War Stomp (Baine, War Dance): the scene''s Baine must never enter combat');

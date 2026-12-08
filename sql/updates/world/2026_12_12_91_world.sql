-- Lost Isles (LI-C2): the Gallywix Labor Mine followers - Assistant Greely after 25110, Ace / Izzy / Gobber once freed in
-- 25122 (dossier L5 B1 / B2; C++ loi_aura_mine_follower_controller, loi_spell_mine_follower_controller,
-- loi_spell_mine_follower_first_summon, loi_npc_mine_follower).
-- What the player sees: after handing in 25110, Greely follows him and the intimidated mine Greely is no longer there for
-- him; a Kaja'Cola thrown at Ace, Izzy or Gobber frees his mind (credit and idea yell as LI-Q2 built), the mine copy is gone
-- for that player only and the goblin follows him; every follower comes back after a death (on resurrection), a relog
-- or a return to the mine, and goes when 25184 is done (Ace / Izzy / Gobber also when 25122 is abandoned).
-- Sourced (DBC): controllers 73616 / 73633 / 73635 / 73637 (AreaGroup 2533 = 4951 / 4924 / 4923), Resummon 73648 / 73608 /
-- 73610 / 73612, see-invisibility 73568
-- (type 5, Greely; removed by 25110's reward spell 73604) and 73593 / 73595 / 73597 (types 7 / 8 / 9).
-- Ours: the invisibility auras of the mine copies (single-effect, value 1, of the DBC types: 85961 type 5, 49414 type 7,
-- 65317 type 8, 65758 type 9), the spell_area rows that give the detections and the controllers (the retail
-- areatrigger / spell_area is not in any source), DONT_SAVE on the controllers (spell_area puts them back in world after
-- a login), the controller cast by the mine copy's spellhit (in place of the Freed spells, see below).
-- LI-Q2 (2026_12_12_62 / 66) owns the SAI ids 0-1 of 38441 / 38647 / 38746 and 0-5 of 39199 and the addon row of 375827;
-- this file adds ids 2-3 to the three (not a replacement) and rewrites 375827's addon with its 73617 kept.
-- R3: the static follower copy 39199 570485 is deleted here, with the controller that re-summons the real follower.

-- the followers' AI (passive, immune to NPCs); 39198 lost npc_crack_isle_gob to 38455 in 2026_12_12_87
UPDATE `creature_template` SET `ScriptName` = 'npc_li_mine_follower', `AIName` = '' WHERE `entry` IN (39198, 39200, 39201, 39203, 39204, 39205);

-- controllers: SpellScript (refused to a dead player / before the mind is freed) + AuraScript (summon, check, dismiss);
-- Greely's first summon 73603 (from 25110's reward 73604): its summon effect dropped (the controller summons)
DELETE FROM `spell_script_names` WHERE `spell_id` IN (73616, 73633, 73635, 73637) AND `ScriptName` IN ('spell_li_mine_follower_controller', 'aura_li_mine_follower_controller');
DELETE FROM `spell_script_names` WHERE `spell_id` = 73603 AND `ScriptName` = 'spell_li_mine_follower_first_summon';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(73616, 'spell_li_mine_follower_controller'), (73616, 'aura_li_mine_follower_controller'),
(73633, 'spell_li_mine_follower_controller'), (73633, 'aura_li_mine_follower_controller'),
(73635, 'spell_li_mine_follower_controller'), (73635, 'aura_li_mine_follower_controller'),
(73637, 'spell_li_mine_follower_controller'), (73637, 'aura_li_mine_follower_controller'),
(73603, 'spell_li_mine_follower_first_summon');

DELETE FROM `spell_custom_attribute` WHERE `spell` IN (73616, 73633, 73635, 73637) AND `attribute` = 'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB';
INSERT INTO `spell_custom_attribute` (`spell`,`attribute`,`comment`) VALUES
(73616, 'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB', 'Summon Assistant Greely Controller - spell_area re-applies it in world'),
(73633, 'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB', 'Summon Ace Controller - spell_area re-applies it in world'),
(73635, 'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB', 'Summon Izzy Controller - spell_area re-applies it in world'),
(73637, 'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB', 'Summon Gobber Controller - spell_area re-applies it in world');

-- spell_area. Statuses are masks: 1 none, 2 complete, 8 incomplete, 64 rewarded.
-- Greely's controller: the zone row 73616 / 4720 / 25110 rewarded .. 25184 not complete exists; the same bounds on the
-- three areas of its AreaGroup so it comes back on walking into the mine (a zone row is cast only on a zone change).
-- Ace / Izzy / Gobber controllers: 25122 taken (incomplete, complete or rewarded) .. 25184 not complete, the three areas;
-- the SpellScript adds "his mind freed".
-- Detections: 73568 (mine Greely) from 25109 taken until 25110 rewarded; 73593 / 73595 / 73597 (the mine Ace / Izzy /
-- Gobber) from 25110 rewarded until 25122 rewarded and not while that goblin's controller is on (73602 / 73613 / 73614
-- also remove them when he is freed).
DELETE FROM `spell_area` WHERE `spell` IN (73616, 73633, 73635, 73637) AND `area` IN (4924, 4923, 4951);
DELETE FROM `spell_area` WHERE `spell` IN (73568, 73593, 73595, 73597) AND `area` IN (4924, 4923);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(73616, 4924, 25110, 25184, 0, 0, 2, 1, 64, 9),
(73616, 4923, 25110, 25184, 0, 0, 2, 1, 64, 9),
(73616, 4951, 25110, 25184, 0, 0, 2, 1, 64, 9),
(73633, 4924, 25122, 25184, 0, 0, 2, 1, 74, 9),
(73633, 4923, 25122, 25184, 0, 0, 2, 1, 74, 9),
(73633, 4951, 25122, 25184, 0, 0, 2, 1, 74, 9),
(73635, 4924, 25122, 25184, 0, 0, 2, 1, 74, 9),
(73635, 4923, 25122, 25184, 0, 0, 2, 1, 74, 9),
(73635, 4951, 25122, 25184, 0, 0, 2, 1, 74, 9),
(73637, 4924, 25122, 25184, 0, 0, 2, 1, 74, 9),
(73637, 4923, 25122, 25184, 0, 0, 2, 1, 74, 9),
(73637, 4951, 25122, 25184, 0, 0, 2, 1, 74, 9),
(73568, 4924, 25109, 25110, 0, 0, 2, 1, 74, 11),
(73568, 4923, 25109, 25110, 0, 0, 2, 1, 74, 11),
(73593, 4924, 25110, 25122, -73633, 0, 2, 1, 64, 11),
(73593, 4923, 25110, 25122, -73633, 0, 2, 1, 64, 11),
(73595, 4924, 25110, 25122, -73635, 0, 2, 1, 64, 11),
(73595, 4923, 25110, 25122, -73635, 0, 2, 1, 64, 11),
(73597, 4924, 25110, 25122, -73637, 0, 2, 1, 64, 11),
(73597, 4923, 25110, 25122, -73637, 0, 2, 1, 64, 11);

-- the mine copies, invisible to whoever lacks the detection (Intimidated 73617 and the kneel emote kept; Greely's template
-- addon smoke 71333 kept, since a spawn addon replaces the template's)
DELETE FROM `creature_addon` WHERE `guid` IN (375827, 375829, 375828, 232718);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`MountCreatureID`,`StandState`,`AnimTier`,`VisFlags`,`SheathState`,`PvPFlags`,`emote`,`aiAnimKit`,`movementAnimKit`,`meleeAnimKit`,`visibilityDistanceType`,`auras`) VALUES
(375827, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, '71333 73617 85961'),
(375829, 0, 0, 0, 0, 0, 0, 0, 0, 69, 0, 0, 0, 0, '73617 49414'),
(375828, 0, 0, 0, 0, 0, 0, 0, 0, 69, 0, 0, 0, 0, '73617 65317'),
(232718, 0, 0, 0, 0, 0, 0, 0, 0, 69, 0, 0, 0, 0, '73617 65758');

-- the mine copy, on his credit, frees the player's follower: the player takes that goblin's controller (it summons him)
-- and drops the detection of the mine copy. The DBC way (the copy casts 73602 / 73613 / 73614 on the player, whose
-- effect 160 makes the player cast the Summon spell AT the copy, untriggered) fails here: the copy is already invisible
-- to the player when that cast is checked (effect 0 removed the detection first).
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (38441, 38647, 38746) AND `source_type` = 0 AND `id` IN (2, 3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38441, 0, 2, 3, 8, 0, 100, 0, 73583, 0, 0, 0, 0, 85, 73633, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Ace - On Spellhit Kaja''Cola Zero-One - Invoker Casts Summon Ace Controller'),
(38441, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 28, 73593, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Ace - Linked - Remove See Quest Invisibility 01 - Ace from Invoker'),
(38647, 0, 2, 3, 8, 0, 100, 0, 73583, 0, 0, 0, 0, 85, 73635, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Izzy - On Spellhit Kaja''Cola Zero-One - Invoker Casts Summon Izzy Controller'),
(38647, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 28, 73595, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Izzy - Linked - Remove See Quest Invisibility 02 - Izzy from Invoker'),
(38746, 0, 2, 3, 8, 0, 100, 0, 73583, 0, 0, 0, 0, 85, 73637, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Gobber - On Spellhit Kaja''Cola Zero-One - Invoker Casts Summon Gobber Controller'),
(38746, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 28, 73597, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Gobber - Linked - Remove See Quest Invisibility 03 - Gobber from Invoker');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (38441, 38647, 38746) AND `ScriptName` = '';

-- R3: the sniff copy of the personal follower (all players saw a second Greely on the mine Greely's spot)
DELETE FROM `creature_addon` WHERE `guid` = 570485;
DELETE FROM `creature` WHERE `guid` = 570485 AND `id` = 39199;

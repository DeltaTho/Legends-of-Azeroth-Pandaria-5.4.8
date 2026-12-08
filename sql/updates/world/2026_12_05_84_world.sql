-- Stranglethorn Vale (S5, A2 E-BR): Be Raptor 26362 / 26775, the Mind Control (zone_stranglethorn_zg_visions.cpp).
-- Sourced: Phase.dbc 235 "Zul'Gurub Mind Control" (79975); the 4.3.4-sniffed actors; spell / item / object data (DBC); TDB gossip
-- 11785 opt 1 and 11665 opt 1 -> 11669; broadcast texts and their speakers (wiki transcript, comments). Ours, marked below: the
-- assignment by role, the bridge patrols (pending Q4), 80121 / 80124's point, the TextRanges, DONT_SAVE / DONT_SET_IN_COMBAT_STATE.
-- Ships with the C++ of the same commit (group G2: F-13 deletes the static Mandokir the scene now summons).

-- F-1 (part) the vision's actors out of the open world into phase 235: Soldiers 42871, Crushers 42872, the tiki bunnies 42922, the
-- raptors 42881 / 42882 / 42883 / 42888, the Shade 42884 (the 5 Soldiers and 2 Crushers in Venoxis's courtyard too: group G1b for S6);
-- the Braziers 204111, Tikis 204112 and Skullpiles 204113.
UPDATE `creature` SET `phaseId`=235, `phaseMask`=1 WHERE `map`=0 AND `id` IN (42871,42872,42922,42881,42882,42883,42884,42888)
  AND `position_x` BETWEEN -12450 AND -11650 AND `position_y` BETWEEN -2050 AND -1150;
UPDATE `gameobject` SET `phaseId`=235, `phaseMask`=1 WHERE `map`=0 AND `id` IN (204111,204112,204113)
  AND `position_x` BETWEEN -12450 AND -11650 AND `position_y` BETWEEN -2050 AND -1150;

-- The 15 static Skull Bunnies are sniffed player drops (Drop Skull 80049 summons 42927 for 30 s)
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM (SELECT `guid` FROM `creature` WHERE `id`=42927) t);
DELETE FROM `creature` WHERE `id`=42927;

-- The Shade stands on his stairs for the scene (neither TDB spawns him; mop wandered him 3 yd) and cannot be attacked: killing him
-- was the only way to the "Escape" credit. The tiki bunnies are Light Tiki Fire's targets on the Tiki objects' spots: idle [ours].
UPDATE `creature` SET `MovementType`=0, `wander_distance`=0 WHERE `guid`=317114 AND `id`=42884;
UPDATE `creature` SET `MovementType`=0, `wander_distance`=0 WHERE `id`=42922;
UPDATE `creature_template` SET `unit_flags`=`unit_flags`|768, `AIName`='', `ScriptName`='npc_stv_be_raptor_shade' WHERE `entry`=42884;

-- Bridge patrols [ours, pending Q4]: comments 2011-01-17 / 2011-04-23 / 2012-07-16 describe one patrolling Soldier per footbridge who
-- turns at the ends, trips on a skull and is back some 20 s later ("the second appears after the first falls"). mop's sniff left
-- each patrol as snapshots along its bridge (bridge 1, x -11947..-11943: 317102 / 317092 at the south end, 317106 a 11 yd fragment,
-- 317116 mid-deck, 317112 / 317121 turning at the north end; bridge 2, x -11937..-11921: 317118 at the south end, 317110 mid-deck,
-- 317093 / 317108 turning at the north end). Each bridge keeps its mid-deck Soldier as the patrol, walking the whole deck (deck
-- heights from the map data), back 5 s after his fall (comment 2010-11-29 '5 to 10 seconds'; the trip itself takes 6.5 s); the other snapshots go (positions above, for a restore).
DELETE FROM `creature_addon` WHERE `guid` IN (317092,317102,317106,317112,317121,317093,317108,317118);
DELETE FROM `waypoint_data` WHERE `id`=317106;
DELETE FROM `creature` WHERE `guid` IN (317092,317102,317106,317112,317121,317093,317108,317118) AND `id`=42871;
UPDATE `creature` SET `MovementType`=2, `wander_distance`=0, `spawntimesecs`=5 WHERE `guid` IN (317116,317110) AND `id`=42871;
DELETE FROM `creature_addon` WHERE `guid` IN (317116,317110);
INSERT INTO `creature_addon` (`guid`,`path_id`) VALUES (317116,317116),(317110,317110);
DELETE FROM `waypoint_data` WHERE `id` IN (317116,317110);
INSERT INTO `waypoint_data` (`id`,`point`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`move_flag`,`action`,`action_chance`,`wpguid`) VALUES
(317116,1,-11947.6,-1613.3,37.9,0,3000,0,0,100,0),
(317116,2,-11946.6,-1604.0,34.9,0,0,0,0,100,0),
(317116,3,-11945.6,-1594.0,34.0,0,0,0,0,100,0),
(317116,4,-11944.6,-1584.0,34.9,0,0,0,0,100,0),
(317116,5,-11943.3,-1571.5,39.0,0,3000,0,0,100,0),
(317116,6,-11944.6,-1584.0,34.9,0,0,0,0,100,0),
(317116,7,-11945.6,-1594.0,34.0,0,0,0,0,100,0),
(317116,8,-11946.6,-1604.0,34.9,0,0,0,0,100,0),
(317110,1,-11936.5,-1516.0,41.5,0,3000,0,0,100,0),
(317110,2,-11930.5,-1505.0,37.4,0,0,0,0,100,0),
(317110,3,-11930.0,-1492.0,32.0,0,0,0,0,100,0),
(317110,4,-11928.5,-1480.0,31.7,0,0,0,0,100,0),
(317110,5,-11925.0,-1466.0,33.5,0,0,0,0,100,0),
(317110,6,-11922.5,-1455.0,39.7,0,0,0,0,100,0),
(317110,7,-11921.0,-1448.6,42.6,0,3000,0,0,100,0),
(317110,8,-11922.5,-1455.0,39.7,0,0,0,0,100,0),
(317110,9,-11925.0,-1466.0,33.5,0,0,0,0,100,0),
(317110,10,-11928.5,-1480.0,31.7,0,0,0,0,100,0),
(317110,11,-11930.0,-1492.0,32.0,0,0,0,0,100,0),
(317110,12,-11930.5,-1505.0,37.4,0,0,0,0,100,0);

-- F-2 (part) Tenjiyu's save point (80121 Teleport In 3, 80124 Summon Raptor 3) exists in neither TDB: [ours] 3 yd in front of Tenjiyu
-- (316939), facing him. 79952 / 80119 / 80120 / 80122 / 80123 / 80125 are in mop already (= both TDBs).
DELETE FROM `spell_target_position` WHERE `id` IN (80121,80124) AND `effIndex`=0;
INSERT INTO `spell_target_position` (`id`,`effIndex`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(80121,0,0,-12240.3,-1820.4,129.6,0.105),
(80124,0,0,-12240.3,-1820.4,129.6,0.105);

-- F-3 (part) [ours]: the phase aura and the Threat Aura are not saved; the nets start no combat (the trolls never fight her)
DELETE FROM `spell_custom_attribute` WHERE `spell` IN (79975,80530) AND `attribute`='SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB';
DELETE FROM `spell_custom_attribute` WHERE `spell` IN (80021,80074) AND `attribute`='SPELL_ATTR0_CU_DONT_SET_IN_COMBAT_STATE';
INSERT INTO `spell_custom_attribute` (`spell`,`attribute`,`comment`) VALUES
(79975,'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB','Zul''Gurub Mind Control (Be Raptor phase 235)'),
(80530,'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB','Be Raptor: Threat Aura'),
(80021,'SPELL_ATTR0_CU_DONT_SET_IN_COMBAT_STATE','Net (Be Raptor Soldiers)'),
(80074,'SPELL_ATTR0_CU_DONT_SET_IN_COMBAT_STATE','Ironweave Net (Be Raptor Crushers)');

-- F-4 gossip: the Mind Control ritual (TDB both for Thaalia 11785 opt 1; Hu'rala has no TDB menu: mirrored with bt 42797); "I've
-- brought some food for you." -> 11669 (TDB both); the raptors' lessons get npcflag 1 (0 = never shown). The C++ picks the options.
DELETE FROM `gossip_menu_option` WHERE (`MenuID`=11661 AND `OptionID`=1) OR (`MenuID`=11785 AND `OptionID`=1) OR (`MenuID`=11665 AND `OptionID`=1);
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(11661,1,0,'I am ready for the Mind Control ritual, Hu''rala.',42797,1,1,0,0,0,0,NULL,0,0),
(11785,1,0,'I am ready for the Mind Control ritual, Thaalia.',50739,1,1,0,0,0,0,NULL,0,0),
(11665,1,0,'I''ve brought some food for you.',42793,1,1,11669,0,0,0,NULL,0,0);
UPDATE `gossip_menu_option` SET `OptionNpcflag`=1 WHERE `OptionID`=0 AND `MenuID` IN (11664,11665,11666,11669);

-- F-5 the hatchlings' bars per save point [ours, from the DBC spell set: Dash; + Eat Through Net; + Light Tiki Fire; + Drop Skull]
UPDATE `creature_template` SET `spell1`=44531, `spell2`=0,     `spell3`=0,     `spell4`=0     WHERE `entry`=42870;
UPDATE `creature_template` SET `spell1`=44531, `spell2`=80022, `spell3`=0,     `spell4`=0     WHERE `entry`=42930;
UPDATE `creature_template` SET `spell1`=44531, `spell2`=80022, `spell3`=80046, `spell4`=0     WHERE `entry`=42931;
UPDATE `creature_template` SET `spell1`=44531, `spell2`=80022, `spell3`=80046, `spell4`=80049 WHERE `entry`=42932;

-- F-6 Steal Raptor Food (80080 creates 58249 Raptor Food Pouch) on the 8 sleeping Soldiers (78677) only; mop had 80603 (an arena
-- event's spell) on all 84 (both TDBs: npcflag 0) [spawn choice ours]. The spawn flag makes the client offer the click.
UPDATE `creature_template` SET `npcflag`=0 WHERE `entry`=42871;
UPDATE `creature` SET `npcflag`=16777216 WHERE `id`=42871 AND `guid` IN (316961,316962,316963,317036,317037,317042,317043,317048);
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=42871;
-- No npc_spellclick_spells row: the control seat lacks CAN_ATTACK, so the core's untriggered spellclick cast would fail its vehicle check;
-- npc_stv_be_raptor_troll::OnSpellClick casts 80080 for the hatchling's rider (vehicle check skipped, nothing else).

-- F-13 Bloodlord Mandokir "walks up from behind" (wiki transcript): the static at the top of the first flight goes; the scene summons
-- him per player at the foot of the flight and walks him to that spot
DELETE FROM `creature_addon` WHERE `guid`=317123;
DELETE FROM `creature` WHERE `guid`=317123 AND `id`=42941;

-- Scripts
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_stv_be_raptor_troll' WHERE `entry` IN (42871,42872);
DELETE FROM `smart_scripts` WHERE `entryorguid`=42872 AND `source_type`=0;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_stv_be_raptor_hatchling' WHERE `entry` IN (42870,42930,42931,42932);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_stv_be_raptor_elder' WHERE `entry` IN (42881,42882,42883);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (80046,80049,80191);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(80046,'spell_stv_be_raptor_light_tiki_fire'),
(80049,'spell_stv_be_raptor_drop_skull'),
(80191,'spell_stv_be_raptor_jindo_blast');
-- Brazier / Skullpile used from the control seat: the script casts their spell with the vehicle check skipped
UPDATE `gameobject_template` SET `AIName`='', `ScriptName`='go_stv_be_raptor_spellcaster' WHERE `entry` IN (204111,204113);

-- Texts (bt = broadcast_text). Trolls and the Shade: to the vision's players near them; the raptors' tutorials: boss whispers.
DELETE FROM `creature_text` WHERE `CreatureID` IN (42871,42872,42881,42882,42883,42884,42941);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT x.c, x.g, x.i, COALESCE(NULLIF(b.`Text`,''),b.`Text1`), x.t, 0, 100, 0, 0, b.`SoundEntriesID`, 0, b.`ID`, x.r, x.n
FROM (
          SELECT 42871 c,0 g,0 i,42796 bt,12 t,5 r,'Gurubashi Soldier - net (Be Raptor)' n
UNION ALL SELECT 42871,1,0,42859,14,5,'Gurubashi Soldier - tiki on fire'
UNION ALL SELECT 42871,1,1,42860,14,5,'Gurubashi Soldier - tiki on fire'
UNION ALL SELECT 42871,1,2,42861,14,5,'Gurubashi Soldier - tiki on fire'
UNION ALL SELECT 42871,1,3,42862,14,5,'Gurubashi Soldier - tiki on fire'
UNION ALL SELECT 42871,2,0,42835,12,5,'Gurubashi Soldier - trips on a skull'
UNION ALL SELECT 42871,2,1,42838,12,5,'Gurubashi Soldier - trips on a skull'
UNION ALL SELECT 42871,3,0,42836,12,5,'Gurubashi Soldier - losing balance'
UNION ALL SELECT 42871,4,0,42837,12,5,'Gurubashi Soldier - uh oh'
UNION ALL SELECT 42871,5,0,42839,14,5,'Gurubashi Soldier - falls'
UNION ALL SELECT 42872,0,0,42796,12,5,'Gurubashi Crusher - net (Be Raptor)'
UNION ALL SELECT 42881,0,0,42853,42,0,'Tan''shang - Eat Through Net tutorial'
UNION ALL SELECT 42882,0,0,42854,42,0,'Tenjiyu - steal food tutorial'
UNION ALL SELECT 42882,1,0,42855,42,0,'Tenjiyu - Light Tiki Fire tutorial'
UNION ALL SELECT 42883,0,0,42856,42,0,'Chiyu - Drop Skull tutorial'
UNION ALL SELECT 42884,0,0,42840,12,5,'Shade of the Hexxer - Be Raptor finale'
UNION ALL SELECT 42884,1,0,42841,12,5,'Shade of the Hexxer - Be Raptor finale'
UNION ALL SELECT 42884,2,0,42842,14,5,'Shade of the Hexxer - Be Raptor finale'
UNION ALL SELECT 42884,3,0,42843,12,5,'Shade of the Hexxer - Be Raptor finale'
UNION ALL SELECT 42884,4,0,42844,12,5,'Shade of the Hexxer - Be Raptor finale'
UNION ALL SELECT 42884,5,0,42846,12,5,'Shade of the Hexxer - Be Raptor finale'
UNION ALL SELECT 42884,6,0,42849,12,5,'Shade of the Hexxer - Be Raptor finale'
UNION ALL SELECT 42884,7,0,42850,14,5,'Shade of the Hexxer - Be Raptor finale'
UNION ALL SELECT 42941,0,0,42845,12,5,'Bloodlord Mandokir - Be Raptor finale'
UNION ALL SELECT 42941,1,0,42847,12,5,'Bloodlord Mandokir - Be Raptor finale'
UNION ALL SELECT 42941,2,0,42848,12,5,'Bloodlord Mandokir - Be Raptor finale'
) x JOIN `broadcast_text` b ON b.`ID`=x.bt;
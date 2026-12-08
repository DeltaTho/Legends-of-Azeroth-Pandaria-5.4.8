-- Stranglethorn Vale (S5, A2 E-SR): See Raptor 26359 / 26773, the Mind Vision (zone_stranglethorn_zg_visions.cpp).
-- Sourced: Phase.dbc 234 "Zul'Gurub Mind Vision" (granted by 79821); the 4.3.4-sniffed scenery is retail's vision cast (comments
-- 2011-11-26, 2012-02-23: the old Zul'Gurub stood empty for others); Mandokir's lines bt 42745-42748 and their order (wiki
-- transcript). Ours: the scenery assignment by level / role (dossier A2 F-1), 82401's point, the TextRange, DONT_SAVE.

-- F-1 (part): the level 81-82 scenery (Workers 42825, Behemoths 42834, Bat Riders 42837, Raptors 42838; 123 spawns) out of the open
-- world into phase 234. They are IMMUNE_TO_PC | IMMUNE_TO_NPC and have no AI.
UPDATE `creature` SET `phaseId`=234, `phaseMask`=1 WHERE `map`=0 AND `id` IN (42825,42834,42837,42838)
  AND `position_x` BETWEEN -12450 AND -11650 AND `position_y` BETWEEN -2050 AND -1150;

-- F-2 (part): Teleport Out H (82401) exists in neither TDB: [ours] 3 yd in front of Hu'rala (guid 372310), facing her, as 82399 sits
-- 2.2 yd from Thaalia. 79834 / 79845 (the teleport-in point and the hatchling) are in mop already (= both TDBs).
DELETE FROM `spell_target_position` WHERE `id`=82401 AND `effIndex`=0;
INSERT INTO `spell_target_position` (`id`,`effIndex`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(82401,0,0,-12082.9,-855.5,51.4,4.381);

-- F-3 (part): the phase aura must not survive a logout (the login hook moves a player inside the walls out) [ours]
DELETE FROM `spell_custom_attribute` WHERE `spell`=79821 AND `attribute`='SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB';
INSERT INTO `spell_custom_attribute` (`spell`,`attribute`,`comment`) VALUES
(79821,'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB','Zul''Gurub Mind Vision (See Raptor phase 234)');

-- Scripts: the hatchling (vehicle 926) and Mandokir; Teleport Out Master picks the faction's teleport
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_stv_see_raptor_hatchling' WHERE `entry`=42840;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_stv_see_raptor_mandokir' WHERE `entry`=42842;
DELETE FROM `spell_script_names` WHERE `spell_id`=82404;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (82404,'spell_stv_see_raptor_teleport_out_master');

-- Mandokir's four lines (say; heard by the vision's player only)
DELETE FROM `creature_text` WHERE `CreatureID`=42842;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 42842,b.`ID`-42745,0,b.`Text`,12,0,100,0,0,0,0,b.`ID`,5,'Bloodlord Mandokir (See Raptor) - vision line'
FROM `broadcast_text` b WHERE b.`ID` BETWEEN 42745 AND 42748;
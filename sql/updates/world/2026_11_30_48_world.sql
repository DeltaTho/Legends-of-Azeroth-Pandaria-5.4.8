-- Ashenvale: 13888 Vortex (and the Alliance twin 13886) - the Whirling Vortex flies (dossier F, F-2). Ships with
-- zone_ashenvale_vehicles.cpp (npc_vortex_whirling_vortex, spell_vortex_return_to_the_vortex).
-- Until now the vortex's SmartAI started its path on summon, before the player boarded; boarding the CAN_CONTROL seat charmed
-- it (Unit::SetCharmedBy: MoveIdle + MovementExpired, no MovementInform), so it hovered beside The Vortex and the rider could
-- not leave: the quest could not be done. The script replaces the SmartAI (its rows go; the same path 34322 points are in the
-- script), starts the ascent after boarding, circles Lord Magmathar, credits on his death and brings the rider back down.
-- Lord Magmathar's death now tells every vortex within 120 yd (retail 65236 "Lord Magmathar On Death" hit the vortexes within
-- 100 yd and gave 65237's kill credit to their riders), not only his killer: a DoT or a pet-less kill still counts (the
-- Lightning-only rule of the 2011 comments is a retail bug, F.md). Sourced: the Teleport to Safety spot (65235, both TDBs).
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_vortex_whirling_vortex' WHERE `entry`=34322;
DELETE FROM `smart_scripts` WHERE `entryorguid`=34322 AND `source_type`=0;
UPDATE `smart_scripts` SET `target_type`=11,`target_param1`=34322,`target_param2`=120,`target_param3`=0,
 `comment`='Lord Magmathar - On Death - Set Data 0 1 on the Whirling Vortexes within 120 yd'
 WHERE `entryorguid`=34295 AND `source_type`=0 AND `id`=5 AND `action_type`=45;
DELETE FROM `spell_target_position` WHERE `id`=65235;
INSERT INTO `spell_target_position` (`id`,`effIndex`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(65235,0,1,2495.64,-1311.38,135.033,0);
DELETE FROM `spell_script_names` WHERE `spell_id`=65233;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(65233,'spell_vortex_return_to_the_vortex');

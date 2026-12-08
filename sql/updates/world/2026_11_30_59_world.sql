-- Ashenvale (Horde), S6: Raynewood Laughing Sisters alive again (dossier G P7, draft G_09; orchestrator ruling R7).
-- Sourced (both TDBs): 4054 is a live mob (StandState 0, unit_flags 0, flags_extra 64 = no XP at kill, only the flee row; mop had
--   StandState 7, IMMUNE_TO_PC, SPELLCLICK and CIVILIAN 2); the corpses are entry 34426, 17 spawns on the TDB spots, standing
--   (mop 51, wandering 3 yd, 30 of them on a 4054 spot).
-- Ours: 4054 unit_flags 0x8000 kept from mop (TDB 0; not an immunity or combat flag); corpse respawn 300 s as mop (TDB 120 is
--   the sniff default).
-- Ours (interim, until the Alliance pass rebuilds 13928 Recover the Fallen with 82824): mop's spellclick + "add item 46543,
--   despawn" moves from 4054 to the corpses 34426, and only a player with 13928 incomplete can click them.
-- Raynewood Retreat: the live Laughing Sisters 4054 (77) were turned into corpses for 13928 Recover the Fallen:
-- template addon StandState 7 (dead), unit_flags + IMMUNE_TO_PC, npcflag SPELLCLICK, spellclick 82781 + SmartAI "add item
-- 46543, despawn". Both TDBs: 4054 is a live mob (StandState 0, unit_flags 0, only the flee row) and the corpses are the
-- separate entry 34426 (template aura 29266 + 82781 Loot FX), 17 spawns. mop has 51 x 34426, 30 of them on a 4054 spot.
-- Horde side: 77 unattackable "dead" sisters, the Vanguards 34366 have no one to fight (E hand-off; Stalemate text).
UPDATE `creature_template` SET `unit_flags`=32768,`npcflag`=0,`flags_extra`=64 WHERE `entry`=4054;
UPDATE `creature_template_addon` SET `StandState`=0 WHERE `entry`=4054;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=4054 AND `spell_id`=82781;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4054 AND `source_type`=0 AND `id` IN (1,2);
-- the interim 13928 mechanism moves to the corpses (ours, until the Alliance pass rebuilds 13928)
UPDATE `creature_template` SET `npcflag`=16777216,`AIName`='SmartAI' WHERE `entry`=34426;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=34426 AND `spell_id`=82781;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES (34426,82781,1,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=34426 AND `SourceEntry`=82781;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,34426,82781,0,0,47,0,13928,8,0,0,0,0,'','Laughing Sister (corpse) - spellclick only while Recover the Fallen is incomplete');
DELETE FROM `smart_scripts` WHERE `entryorguid`=34426 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34426,0,0,1,73,0,100,0,0,0,0,0,0,56,46543,1,0,0,0,0,7,0,0,0,0,0,0,0,0,'Laughing Sister (corpse) - On SpellClick - Add Item Laughing Sister''s Corpse'),
(34426,0,1,0,61,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Laughing Sister (corpse) - Linked - Despawn');
DELETE FROM `creature_addon` WHERE `guid` IN (238843,238856,238912,238914,239032,239046,239047,239048,239058,239059,239060,239061,239062,239063,239276,239321,239336,239337,239367,239417,239418,239471,239673,239674,239677,239733,239734,239735,239736,239737,239738,239739,239740,239741,239743,239744,239745,239746,239747,239748,239751,239752,239753,239756,239757,239762,239767,239774,239777,239779,239780);
DELETE FROM `creature` WHERE `map`=1 AND `zoneId`=331 AND `id`=34426 AND `guid` IN (238843,238856,238912,238914,239032,239046,239047,239048,239058,239059,239060,239061,239062,239063,239276,239321,239336,239337,239367,239417,239418,239471,239673,239674,239677,239733,239734,239735,239736,239737,239738,239739,239740,239741,239743,239744,239745,239746,239747,239748,239751,239752,239753,239756,239757,239762,239767,239774,239777,239779,239780);
DELETE FROM `creature` WHERE `guid` BETWEEN 3147420 AND 3147436;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawntimesecs_max`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`npcflag2`,`unit_flags`,`unit_flags2`,`dynamicflags`,`ScriptName`,`walk_mode`,`VerifiedBuild`) VALUES
(3147420,34426,1,331,426,1,1,0,0,0,0,2804.47,-1809.89,204.65,1.11701,300,0,0,0,391,0,0,0,0,0,0,0,'',0,0) /* TDB 1210 guid 269647 */,
(3147421,34426,1,331,426,1,1,0,0,0,0,2802.12,-1861.31,191.201,1.11701,300,0,0,0,391,0,0,0,0,0,0,0,'',0,0) /* TDB 1210 guid 269648 */,
(3147422,34426,1,331,426,1,1,0,0,0,0,2787.78,-1827.15,202.572,1.11701,300,0,0,0,391,0,0,0,0,0,0,0,'',0,0) /* TDB 1210 guid 269649 */,
(3147423,34426,1,331,426,1,1,0,0,0,0,2771.17,-1863.64,192.646,1.11701,300,0,0,0,391,0,0,0,0,0,0,0,'',0,0) /* TDB 1210 guid 269650 */,
(3147424,34426,1,331,426,1,1,0,0,0,0,2760.5,-1890.9,191.413,1.11701,300,0,0,0,391,0,0,0,0,0,0,0,'',0,0) /* TDB 1210 guid 269651 */,
(3147425,34426,1,331,426,1,1,0,0,0,0,2718.82,-1917.91,190.925,1.11701,300,0,0,0,391,0,0,0,0,0,0,0,'',0,0) /* TDB 1210 guid 269652 */,
(3147426,34426,1,331,426,1,1,0,0,0,0,2705.14,-1830.62,194.185,1.11701,300,0,0,0,391,0,0,0,0,0,0,0,'',0,0) /* TDB 1210 guid 269653 */,
(3147427,34426,1,331,426,1,1,0,0,0,0,2642.78,-1771.88,186.389,1.11701,300,0,0,0,391,0,0,0,0,0,0,0,'',0,0) /* TDB 1210 guid 269654 */,
(3147428,34426,1,331,426,1,1,0,0,0,0,2631.78,-1810.06,185.784,1.11701,300,0,0,0,391,0,0,0,0,0,0,0,'',0,0) /* TDB 1210 guid 269655 */,
(3147429,34426,1,331,426,1,1,0,0,0,0,2627.71,-1736.68,178.104,1.11701,300,0,0,0,391,0,0,0,0,0,0,0,'',0,0) /* TDB 1210 guid 269656 */,
(3147430,34426,1,331,426,1,1,0,0,0,0,2626.46,-1859.68,182.038,1.11701,300,0,0,0,391,0,0,0,0,0,0,0,'',0,0) /* TDB 1210 guid 269657 */,
(3147431,34426,1,331,426,1,1,0,0,0,0,2602.65,-1797.29,160.519,1.11701,300,0,0,0,391,0,0,0,0,0,0,0,'',0,0) /* TDB 1210 guid 269658 */,
(3147432,34426,1,331,426,1,1,0,0,0,0,2560.84,-1769.1,151.678,1.11701,300,0,0,0,391,0,0,0,0,0,0,0,'',0,0) /* TDB 1210 guid 269659 */,
(3147433,34426,1,331,426,1,1,0,0,0,0,2544.35,-1736.52,159.385,1.11701,300,0,0,0,391,0,0,0,0,0,0,0,'',0,0) /* TDB 1210 guid 269660 */,
(3147434,34426,1,331,426,1,1,0,0,0,0,2504.14,-1689.38,141.219,1.11701,300,0,0,0,391,0,0,0,0,0,0,0,'',0,0) /* TDB 1210 guid 269661 */,
(3147435,34426,1,331,426,1,1,0,0,0,0,2503.86,-1808.56,134.053,1.11701,300,0,0,0,391,0,0,0,0,0,0,0,'',0,0) /* TDB 1210 guid 269662 */,
(3147436,34426,1,331,4705,1,1,0,0,0,0,2471.78,-1692.31,134.022,1.11701,300,0,0,0,391,0,0,0,0,0,0,0,'',0,0) /* TDB 1210 guid 269663 */;

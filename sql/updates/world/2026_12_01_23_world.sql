-- Stonetalon Mountains (Horde), scope C: 26058 In Defense of Krom'gar Fortress - data half of event C-1.
-- ONLY TOGETHER WITH THE C-1 SCRIPT (zone_stonetalon_fortress.cpp): without it the click puts the gunner in phase mask 2
-- (fortress and every plane gone) while he sits in the gun (the core removes the caster's half when he leaves). The script
-- drops that half and the gun's phase effect, keeps the CONTROL_VEHICLE effect, and keeps the static guns from despawning.
-- Sourced: quest text "Take control of a heavy gun"; comment 2011-01-27 "Use the guns where you took the quest";
-- comment 2012-04-19 [+13] names the aura "Control Goblin Heavy Gun" (78286, 10 min = DBC duration 600000).
-- Ours: the click spell (no source names it; 78286 is the only spell with CONTROL_VEHICLE on a target and the gun's name),
-- the quest condition, the script names, no phase while seated.
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=41895;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES (41895,78286,1,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=41895 AND `SourceEntry`=78286;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,41895,78286,0,0,9,0,26058,0,0,0,0,0,'','Goblin Heavy Gun - spellclick only with 26058 in progress');
-- The client offers the click only on a unit with UNIT_NPC_FLAG_SPELLCLICK (0x01000000); the template had npcflag 0.
UPDATE `creature_template` SET `npcflag`=`npcflag`|16777216, `ScriptName`='npc_stonetalon_goblin_heavy_gun' WHERE `entry`=41895;
DELETE FROM `spell_script_names` WHERE `spell_id`=78286;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (78286,'spell_stonetalon_control_heavy_gun');

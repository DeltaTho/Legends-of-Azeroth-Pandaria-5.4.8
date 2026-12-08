-- Ashenvale: 13947 Blastranaar! - the bombing run (dossier E, finding E1). Ships with zone_ashenvale_vehicles.cpp
-- (npc_blastranaar_thraka, npc_blastranaar_wind_rider, spell_blastranaar_explosive_impact, spell_blastranaar_return_to_base).
-- Until now the quest could not be completed (no option, no vehicle, no credit), which also blocks 13879 Thunder Peak and its
-- chain (2026_11_30_40).
-- Sourced: Thraka's option "I am to bomb Astranaar! Captain Goggath's orders." (wiki Notes, comment 2010-07-09 [+195]; BT 34604)
-- while 13947 is incomplete; the Furious Wind Rider 34433 (faction 29 as both TDBs) with 1 Throw Explosive 65489 and 3 Return to
-- Base! 65481 (wiki Notes); the bombs (28888, 10 yd) hit Astranaar Sentinels 34494 and Throwers 34492 only (the objectives);
-- the bombing layer (59 sentinels, 8 throwers, 9 thrower bunnies, in neither TDB nor on Wowhead's map) is the rider's phase
-- 170 (65469 effect 2; comment 2011-07-29 "a phasing issue ... when your vehicle crosses the phase boundary"): until now it
-- stood in phase 0, a level-40 hostile crowd in Astranaar for every Horde visitor and doubled guards for the Alliance.
-- 65498 See Invis Quest Aura goes to RewardDisplaySpell: still cast at the reward, no longer offered on the quest screen (E13,
-- handed over by S4).
-- Inferred: VehicleId 417 (ruling R9; no source has 34433's: the ids were handed out in creature order around it, 417 is unused
-- and is a one-seat flyer, seat 4326 CAN_CONTROL | CAN_CAST, no CAN_ENTER_OR_EXIT, attachment 21 like the Watch Wind Rider's
-- 398). The rider flies (creature_template_movement Flight 1).
-- Ours: the targets stand passive (a phased rider is never shot at; the cosmetic arrows of the 2011 comment are not built);
-- the bunnies stand still (both TDBs: no spawns to compare; they are invisible markers); 65478's summon spot beside Thraka
-- (no TDB row; = the script's landing); 65469 is not saved at logout (the ride ends with the session; the script puts a
-- player who logs in in the air back at the landing); the bombs start no combat (DONT_SET_IN_COMBAT_STATE).
UPDATE `creature` SET `phaseId`=170 WHERE `id` IN (34494,34492,34501) AND `map`=1 AND `zoneId`=331;
UPDATE `creature` SET `MovementType`=0,`wander_distance`=0 WHERE `id`=34501 AND `map`=1;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (34494,34492) AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (34494,34492) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34494,0,0,0,11,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Astranaar Sentinel - On Respawn - Set Passive'),
(34492,0,0,0,11,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Astranaar Thrower - On Respawn - Set Passive');
DELETE FROM `gossip_menu_option` WHERE `MenuID`=10510 AND `OptionID`=1;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(10510,1,0,'I am to bomb Astranaar! Captain Goggath''s orders.',34604,1,1,0,0,0,0,'',0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10510 AND `SourceEntry`=1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=28888;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10510,1,0,0,47,0,13947,8,0,0,0,0,'','Thraka - bombing option while Blastranaar! is incomplete'),
(13,3,28888,0,0,31,0,3,34494,0,0,0,0,'','Blastranaar Explosive Impact - Astranaar Sentinel'),
(13,3,28888,0,1,31,0,3,34492,0,0,0,0,'','Blastranaar Explosive Impact - Astranaar Thrower');
UPDATE `creature_template` SET `ScriptName`='npc_blastranaar_thraka' WHERE `entry`=34429;
UPDATE `creature_template` SET `faction`=29,`VehicleId`=417,`spell1`=65489,`spell2`=0,`spell3`=65481,`AIName`='',`ScriptName`='npc_blastranaar_wind_rider' WHERE `entry`=34433;
DELETE FROM `creature_template_movement` WHERE `CreatureId`=34433;
INSERT INTO `creature_template_movement` (`CreatureId`,`Ground`,`Swim`,`Flight`,`Rooted`,`Chase`,`Random`,`InteractionPauseTimer`) VALUES
(34433,0,0,1,0,0,0,0);
DELETE FROM `spell_target_position` WHERE `id`=65478;
INSERT INTO `spell_target_position` (`id`,`effIndex`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(65478,0,1,3043.0,-503.0,206.3,3.70);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (28888,65481);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(28888,'spell_blastranaar_explosive_impact'),
(65481,'spell_blastranaar_return_to_base');
DELETE FROM `spell_custom_attribute` WHERE `spell` IN (65469,28888);
INSERT INTO `spell_custom_attribute` (`spell`,`attribute`,`comment`) VALUES
(65469,'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB','Ride Wind Rider (13947): the player''s half (phase 170) must not outlive the ride over a logout'),
(28888,'SPELL_ATTR0_CU_DONT_SET_IN_COMBAT_STATE','Blastranaar Explosive Impact (13947): the struck targets die by script; no fight');
UPDATE `quest_template` SET `RewardDisplaySpell`=65498,`RewardSpell`=0 WHERE `ID`=13947 AND `RewardSpell` IN (0,65498);

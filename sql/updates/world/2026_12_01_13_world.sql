-- Stonetalon Mountains (Horde), scope B: 26043 BEWARE OF CRAGJAW!
-- Sourced: Cragjaw 41064 swallows his target and swims about with it, 5% of its health a second, the victim can still
-- attack and cast, a pet or totem is eaten instead (Wowhead comments 2010-11-26 [+2], 2010-12-01 [+7], 2010-11-27 [+8],
-- 2011-03-03 [+23]); on land he stops, goes back and heals (2011-04-11 [+4], 2011-04-10, 2013-12-02).
-- Ours: the spell. No source names Cragjaw's bite; 79395 Grouper Bite is the Vashj'ir groupers' (Wowhead spell page,
-- comments 2010-12-28 / 2012-07-09), but it is the only 5.4.8 spell of that shape (CONTROL_VEHICLE on the biter, which the
-- victim casts, + 5%/s PERIODIC_DAMAGE_PERCENT on the victim, 5 s) and Cragjaw's vehicle 962 has the matching seat 8208
-- (UNCONTROLLED | CAN_ATTACK). Also ours: first bite at 75% of his health, then every 25-30 s in combat.
-- Swim-only movement: with Ground 0 a target on land is not "accessible" (Unit::isInAccessiblePlaceFor), so he evades.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=41064;
DELETE FROM `smart_scripts` WHERE `entryorguid`=41064 AND `source_type`=0 AND `id` IN (1,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(41064,0,1,0,2,0,100,1,0,75,0,0,0,86,79395,2,2,0,0,0,1,0,0,0,0,0,0,0,0,'Cragjaw - Between 0-75% Health - Victim casts Grouper Bite on Cragjaw (No Repeat)'),
(41064,0,2,0,0,0,100,0,25000,30000,25000,30000,0,86,79395,2,2,0,0,0,1,0,0,0,0,0,0,0,0,'Cragjaw - In Combat - Victim casts Grouper Bite on Cragjaw');
DELETE FROM `creature_template_movement` WHERE `CreatureId`=41064;
INSERT INTO `creature_template_movement` (`CreatureId`,`Ground`,`Swim`,`Flight`,`Rooted`) VALUES (41064,0,1,0,0);

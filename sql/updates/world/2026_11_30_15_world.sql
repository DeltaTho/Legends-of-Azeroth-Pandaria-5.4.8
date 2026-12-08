-- Ashenvale, 13842 Dread Head Redemption: Durak's demon form (44414) fights as a warlock with his felhunter.
-- Sourced (both TDBs, smart_scripts 44414 0-4, identical): Shadow Bolt 79932 every 3.4-4.7 s (caster movement), Corruption
-- 79930 every 22-27 s, Drain Life 79933 below 40 % every 14-21 s, Summon Felhunter 30842 once; wiki Notes: Durak has a
-- Felhunter Minion. Demon Armor 79934 is already his template aura. mop 44414 had only the scene (melee only, no felhunter).
-- Ours: the felhunter comes at the end of the transform script, after Set Faction 14, instead of the TDBs' out-of-combat timer:
-- 30842 is SUMMON_PET, which a creature turns into a guardian of SummonProperties 67 (SpellEffects.cpp:3451-3455), and
-- Minion::InitStats copies the owner's faction at the summon (TemporarySummon.cpp:424); cast while Durak is still friendly
-- (faction 125) the felhunter would stay friendly. Category 2 makes it a controllable guardian with PetAI, react aggressive
-- for a creature owner (TemporarySummon.cpp:449-469), so it attacks Durak's target; it is unsummoned with him at his death
-- (Unit.cpp:12707 RemoveAllControlled).
DELETE FROM `smart_scripts` WHERE `entryorguid`=44414 AND `source_type`=0 AND `id` IN (5,6,7);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44414,0,5,0,0,0,100,0,0,0,3400,4700,0,11,79932,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Durak - In Combat - Cast Shadow Bolt'),
(44414,0,6,0,0,0,100,0,5000,8000,22000,27000,0,11,79930,2,0,0,0,0,2,0,0,0,0,0,0,0,0,'Durak - In Combat - Cast Corruption'),
(44414,0,7,0,2,0,100,0,0,40,14000,21000,0,11,79933,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Durak - Between 0-40% Health - Cast Drain Life');
DELETE FROM `smart_scripts` WHERE `entryorguid`=4441400 AND `source_type`=9 AND `id`=8;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4441400,9,8,0,0,0,100,0,0,0,0,0,0,11,30842,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Durak - On Script - Cast Summon Felhunter');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=44414;

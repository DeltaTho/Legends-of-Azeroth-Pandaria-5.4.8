-- Ashenvale, 13805 Pierce Their Heart!: Gaivan Shadewalker (33777, spawn 238394, the stealthed Alliance druid in Dor'Danil
-- Barrow Den, on the Horde's way to the Forest Heart) starts no fight with Horde players and stays attackable.
-- Sourced: Wowhead replies 2010-11-25 .. 2010-12-14 (quest 13805, [+5] and others): he leaves un-flagged Horde alone.
-- Live: faction 80 is hostile to Horde players both ways (hostile.py) and his SmartAI was aggressive, so he attacked every Horde
-- player in range. Neither TDB sets a react state (their 33777 SmartAI = mop's rows 0-2); ours: DEFENSIVE one second after each
-- spawn / reset (the Burning Steppes 48432 pattern), which in this core starts no fight on sight but fights back when hit
-- (SmartAI::MoveInLineOfSight, core 3c445ab04). Simplification (ours): he also leaves PvP-flagged Horde alone. Faction, flags,
-- stealth, gossip and his Alliance quests 13792 / 13796 / 26472 are unchanged.
DELETE FROM `smart_scripts` WHERE `entryorguid`=33777 AND `source_type`=0 AND `id`=3;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33777,0,3,0,1,0,100,1,1000,1000,0,0,0,8,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Gaivan Shadewalker - Out of Combat (No Repeat) - Set React State Defensive');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=33777;

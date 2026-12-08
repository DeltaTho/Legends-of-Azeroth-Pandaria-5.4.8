-- Azshara, quest 14324 Full of Hot Water: the Scalding Water Lord comes for his summoner and uses his two abilities.
-- Sourced: wiki Full_of_Hot_Water / Wowhead 2010-11-24 [+4]: use the sponge at the stone "and the npc will appear";
--          2010-12-17 [+3] "hearing him talk superior a bunch of times" (he speaks at every summon); broadcast 36483
--          "Summoned by a fumbling $r? ..." (yell, addressed to the summoner's race); Wowhead NPC 36130
--          "Abilities (2)": Boiling Burn 81049, Searing Strike 81050 (wowhead\npc_36130.html).
-- DBC:     68422 Summon Scalding Water Lord (item 49176, spell focus 1633 = the stone 195711, 25 yd) puts him on the
--          focus object, i.e. inside the rock, for 90 s (SummonProperties 66: a timed despawn, in a fight or not,
--          and of his corpse too).
--          81049 aura 87 (fire damage taken +25 %) on the enemy, 30 s, range 11; 81050 weapon damage 110 % fire, melee.
-- Today:   id 0 moves him out of the rock to a fixed spot 16 yd north of it, id 1 yells to the closest player within
--          10 yd of that spot. The summoner stands up to 25 yd from the stone, so as a rule nobody is that close: the
--          row finds no target and is skipped (SMART_ACTION_TALK has no talker then), and he waits where he stands
--          until somebody walks into his aggro range. He has the abilities only as creature_template spell1/spell2,
--          which SmartAI never casts, so he only melees.
-- Now:     he still steps out of the rock (id 0, unchanged), yells at the player who summoned him wherever that
--          player stands (id 1: the summoner is the event's invoker) and attacks him (id 5). The spot outside the rock
--          becomes his home (id 4): a Lord whose fight ends without his death (the summoner died or ran) goes back
--          there, not into the rock, and attacks whoever comes near as any hostile creature does. The 90 s of the
--          summon count only while he is alive and out of combat (npc_azshara_scalding_water_lord,
--          zone_azshara_b1.cpp): he is not taken away in mid-fight, his body lies its normal time to be looted, and
--          unfought he is gone 90 s after the summon or after his last fight. The sponge is not used up, so he can
--          be summoned again. Each summon is its own Lord and goes for its own summoner.
-- Ours:    the timers of the two abilities, his home outside the rock, that the 90 s pause in a fight, and keeping the step out of the rock (no source
--          says where exactly he appears).
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='npc_azshara_scalding_water_lord' WHERE `entry`=36130;
DELETE FROM `smart_scripts` WHERE `entryorguid`=36130 AND `source_type`=0 AND `id` IN (0,1,2,3,4,5);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
 `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,
 `action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,
 `target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36130,0,0,1,54,0,100,0,0,0,0,0,0,62,1,0,0,0,0,0,1,0,0,0,0,4250.78,-7843.02,6.1289,4.78876,'Scalding Water Lord - On Just Summoned - Teleport Self out of the Stone of the Scalding Water Lords'),
(36130,0,1,4,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Scalding Water Lord - Linked To Id 0 - Yell Line 0 to the Summoner'),
(36130,0,2,0,0,0,100,0,3000,5000,20000,25000,0,11,81049,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scalding Water Lord - In Combat - Cast Boiling Burn on Victim'),
(36130,0,3,0,0,0,100,0,6000,8000,9000,12000,0,11,81050,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scalding Water Lord - In Combat - Cast Searing Strike on Victim'),
(36130,0,4,5,61,0,100,0,0,0,0,0,0,101,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Scalding Water Lord - Linked To Id 1 - Set Home Position (outside the stone)'),
(36130,0,5,0,61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Scalding Water Lord - Linked To Id 4 - Attack the Summoner');

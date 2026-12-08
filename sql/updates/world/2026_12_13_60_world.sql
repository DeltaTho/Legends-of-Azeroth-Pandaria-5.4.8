-- Lost Isles (LI-C2): 25024 Repel the Paratroopers - the battle at the two ramps (dossier L5 B4; C++
-- loi_npc_ramp_drop_controller).
-- What the player sees: below the Warchief's Lookout, Orc Battlesworn hold the foot of each of the two ramps with Orc
-- Scouts above them; Alliance Paratroopers float down on parachutes onto the beach in front of each ramp every half
-- minute or so (at most two per ramp alive) and fight the orcs, who also take on the paratroopers already standing there;
-- neither side wins, a player who kills a paratrooper gets the credit.
-- Sourced: quest text (the battlesworn and scouts hold two ramps; planes drop paratroopers on the coast); comment 2014 [+4]
-- (the fight right beside the Lookout); the 32 defenders = TDB 12.1.0 phase 183 spawns 394257-394329 (none in mop: tdbonly),
-- positions and facings as TDB, template addons as before (no spawn addon: the TDB rows only give the sheath the
-- templates already have); 73429 Parachute.
-- Ours: phaseMask 16384 (183, as the camp), the per-spawn ScriptName of one scout per ramp (394263, 394325: the drop
-- controller), the drops (C++), the orcs' 3-6 s "attack the nearest paratrooper within 20 yd" (static NPCs never start a
-- fight), creature_sparring_template (paratroopers 55 %: NPC damage leaves a player enough for the credit; orcs 85 %).
-- LI-P's 39069 beach port (3153754-3153766) stands 50+ yd from both ramps: nothing stacks on its spots. Two of LS's kept
-- static 39042 (371888, 371890) stand among the east ramp's orcs: they are the first opponents there.
-- The camp copies of 39044 (Lookout) have no paratrooper within 20 yd: the new SAI does nothing there.
DELETE FROM `creature` WHERE `guid` BETWEEN 3152900 AND 3152931;
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 3152900 AND 3152931;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`wander_distance`,`MovementType`,`ScriptName`) VALUES
(3152900,39068,648,4720,0,1,16384,0,1703.62,2815.79,36.3903,1.59865,120,0,0,''), -- TDB 1210 394257
(3152901,39068,648,4720,0,1,16384,0,1703.4,2835.54,24.3998,1.48884,120,0,0,'npc_li_ramp_drop_controller'), -- TDB 1210 394263
(3152902,39044,648,4720,4912,1,16384,0,1704.24,2859.21,12.243,2.32415,120,0,0,''), -- TDB 1210 394271
(3152903,39044,648,4720,4912,1,16384,0,1708.03,2864.36,11.2967,1.83587,120,0,0,''), -- TDB 1210 394272
(3152904,39044,648,4720,4912,1,16384,0,1714.56,2867.35,11.0562,1.42554,120,0,0,''), -- TDB 1210 394274
(3152905,39044,648,4720,4912,1,16384,0,1711.01,2866.27,11.1564,1.97023,120,0,0,''), -- TDB 1210 394275
(3152906,39044,648,4720,4912,1,16384,0,1702.49,2853.75,12.3958,1.94892,120,0,0,''), -- TDB 1210 394276
(3152907,39044,648,4720,4912,1,16384,0,1702.89,2856.63,12.3952,2.07753,120,0,0,''), -- TDB 1210 394277
(3152908,39044,648,4720,4912,1,16384,0,1705.34,2862.17,11.8384,2.64442,120,0,0,''), -- TDB 1210 394278
(3152909,39044,648,4720,4912,1,16384,0,1717.9,2867.97,10.9383,1.79447,120,0,0,''), -- TDB 1210 394280
(3152910,39044,648,4720,4912,1,16384,0,1721.14,2868.36,10.6333,1.3354,120,0,0,''), -- TDB 1210 394287
(3152911,39044,648,4720,4912,1,16384,0,1724.08,2868.41,10.4253,1.65726,120,0,0,''), -- TDB 1210 394288
(3152912,39044,648,4720,4912,1,16384,0,1732.33,2868.5,10.3529,1.5618,120,0,0,''), -- TDB 1210 394289
(3152913,39068,648,4720,4912,1,16384,0,1750.83,2849.17,42.1519,2.11955,120,0,0,''), -- TDB 1210 394290
(3152914,39044,648,4720,4912,1,16384,0,1729.74,2868.43,10.3,1.15048,120,0,0,''), -- TDB 1210 394291
(3152915,39044,648,4720,4912,1,16384,0,1727.26,2868.48,10.3005,0.852265,120,0,0,''), -- TDB 1210 394292
(3152916,39044,648,4720,4914,1,16384,0,1855.82,2757.1,13.8325,0.709042,120,0,0,''), -- TDB 1210 394307
(3152917,39044,648,4720,4914,1,16384,0,1846.5,2749.87,14.8479,2.19912,120,0,0,''), -- TDB 1210 394308
(3152918,39044,648,4720,4914,1,16384,0,1851.37,2754.93,13.7621,2.02458,120,0,0,''), -- TDB 1210 394309
(3152919,39044,648,4720,4914,1,16384,0,1853.45,2756.52,13.7032,1.91986,120,0,0,''), -- TDB 1210 394310
(3152920,39044,648,4720,4914,1,16384,0,1847.92,2751.46,14.2069,2.14675,120,0,0,''), -- TDB 1210 394311
(3152921,39044,648,4720,4914,1,16384,0,1849.65,2753.18,13.9308,2.00713,120,0,0,''), -- TDB 1210 394312
(3152922,39044,648,4720,4914,1,16384,0,1858.21,2757.67,13.9432,0.918245,120,0,0,''), -- TDB 1210 394314
(3152923,39044,648,4720,4914,1,16384,0,1860.23,2757.5,14.1702,1.09338,120,0,0,''), -- TDB 1210 394315
(3152924,39044,648,4720,4914,1,16384,0,1862.43,2757.52,14.3959,1.20288,120,0,0,''), -- TDB 1210 394316
(3152925,39044,648,4720,4914,1,16384,0,1864.25,2757.25,14.8416,1.97921,120,0,0,''), -- TDB 1210 394317
(3152926,39044,648,4720,4914,1,16384,0,1868.02,2755.33,15.9637,1.97349,120,0,0,''), -- TDB 1210 394319
(3152927,39044,648,4720,4914,1,16384,0,1866.2,2756.58,15.4281,1.38525,120,0,0,''), -- TDB 1210 394321
(3152928,39044,648,4720,4914,1,16384,0,1869.86,2754,16.4285,2.37648,120,0,0,''), -- TDB 1210 394322
(3152929,39068,648,4720,4914,1,16384,0,1885.06,2736.96,36.8752,2.25441,120,0,0,''), -- TDB 1210 394324
(3152930,39068,648,4720,4914,1,16384,0,1872.5,2738.12,27.053,1.88008,120,0,0,'npc_li_ramp_drop_controller'), -- TDB 1210 394325
(3152931,39068,648,4720,4914,1,16384,0,1845.17,2727.44,27.9153,1.00719,120,0,0,''); -- TDB 1210 394329

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 39044 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39044 AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39044,0,0,0,1,0,100,0,3000,6000,3000,6000,0,49,0,0,0,0,0,0,19,39042,20,0,0,0,0,0,0,'Orc Battlesworn - Out of Combat - Attack the nearest Alliance Paratrooper within 20 yd');

DELETE FROM `creature_sparring_template` WHERE `creature_id` IN (39042, 39044, 39068);
INSERT INTO `creature_sparring_template` (`creature_id`,`health_limit_pct`,`comment`) VALUES
(39042, 55, 'Alliance Paratrooper - the ramp battle (25024): NPC damage leaves a player the kill credit'),
(39044, 85, 'Orc Battlesworn - the ramp battle (25024): holds the ramp'),
(39068, 85, 'Orc Scout - the ramp battle (25024): holds the ramp');

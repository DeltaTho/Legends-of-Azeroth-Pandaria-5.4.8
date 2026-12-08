-- Northern Stranglethorn: Bloodlord Mandokir appears for his quest (H Grom'gol, A Rebel Camp) and runs off with the hatchling.
--
-- Before: one static Mandokir 42790 (guid 312704) stood at the Grom'gol cauldron for everybody and offered Bloodlord Mandokir
-- (H 26334) to any Horde player; the Alliance quest (A 26748) had no Mandokir in the Rebel Camp, so Alliance had to walk into
-- the Horde camp. Nimboya / Osborn said nothing on accept. At turn-in the reward spells 79783 / 82340 summon the running Mandokir
-- 42799 / 43989 (SummonProperties 492: personal), but 79783 had no destination, neither runner had any AI, and the player's
-- hatchling kept following after it was "given" to him.
--
-- Sourced (wiki Bloodlord_Mandokir_(quest), comments 2010-12-27 [+6] "phased questline", 2012-09-09 [+13], 2011-06-17 [+12],
-- 2011-03-22 [+8], 2011-05-02 [+53], 2011-01-19; Wowhead pins 38.4,48.6 Grom'gol and 47.2,10.4/10.6 Rebel Camp):
-- - he appears after Skullsplitter Mojo (H) at the cauldron, sword at Nimboya, and after A Physical Specimen (A) in the Rebel Camp
--   threatening Osborn; the quest giver is gone after the quest;
-- - on accept Nimboya: "Do it! Give him de raptor! ..." (broadcast 42700), Osborn: "Do something." (44326);
-- - at turn-in he runs off with your raptor, over the bridge towards Bambala, stops at the intersection at 54.5,43.3, says "I think
--   I lost them." (42701) and vanishes; the raptor runs with him.
-- Built:
-- - phases 340 (Grom'gol, area 117) and 523 (Rebel Camp, area 99): Phase.dbc ids no spell grants and nothing else in mop_world
--   uses (checked on all local branches); phase_area + conditions 26: Mojo / A Physical Specimen rewarded and Bloodlord Mandokir
--   not rewarded. The Grom'gol spawn moves to phase 340; a second spawn 3156000 in phase 523 at 82340's sniffed destination (2.7 yd
--   from Osborn, facing him).
-- - accept lines spoken by Nimboya / Osborn to the player only (TextRange 5);
-- - 79783's destination: the Grom'gol Mandokir's spot (82340's is the Rebel Camp spot, already in mop);
-- - the runners (private to the player): immune, tell the player's hatchling to follow them (data 0 3 / 0 5), run the road,
--   say 42701 to the player at the end, send the hatchling data 0 4 (it despawns) and despawn 2 s later; 300 s backstop (ours). The
--   hatchling is found within 1000 yd (walk round 1: one left behind at the hand-over still leaves with him). The runner takes the
--   player's faction from the ALLY summon; a timed list sets it back to the template's 190 on the next update (TDB faction).
-- Ours (plan Q3, pending: full road run): the routes. Both end at 54.5,43.3 = (-12200.2,-490.8), 45 yd north of the
-- Arena / Duskwood / Booty Bay signpost (-12205.7,-536). Horde: from Grom'gol east to the Grom'gol / Arena / Booty Bay signpost
-- (-12168,-230) (straight-line points checked on the terrain: no water), then over the rope bridge across the river
-- (-12180,-302) -> (-12156,-398) (vmap Ropebridge.wmo, liquid below) to the end: about 730 yd, ~90 s at run speed.
-- Alliance: the Rebel Camp hill road as sniffed in both TDBs (path 590401, camp down to -11513,-322), then the three rope bridges
-- on the way south (river at -11612,-282 -> -11692,-226; ravines at -11732,-178 -> -11776,-90 and -11920,-66 -> -12008,-114),
-- the signpost, and the river bridge as the Horde ("after crossing the river the second time"): about 1370 yd, ~170 s.
-- The two first Alliance bridge legs are moved 4 yd sideways onto the middle of the deck (a lateral vmap scan found the deck 2-8 yd
-- beside the straight line between the drafted ends), so even a straight-line fallback stays on the planks.
-- Waypoint movement is point by point with path finding (SmartAI::StartPath / MovePoint), every leg under 200 yd.
UPDATE `creature` SET `phaseId`=340 WHERE `guid`=312704 AND `id`=42790;
DELETE FROM `creature` WHERE `guid`=3156000;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawntimesecs_max`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`npcflag2`,`unit_flags`,`unit_flags2`,`dynamicflags`,`ScriptName`,`walk_mode`,`VerifiedBuild`) VALUES
(3156000,42790,0,33,99,1,1,523,0,11288,0,-11306.9,-191.402,75.4659,0.966825,300,0,0,0,933800,0,0,0,0,0,0,0,'',0,0);
DELETE FROM `phase_area` WHERE (`AreaId`=117 AND `PhaseId`=340) OR (`AreaId`=99 AND `PhaseId`=523);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(117,340,'Northern Stranglethorn - Grom''gol: Bloodlord Mandokir (H), from Skullsplitter Mojo until Bloodlord Mandokir'),
(99,523,'Northern Stranglethorn - Rebel Camp: Bloodlord Mandokir (A), from A Physical Specimen until Bloodlord Mandokir');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=26 AND ((`SourceGroup`=340 AND `SourceEntry`=117) OR (`SourceGroup`=523 AND `SourceEntry`=99));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,340,117,0,0,8,0,26332,0,1,0,0,0,'','Grom''gol Mandokir phase - Skullsplitter Mojo rewarded'),
(26,340,117,0,0,8,0,26334,0,1,1,0,0,'','Grom''gol Mandokir phase - Bloodlord Mandokir (H) not rewarded'),
(26,523,99,0,0,8,0,26747,0,1,0,0,0,'','Rebel Camp Mandokir phase - A Physical Specimen rewarded'),
(26,523,99,0,0,8,0,26748,0,1,1,0,0,'','Rebel Camp Mandokir phase - Bloodlord Mandokir (A) not rewarded');

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (42790,42799,43989) AND `ScriptName`='';
DELETE FROM `creature_text` WHERE (`CreatureID`=2497 AND `GroupID`=20) OR (`CreatureID`=43884 AND `GroupID`=0) OR (`CreatureID` IN (42799,43989) AND `GroupID`=0);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(2497,20,0,'Do it!  Give him de raptor!  I don''t like havin'' this sword in my face!',12,0,100,0,0,0,0,42700,5,'Nimboya - on Bloodlord Mandokir (H) accepted'),
(43884,0,0,'Do something.',12,0,100,0,0,0,0,44326,5,'Osborn Obnoticus - on Bloodlord Mandokir (A) accepted'),
(42799,0,0,'I think I lost them.',12,0,100,0,0,0,0,42701,5,'Bloodlord Mandokir - end of his run (H)'),
(43989,0,0,'I think I lost them.',12,0,100,0,0,0,0,42701,5,'Bloodlord Mandokir - end of his run (A)');
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (42790,42799,43989) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42790,0,0,0,19,0,100,0,26334,0,0,0,0,1,20,0,0,0,0,0,19,2497,30,0,0,0,0,0,0,'Bloodlord Mandokir - On Quest 26334 Accepted - Nimboya Say to the player'),
(42790,0,1,0,19,0,100,0,26748,0,0,0,0,1,0,0,0,0,0,0,19,43884,30,0,0,0,0,0,0,'Bloodlord Mandokir - On Quest 26748 Accepted - Osborn Say to the player'),
(42799,0,0,1,54,0,100,0,0,0,0,0,0,45,0,3,0,0,0,0,19,42736,1000,0,0,0,0,0,0,'Bloodlord Mandokir (run H) - On Summoned - Set Data 0 3 on the hatchling'),
(42799,0,1,2,61,0,100,0,0,0,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bloodlord Mandokir (run H) - Linked - Immune to PC/NPC'),
(42799,0,2,6,61,0,100,0,0,0,0,0,0,53,1,4279900,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bloodlord Mandokir (run H) - Linked - Start run'),
(42799,0,6,7,61,0,100,0,0,0,0,0,0,41,300000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bloodlord Mandokir (run H) - Linked - Despawn after 300 s (backstop)'),
(42799,0,7,0,61,0,100,0,0,0,0,0,0,80,4279901,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bloodlord Mandokir (run H) - Linked - Run faction script'),
(42799,0,3,4,58,0,100,0,0,4279900,0,0,0,1,0,0,0,0,0,0,23,0,0,0,0,0,0,0,0,'Bloodlord Mandokir (run H) - Run Ended - Say to the player'),
(42799,0,4,5,61,0,100,0,0,0,0,0,0,45,0,4,0,0,0,0,19,42736,1000,0,0,0,0,0,0,'Bloodlord Mandokir (run H) - Linked - Set Data 0 4 on the hatchling (despawn)'),
(42799,0,5,0,61,0,100,0,0,0,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bloodlord Mandokir (run H) - Linked - Despawn'),
(43989,0,0,1,54,0,100,0,0,0,0,0,0,45,0,5,0,0,0,0,19,42736,1000,0,0,0,0,0,0,'Bloodlord Mandokir (run A) - On Summoned - Set Data 0 5 on the hatchling'),
(43989,0,1,2,61,0,100,0,0,0,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bloodlord Mandokir (run A) - Linked - Immune to PC/NPC'),
(43989,0,2,6,61,0,100,0,0,0,0,0,0,53,1,4398900,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bloodlord Mandokir (run A) - Linked - Start run'),
(43989,0,6,7,61,0,100,0,0,0,0,0,0,41,300000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bloodlord Mandokir (run A) - Linked - Despawn after 300 s (backstop)'),
(43989,0,7,0,61,0,100,0,0,0,0,0,0,80,4398901,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bloodlord Mandokir (run A) - Linked - Run faction script'),
(43989,0,3,4,58,0,100,0,0,4398900,0,0,0,1,0,0,0,0,0,0,23,0,0,0,0,0,0,0,0,'Bloodlord Mandokir (run A) - Run Ended - Say to the player'),
(43989,0,4,5,61,0,100,0,0,0,0,0,0,45,0,4,0,0,0,0,19,42736,1000,0,0,0,0,0,0,'Bloodlord Mandokir (run A) - Linked - Set Data 0 4 on the hatchling (despawn)'),
(43989,0,5,0,61,0,100,0,0,0,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bloodlord Mandokir (run A) - Linked - Despawn');
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (4279901,4398901) AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4279901,9,0,0,0,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bloodlord Mandokir (run H) - Faction script - Set Faction Default (190, after the summon set the player''s)'),
(4398901,9,0,0,0,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bloodlord Mandokir (run A) - Faction script - Set Faction Default (190, after the summon set the player''s)');
-- Runner look as the quest giver and both TDBs (faction 190, same health modifier as 42790): level 85 like 42790 (mop had 1).
UPDATE `creature_template` SET `minlevel`=85, `maxlevel`=85, `exp`=3 WHERE `entry` IN (42799,43989);
DELETE FROM `spell_target_position` WHERE `id`=79783 AND `effIndex`=0;
INSERT INTO `spell_target_position` (`id`,`effIndex`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(79783,0,0,-12345.5,166.543,3.06047,2.53073);
DELETE FROM `waypoints` WHERE `entry` IN (4279900,4398900);
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`point_comment`) VALUES
(4279900,1,-12303.7,73.2,8.2,0,0,'Mandokir run (H) - out of Grom''gol'),
(4279900,2,-12262.0,-20.1,27.2,0,0,'Mandokir run (H) - towards the signpost'),
(4279900,3,-12220.2,-113.4,18.0,0,0,'Mandokir run (H) - towards the signpost'),
(4279900,4,-12168.0,-230.0,30.2,0,0,'Mandokir run (H) - Grom''gol / Arena / Booty Bay signpost'),
(4279900,5,-12180.0,-302.0,30.8,0,0,'Mandokir run (H) - rope bridge, north end'),
(4279900,6,-12156.0,-398.0,30.0,0,0,'Mandokir run (H) - rope bridge, south end'),
(4279900,7,-12200.2,-490.8,28.8,0,0,'Mandokir run (H) - the intersection, 54.5,43.3 (sourced end)'),
(4398900,1,-11328.6,-204.6,75.3,0,0,'Mandokir run (A) - Rebel Camp road (TDB path 590401 node 1)'),
(4398900,2,-11368.8,-212.9,75.3,0,0,'Mandokir run (A) - Rebel Camp road (node 3)'),
(4398900,3,-11381.8,-226.2,73.6,0,0,'Mandokir run (A) - down the hill (node 5)'),
(4398900,4,-11382.7,-248.4,65.3,0,0,'Mandokir run (A) - down the hill (node 6)'),
(4398900,5,-11393.7,-283.2,58.6,0,0,'Mandokir run (A) - down the hill (node 8)'),
(4398900,6,-11434.1,-286.4,48.2,0,0,'Mandokir run (A) - down the hill (node 11)'),
(4398900,7,-11480.6,-296.1,36.1,0,0,'Mandokir run (A) - foot of the hill (node 13)'),
(4398900,8,-11513.5,-322.0,35.8,0,0,'Mandokir run (A) - foot of the hill (node 14)'),
(4398900,9,-11609.7,-278.7,39.2,0,0,'Mandokir run (A) - first rope bridge (river), east end'),
(4398900,10,-11689.7,-222.7,39.6,0,0,'Mandokir run (A) - first rope bridge, west end'),
(4398900,11,-11735.6,-179.8,40.4,0,0,'Mandokir run (A) - second rope bridge, south end'),
(4398900,12,-11779.6,-91.8,39.7,0,0,'Mandokir run (A) - second rope bridge, north end'),
(4398900,13,-11920.0,-66.0,39.8,0,0,'Mandokir run (A) - third rope bridge, east end'),
(4398900,14,-12008.0,-114.0,40.6,0,0,'Mandokir run (A) - third rope bridge, west end'),
(4398900,15,-12168.0,-230.0,30.2,0,0,'Mandokir run (A) - Grom''gol / Arena / Booty Bay signpost'),
(4398900,16,-12180.0,-302.0,30.8,0,0,'Mandokir run (A) - rope bridge over the river, north end (second crossing)'),
(4398900,17,-12156.0,-398.0,30.0,0,0,'Mandokir run (A) - rope bridge over the river, south end'),
(4398900,18,-12200.2,-490.8,28.8,0,0,'Mandokir run (A) - the intersection, 54.5,43.3 (sourced end)');
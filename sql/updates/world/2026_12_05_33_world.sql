-- Stranglethorn Vale (Cape), 26634 The Bane of Many A Pirate: every Lime Crate opening brings one Lime Thief; 26634 / 26635 crates and
-- cannonballs as both TDBs (internal notes F1.md F1-34a-d, F1-S19; gate SP-2 U6; plan S2).
-- What the player should see: opening a crate, a Lime Thief appears beside him, shouts one of her two lines and attacks; dodged, she
-- attacks the nearest Bloodsail; she is gone after 3 minutes or on death. No thieves stand on the shore before.
-- Sourced: "opening a crate makes a Lime Thief appear and attack you" (2010-11-24 [+11] + reply, 2011-12-03); "she attacks the nearest
-- Bloodsail" (2011-12-12 [+10] + reply; both TDBs lack IMMUNE_TO_NPC on 43542, and on Bloodsail Elder Magus 1653); neither TDB spawns
-- 43542 (stale-c: 5 local, 0 retail), so guids 317596-317600 are sniff copies of the summon; crates 17 / cannonballs 16 respawning in
-- 120 s (both TDBs; mop 9 / 6 at 300 s - 6 cannonballs for 6 needed).
-- Why the summon is ours: the crate's linked trap 204434 casts 81445, which is in neither Spell.dbc nor spell_dbc (the TDB has the same
-- dead trap and no trap spawns), so nothing ever summoned her. Duration 180 s = 81443 Summon Lime Thief's.
-- Once per opening: a chest's on-use events can fire up to three times per opening here (Spell::SendLoot -> OnGossipHello; REPORT_USE
-- -> OnGossipHello and OnReportUse), so the summon keys on the loot state, not GOSSIP_HELLO: Player::SendLoot fills the loot only from
-- GO_READY and then calls SetLootState(GO_ACTIVATED, player) once (Player.cpp ~9558 / 9643) -> SmartGameObjectAI::OnStateChanged ->
-- event 70 state 2 with the player as invoker. Quest-only loot resets the crate to GO_READY when the window closes unlooted
-- (LootHandler.cpp ~474), so a re-opening is a new opening (one more thief); a looted crate despawns. Template flag 4 (INTERACT_COND)
-- keeps the crate usable only by players who need its quest loot.
-- Ours: her lines on aggro, one of two at random (broadcast texts 43625 / 43627 sit in the quest's text block; speaker inferred);
-- 2 yd west of the opener (world offset).

UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry`=204432 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=204432 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(204432,1,0,0,70,0,100,0,2,0,0,0,0,12,43542,1,180000,1,0,0,7,0,0,0,0,-2,0,0,0,'Lime Crate - On Loot State Activated - Summon Lime Thief (attack opener)');

DELETE FROM `waypoint_data` WHERE `id`=317597;
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 317596 AND 317600;
DELETE FROM `creature` WHERE `guid` BETWEEN 317596 AND 317600 AND `id`=43542;

UPDATE `creature_template` SET `unit_flags`=`unit_flags`&~512 WHERE `entry` IN (43542,1653);

DELETE FROM `creature_text` WHERE `CreatureID`=43542;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(43542,0,0,'Yarr!  I pilfered those limes fair ''n'' square!',12,0,50,0,0,0,0,43625,0,'Lime Thief - on aggro'),
(43542,0,1,'I was just gonna make some limeade fer me hearties!  I swear it!',12,0,50,0,0,0,0,43627,0,'Lime Thief - on aggro');
DELETE FROM `smart_scripts` WHERE `entryorguid`=43542 AND `source_type`=0 AND `id`=3;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43542,0,3,0,4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lime Thief - On Aggro - Say Line 0');

-- F1-S19: the 10 missing cannonballs and 8 missing lime crates at TDB 4.4.2's positions and rotations
-- (TDB guids 200721-200729, 200731 -> 3156900-3156909; 200751, 200752, 200767, 200770-200772, 200776, 200778 -> 3156910-3156917)
DELETE FROM `gameobject` WHERE `guid` BETWEEN 3156900 AND 3156917;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`,`ScriptName`,`VerifiedBuild`) VALUES
(3156900,204433,0,5287,0,1,1,0,0,-15214.1,198.104,-49.3237,0,0,0,0,1,120,100,1,'',0),
(3156901,204433,0,5287,0,1,1,0,0,-15207.1,254.363,-49.4243,0,0,0,0,1,120,100,1,'',0),
(3156902,204433,0,5287,0,1,1,0,0,-15208.6,227.038,-49.3561,0,0,0,0,1,120,100,1,'',0),
(3156903,204433,0,5287,0,1,1,0,0,-15084.1,457.365,-42.565,0,0,0,0,1,120,100,1,'',0),
(3156904,204433,0,5287,0,1,1,0,0,-15094.7,389.071,-46.1301,0,0,0,0,1,120,100,1,'',0),
(3156905,204433,0,5287,0,1,1,0,0,-15120.6,297.701,-47.3542,0,0,0,0,1,120,100,1,'',0),
(3156906,204433,0,5287,0,1,1,0,0,-15106,190.493,-43.0576,0,0,0,0,1,120,100,1,'',0),
(3156907,204433,0,5287,0,1,1,0,0,-15090.4,98.4965,-40.0043,0,0,0,0,1,120,100,1,'',0),
(3156908,204433,0,5287,0,1,1,0,0,-15000.3,48.3316,-23.936,0,0,0,0,1,120,100,1,'',0),
(3156909,204433,0,5287,0,1,1,0,0,-15062.8,201.892,-35.9195,0,0,0,0,1,120,100,1,'',0),
(3156910,204432,0,5287,0,1,1,0,0,-14867.8,305.913,0.00711876,0.261798,0,0,0.130525,0.991445,120,100,1,'',0),
(3156911,204432,0,5287,0,1,1,0,0,-14815.2,586.257,2.41333,5.2709,0,0,0.484807,-0.874621,120,100,1,'',0),
(3156912,204432,0,5287,0,1,1,0,0,-14630.3,292.009,2.52321,0.261798,0,0,0.130525,0.991445,120,100,1,'',0),
(3156913,204432,0,5287,0,1,1,0,0,-14667.1,162.72,3.53897,0.261798,0,0,0.130525,0.991445,120,100,1,'',0),
(3156914,204432,0,5287,0,1,1,0,0,-14699.1,-122.91,3.03774,0.261798,0,0,0.130525,0.991445,120,100,1,'',0),
(3156915,204432,0,5287,0,1,1,0,0,-14640.2,-128.609,4.76812,0.261798,0,0,0.130525,0.991445,120,100,1,'',0),
(3156916,204432,0,5287,0,1,1,0,0,-14614.8,-133.175,5.50604,0.261798,0,0,0.130525,0.991445,120,100,1,'',0),
(3156917,204432,0,5287,0,1,1,0,0,-14612.8,342.009,2.36385,1.74533,0,0,0.766045,0.642787,120,100,1,'',0);
UPDATE `gameobject` SET `spawntimesecs`=120 WHERE `id` IN (204432,204433);

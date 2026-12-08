-- Lost Isles (LI-Q2): Assistant Greely in the labor mine - the follower's lines and passivity, the mine copy's state
-- (dossier L5 F2, F15).
-- What the player sees: on handing in 25110 the follower Greely yells "I'VE GOT AN IDEA!", four seconds later tells him
-- "We've got to get our people out of here, $n! ..."; she yells "We're not a part of your system!" on the soulstone
-- (25123) and says "$n, we need to escape through the northern tunnel!" on 25125's accept; she follows without pulling
-- the brutes. The Greely the player meets at the mine entrance kneels Intimidated; her "drools ... mindless labor" emote
-- plays only in the mine.
-- Sourced: texts 39199 groups 0-3 = TDB both (BroadcastText 39259 / 50102 / 39312 / 50103); wiki 25110 "On complete",
-- 25123 "On success", 25125 "On accept"; 73631 / 73711 = the "Dummy To Assistant Greely" spells of 25110 / 25123
-- (conditions 13 -> 39199 exist); TDB creature_addon 394435 (the mine Greely) auras 73617.
-- Ours: passive (a guardian starts aggressive and no source says she fights), the 4 s delay of line 1, the area condition
-- on the drool emote (today Greely drools in town and at the lumber yard too).
-- The follower controller (re-summon after death / relog) and the delete of the static 39199 570485 are LI-C2's (L5 B1);
-- if B1 hides the mine copy 375827 with an invisibility aura, it has to keep 73617 in the same addon row.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 39199 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39199 AND `source_type` = 0 AND `id` BETWEEN 0 AND 5;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39199,0,0,0,54,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Assistant Greely - On Just Summoned - Set Passive'),
(39199,0,1,2,8,0,100,0,73631,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Assistant Greely - On Spellhit First Summons - Yell Line 0'),
(39199,0,2,0,61,0,100,0,0,0,0,0,0,67,1,4000,4000,0,0,0,1,0,0,0,0,0,0,0,0,'Assistant Greely - Linked - Timed Event 1 in 4 s'),
(39199,0,3,0,59,0,100,0,1,0,0,0,0,1,1,0,0,0,0,0,23,0,0,0,0,0,0,0,0,'Assistant Greely - On Timed Event 1 - Say Line 1 to owner'),
(39199,0,4,0,8,0,100,0,73711,0,0,0,0,1,2,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Assistant Greely - On Spellhit Throw It On The Ground - Yell Line 2'),
(39199,0,5,0,19,0,100,0,25125,0,0,0,0,1,3,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Assistant Greely - On Quest 25125 Accepted - Say Line 3');
DELETE FROM `creature_addon` WHERE `guid` = 375827;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`MountCreatureID`,`StandState`,`AnimTier`,`VisFlags`,`SheathState`,`PvPFlags`,`emote`,`aiAnimKit`,`movementAnimKit`,`meleeAnimKit`,`visibilityDistanceType`,`auras`) VALUES
(375827,0,0,0,0,0,0,1,0,0,0,0,0,0,'73617');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 6 AND `SourceEntry` = 38124 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,6,38124,0,0,23,1,4924,0,0,0,0,0,'','Assistant Greely - drool emote only in the Gallywix Labor Mine');

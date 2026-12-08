-- Stonetalon Mountains (Horde), S6 fix round 1 (review W2 / M3, walk W1 / W3): one Krom'gar and one Cliffwalker in every state
-- Sourced (wiki Might Makes Right notes): in the burning state "Overlord Krom'gar and High Chieftain Cliffwalker will be near the
-- elevators, looking towards Thal'darah Grove; High Chieftain Cliffwalker will be kneeling"; after 26115 Cliffwalker gives 26134
-- (wiki Cliffwalker Post: Garrosh, Cliffwalker, Orna).
-- Before: the static Krom'gar 311308 directed 26115, so he had to keep the player's phase and stood under his own copy all scene,
-- still standing ~50 s after Garrosh dropped the copy off the bridge; the one Cliffwalker stood at his camp in every state, 55 yd
-- from his kneeling copy during 26115.
-- Now (ours): the 26115 director is the Phasing Controller 42209 (spawn 311249, invisible, not selectable, no phase id; the
-- static Krom'gar forwards the accept: C++ in the same commit). Its template aura 78626 (area aura, phase mask 2 + phase 201)
-- is cleared: it moved the controller itself to phase mask 2 and could hand phase mask 2 to a player within 40 yd at its first
-- apply. Then the statics are split by state:
--   Krom'gar 311308          phase 201: 26101 taken, 26115 not taken (ender 26101, giver 26115; gone when the scene starts)
--   Cliffwalker 272771       phase 266: 26101 not taken (base, occupied, 26099, after Grebo; the 26099 director)
--   Cliffwalker 3148701      phase 201: kneeling at the elevators beside Krom'gar (the scene's kneeling copy takes his spot)
--   Cliffwalker 3148702      phase 244: 26115 taken or rewarded, at the camp spot (ender 26115, giver 26134)
-- During the scene (26115 incomplete) the ender stands at his camp while his copy kneels on the bridge (kept so that 26115 has
-- an ender in every state; the kneeling static would stand on the copy's spot). Positions: 3148701 = the scene's FinaleCliffwalkerSpot, 3148702 = 272771's spot. Guids 3148701-2 are in S4's
-- sub-range (3148700-999), which S4 left unused; S6 uses 3148700-3148702.
UPDATE `creature_template_addon` SET `auras` = NULL WHERE `entry` = 42209;
UPDATE `creature_template` SET `ScriptName` = 'npc_stonetalon_kromgar_finale' WHERE `entry` = 42209;
UPDATE `creature` SET `phaseId` = 201 WHERE `guid` = 311308 AND `id` = 42106;
UPDATE `creature` SET `phaseId` = 266 WHERE `guid` = 272771 AND `id` = 42039;

DELETE FROM `creature_addon` WHERE `guid` IN (3148701,3148702);
DELETE FROM `creature` WHERE `guid` IN (3148701,3148702);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawntimesecs_max`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`npcflag2`,`unit_flags`,`unit_flags2`,`dynamicflags`,`ScriptName`,`walk_mode`,`VerifiedBuild`) VALUES
(3148701,42039,1,406,4936,1,1,201,0,0,0,2063.6,1211.4,450.9,2.52,300,0,0,0,0,0,0,0,0,0,0,0,'',0,0),
(3148702,42039,1,406,4936,1,1,244,0,0,0,2115.71,1244.99,452.014,4.66003,300,0,0,0,0,0,0,0,0,0,0,0,'',0,0);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`MountCreatureID`,`StandState`,`AnimTier`,`VisFlags`,`SheathState`,`PvPFlags`,`emote`,`aiAnimKit`,`movementAnimKit`,`meleeAnimKit`,`visibilityDistanceType`,`auras`) VALUES
(3148701,0,0,0,8,0,0,1,0,0,0,0,0,0,NULL);

DELETE FROM `phase_area` WHERE `AreaId` = 406 AND `PhaseId` = 244;
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(406,244,'Stonetalon Mountains - Cliffwalker Post, Cliffwalker at his camp from 26115 taken');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 26 AND `SourceEntry` = 406 AND `SourceGroup` = 244;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,244,406,0,0,47,0,26115,74,0,0,0,0,'','Cliffwalker Post, Cliffwalker at his camp again: To Be Horde... taken or rewarded');

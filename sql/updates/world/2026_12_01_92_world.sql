-- Stonetalon Mountains (Horde), S6: the Cliffwalker Post story states as phase ids (plan Q1, dossier E section 2)
-- Sourced (wiki notes, dossier E): base until the player returns with 26098 Betrayal at the Grove (Braves 42040, Grebo 42050
-- outside with two Enforcers 41870, the balloon 42038 + bomb 41988 at the dock); occupied from 26098 on ("When you return,
-- Cliffwalker Post will have changed. The Braves will be gone, replaced by Krom'gar Enforcers. General Grebo has moved inside a
-- nearby hut"); burning from 26101 Might Makes Right on ("When you return ... the buildings will be on fire, the Krom'gar
-- Enforcers ... on wolfback, Masha Cliffwalker's corpse near the center, Overlord Krom'gar ... near the elevators"); after
-- 26115 To Be Horde... ("the NPCs are: Garrosh, Cliffwalker, Orna"; 26134 "Masha's body"). The DBC's screen effect 761 "Fire
-- Sky" sits on both 78518 (Quest 06, burning) and 78676 (Quest 07, final).
-- Ours: the phase ids (the DBC phases 180 / 181 are listed by Western Plaguelands' phase_area and 78517 / 78518 carry an old
-- phase mask that would replace the player's: Ashenvale lesson; only 201 "Stonetalon Bomb" is free with a fitting name, the
-- rest are free ids of finished zones), the exact quest-state bounds, Masha's corpse spot (where she stood), 78573 Cliffwalker
-- Fire on the fire triggers (spell named for them; no TDB places it), 78676 for the fire sky in Cliffwalker Post only, and
-- deleting the static portal / Kor'kron (scene summons in 26115: Kor'kron comment 2010-12-04; S4's scene summons both).
-- Cliffwalker 42039 (spawn 272771, the 26099 director, giver/ender in every state) and Orna stay without a phase id: all see them.
--
-- Phase   states (player)                                         statics
-- 264     base: 26098 not taken                                   Braves x9, Grebo 272770, Enforcers 272772-3
-- 266     26101 not taken (base, occupied, after 26099)          Masha 272774, balloon 272472, bomb 272473
-- 267     occupied: 26098 taken/rewarded, 26099 not taken          Enforcers 42105 x2 (Grebo's guards in the hut)
-- 270     burning: 26101 taken, 26115 not complete                Krom'gar 42106 311308 (26101 ender / 26115 giver), Enforcers 42125 x5
-- 201     burning, 26115 not taken                                finale balloon 318324 + bomb 311307
-- 271     26101 taken (burning and after)                         fire triggers 42126 x24, Masha's corpse 3148700
-- 260     after: 26115 rewarded                                   Garrosh 318323
-- Alliance players have none of these quests: base state (264 + 266), as before 26077.

DELETE FROM `phase_area` WHERE `AreaId` = 406 AND `PhaseId` IN (264,266,267,270,201,271,260);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(406,264,'Stonetalon Mountains - Cliffwalker Post base state (until 26098 is taken)'),
(406,266,'Stonetalon Mountains - Cliffwalker Post, Masha alive and the dock balloon (until 26101 is taken)'),
(406,267,'Stonetalon Mountains - Cliffwalker Post occupied (26098 taken, 26099 not taken)'),
(406,270,'Stonetalon Mountains - Cliffwalker Post burning, Krom''gar at the dock (26101 taken, 26115 not complete)'),
(406,201,'Stonetalon Mountains - Cliffwalker Post, the bomb balloon parked (26101 taken, 26115 not taken)'),
(406,271,'Stonetalon Mountains - Cliffwalker Post fires and Masha''s corpse (26101 taken)'),
(406,260,'Stonetalon Mountains - Cliffwalker Post after the finale, Garrosh (26115 rewarded)');

-- CONDITION_QUESTSTATE 47 masks: 1 none, 2 complete, 8 incomplete, 32 failed, 64 rewarded. One ElseGroup = AND.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 26 AND `SourceEntry` = 406 AND `SourceGroup` IN (264,266,267,270,201,271,260);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,264,406,0,0,47,0,26098,33,0,0,0,0,'','Cliffwalker Post base: Betrayal at the Grove not taken'),
(26,266,406,0,0,47,0,26101,33,0,0,0,0,'','Cliffwalker Post Masha alive: Might Makes Right not taken'),
(26,267,406,0,0,47,0,26098,74,0,0,0,0,'','Cliffwalker Post occupied: Betrayal at the Grove taken or rewarded'),
(26,267,406,0,0,47,0,26099,33,0,0,0,0,'','Cliffwalker Post occupied: and Is This Justice? not taken'),
(26,270,406,0,0,47,0,26101,74,0,0,0,0,'','Cliffwalker Post burning: Might Makes Right taken or rewarded'),
(26,270,406,0,0,47,0,26115,41,0,0,0,0,'','Cliffwalker Post burning: and To Be Horde... not complete'),
(26,201,406,0,0,47,0,26101,74,0,0,0,0,'','Cliffwalker Post bomb balloon: Might Makes Right taken or rewarded'),
(26,201,406,0,0,47,0,26115,33,0,0,0,0,'','Cliffwalker Post bomb balloon: and To Be Horde... not taken'),
(26,271,406,0,0,47,0,26101,74,0,0,0,0,'','Cliffwalker Post fires: Might Makes Right taken or rewarded'),
(26,260,406,0,0,47,0,26115,64,0,0,0,0,'','Cliffwalker Post after: To Be Horde... rewarded');

-- The statics of each state
UPDATE `creature` SET `phaseId` = 264 WHERE `id` = 42040;
UPDATE `creature` SET `phaseId` = 264 WHERE `guid` IN (272772,272773) AND `id` = 41870;
UPDATE `creature` SET `phaseId` = 264 WHERE `guid` = 272770 AND `id` = 42050;
UPDATE `creature` SET `phaseId` = 266 WHERE `guid` = 272774 AND `id` = 42047;
UPDATE `creature` SET `phaseId` = 266 WHERE `guid` = 272472 AND `id` = 42038;
UPDATE `creature` SET `phaseId` = 266 WHERE `guid` = 272473 AND `id` = 41988;
UPDATE `creature` SET `phaseId` = 267 WHERE `id` = 42105;
UPDATE `creature` SET `phaseId` = 270 WHERE `guid` = 311308 AND `id` = 42106;
UPDATE `creature` SET `phaseId` = 270 WHERE `id` = 42125;
UPDATE `creature` SET `phaseId` = 201 WHERE `guid` = 318324 AND `id` = 42123;
UPDATE `creature` SET `phaseId` = 201 WHERE `guid` = 311307 AND `id` = 42122;
UPDATE `creature` SET `phaseId` = 271 WHERE `id` = 42126;
UPDATE `creature` SET `phaseId` = 260 WHERE `guid` = 318323 AND `id` = 42124;

-- The fires burn (ours: 78573 Cliffwalker Fire, a dummy aura named for these triggers)
UPDATE `creature_template_addon` SET `auras` = '78573' WHERE `entry` = 42126;

-- Masha's corpse in the burning and after states (sourced: wiki, 26134 text; spot ours: where she stood). Posed as the grove's
-- dead druids are (29266 Permanent Feign Death); immune and not selectable, so the corpse is no quest giver and never fights.
DELETE FROM `creature_addon` WHERE `guid` = 3148700;
DELETE FROM `creature` WHERE `guid` = 3148700;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawntimesecs_max`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`npcflag2`,`unit_flags`,`unit_flags2`,`dynamicflags`,`ScriptName`,`walk_mode`,`VerifiedBuild`) VALUES
(3148700,42047,1,406,4936,1,1,271,0,0,0,2113.15,1245.75,452.014,1.15,300,0,0,0,0,0,0,0,0,33587968,0,0,'',0,0);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`MountCreatureID`,`StandState`,`AnimTier`,`VisFlags`,`SheathState`,`PvPFlags`,`emote`,`aiAnimKit`,`movementAnimKit`,`meleeAnimKit`,`visibilityDistanceType`,`auras`) VALUES
(3148700,0,0,0,0,0,0,1,0,0,0,0,0,0,'29266');

-- The static portal and six Kor'kron were scene summons standing for everyone (26115 summons its own; _40 had made the
-- Kor'kron hostile to Alliance players). Delete them with their addons and the two paths.
DELETE FROM `creature_addon` WHERE `guid` IN (311309,311310,311311,311312,311313,311314,311315);
DELETE FROM `creature` WHERE `guid` = 311309 AND `id` = 42127;
DELETE FROM `creature` WHERE `guid` BETWEEN 311310 AND 311315 AND `id` = 42165;
DELETE FROM `waypoint_data` WHERE `id` IN (311310,311312);

-- The fire sky over the burning post and after (78676 Cliffwalker Post Phase Quest 07: phase id 224, no phase mask, screen
-- effect 761 "Fire Sky"). Cliffwalker Post only, from 26101 taken (ours: the area and the start; DBC: the spell).
DELETE FROM `spell_area` WHERE `spell` = 78676 AND `area` = 4936;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(78676,4936,26101,0,0,0,2,1,74,11);

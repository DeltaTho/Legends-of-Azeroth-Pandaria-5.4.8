-- Lost Isles (LI-C2, review round 1 M5): the mine Greely 375827 hides with a plain type-5 invisibility.
-- 2026_12_12_91 used 85961 "BFF Finale Zone Aura" (type 5, value 1) - it carries CastingRequirements AreaGroup 2715 and is
-- death persistent; 68231 "Capturing The Unknown: Bunny 1 Invis & State Visual" is the 5.4.8 single-effect type-5 value-1
-- invisibility with no area group. The player still sees her with 73568 (detect type 5, value 1) until 25110 is rewarded.
-- Intimidated 73617 (LI-Q2) and the template's smoke 71333 kept. Ours: the spell choice.
DELETE FROM `creature_addon` WHERE `guid` = 375827;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`MountCreatureID`,`StandState`,`AnimTier`,`VisFlags`,`SheathState`,`PvPFlags`,`emote`,`aiAnimKit`,`movementAnimKit`,`meleeAnimKit`,`visibilityDistanceType`,`auras`) VALUES
(375827, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, '71333 73617 68231');
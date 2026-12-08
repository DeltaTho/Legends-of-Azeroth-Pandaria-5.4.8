-- Ashenvale, 13798 Rain of Destruction: what the imp hears in the attack state of Splintertree (dossier B event brief E-1,
-- whose speakers are scope A's entries; plan.md S1 / 0.2).
--
-- What the player sees (wiki, Rain of Destruction, Notes): "The mine will phase: ... the Splintertree Peons cower": they say
--   "Me not like ground shaking....", "Wh-what happening!?!", "Splintertree under attack!!" (BT 33822-33824); the overseers
--   yell "Back to work, dogs! We're behind schedule!", "Don't let a little elf attack get in the way of your work!", "Get
--   back to digging! This ore won't mine itself!" (BT 33971-33973; 33974 "No time for breaks! Get back to work!" is the
--   fourth line of the same block). "On exiting the mine and approaching the front gates": boss emote "Climb the guard
--   towers!" (BT 44554); "Atop the towers": boss emote "Use the Accursed Ore to direct artillery fire!" (BT 44555).
-- Ours: who triggers what. The cowering peons 33807 and the overseers 33979 of the attack state speak to an imp who comes
--   near (out-of-combat line of sight, players only; 10 yd / 20 yd, then silent for 45-90 s / 30-60 s; the peons one time
--   in two). The two emotes come from three Splintertree Missile Targets 33814 (the attack state's own invisible trigger
--   entry) spawned for it on sniffed guard spots: inside the gate, where the road from the mine reaches it (30 yd), and on
--   the two tower tops (10 yd, which takes in the lower platforms and not the ground 26 yd below).
--   Every line is sent to that player only (TextRange 5): creature text otherwise reaches players who cannot see the
--   speaker, and these speakers stand on the spots of the normal camp's peons. Only a player in the attack state can
--   trigger them (they are in phaseMask 2 and a creature's line-of-sight events need it to see the mover).
-- Not built: the rubble falling from the mine's roof (comment 2010-07-09). The five Ashenvale Falling Rock Bunnies 33948
--   stay idle: the one spell in their block, 64001 Falling Rubble, is 16,649 damage in 10 yd, and no source names a
--   cosmetic one.
-- Guids 3146010-3146012 (S1's range).

DELETE FROM `creature_text` WHERE `CreatureID` IN (33807, 33979, 33814);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(33807, 0, 0, 'Me not like ground shaking....', 12, 0, 100, 0, 0, 0, 0, 33822, 5, 'Splintertree Peon (attack state) - to the imp'),
(33807, 0, 1, 'Wh-what happening!?!', 12, 0, 100, 0, 0, 0, 0, 33823, 5, 'Splintertree Peon (attack state) - to the imp'),
(33807, 0, 2, 'Splintertree under attack!!', 12, 0, 100, 0, 0, 0, 0, 33824, 5, 'Splintertree Peon (attack state) - to the imp'),
(33979, 0, 0, 'Back to work, dogs! We''re behind schedule!', 14, 0, 100, 0, 0, 0, 0, 33971, 5, 'Splintertree Overseer (attack state) - to the imp'),
(33979, 0, 1, 'Don''t let a little elf attack get in the way of your work!', 14, 0, 100, 0, 0, 0, 0, 33972, 5, 'Splintertree Overseer (attack state) - to the imp'),
(33979, 0, 2, 'Get back to digging! This ore won''t mine itself!', 14, 0, 100, 0, 0, 0, 0, 33973, 5, 'Splintertree Overseer (attack state) - to the imp'),
(33979, 0, 3, 'No time for breaks! Get back to work!', 14, 0, 100, 0, 0, 0, 0, 33974, 5, 'Splintertree Overseer (attack state) - to the imp'),
(33814, 0, 0, 'Climb the guard towers!', 41, 0, 100, 0, 0, 0, 0, 44554, 5, 'Splintertree Missile Target - Rain of Destruction, inside the gate'),
(33814, 1, 0, 'Use the Accursed Ore to direct artillery fire!', 41, 0, 100, 0, 0, 0, 0, 44555, 5, 'Splintertree Missile Target - Rain of Destruction, on a tower');

-- The three triggers (attack state: phaseMask 2, phase 170). Spots: the sniffed patrol start of guard 237255 inside the
-- gate and the tower-top posts of guards 237107 / 237108.
DELETE FROM `creature` WHERE `guid` BETWEEN 3146010 AND 3146012;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `phaseId`, `phaseGroup`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawntimesecs_max`, `wander_distance`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `npcflag2`, `unit_flags`, `unit_flags2`, `dynamicflags`, `ScriptName`, `walk_mode`, `VerifiedBuild`) VALUES
(3146010, 33814, 1, 331, 431, 1, 2, 170, 0, 0, 0, 2278.2, -2546.1, 98.1,  0, 300, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, '', 0, 0),
(3146011, 33814, 1, 331, 431, 1, 2, 170, 0, 0, 0, 2247.6, -2495.1, 125.2, 0, 300, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, '', 0, 0),
(3146012, 33814, 1, 331, 431, 1, 2, 170, 0, 0, 0, 2254.3, -2579.9, 125.8, 0, 300, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, '', 0, 0);

DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` IN (33807, 33979, -3146010, -3146011, -3146012);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(33807,    0, 0, 0, 10, 0, 50,  0, 1, 10, 45000, 90000, 1, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Splintertree Peon (attack state) - Player In Sight 10 yd - Say To Invoker'),
(33979,    0, 0, 0, 10, 0, 100, 0, 1, 20, 30000, 60000, 1, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Splintertree Overseer (attack state) - Player In Sight 20 yd - Yell To Invoker'),
(-3146010, 0, 0, 0, 10, 0, 100, 0, 1, 30, 60000, 60000, 1, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Splintertree Missile Target (inside the gate) - Player In Sight 30 yd - Boss Emote Climb the guard towers'),
(-3146011, 0, 0, 0, 10, 0, 100, 0, 1, 10, 30000, 30000, 1, 1, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Splintertree Missile Target (north tower) - Player In Sight 10 yd - Boss Emote Use the Accursed Ore'),
(-3146012, 0, 0, 0, 10, 0, 100, 0, 1, 10, 30000, 30000, 1, 1, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Splintertree Missile Target (south tower) - Player In Sight 10 yd - Boss Emote Use the Accursed Ore');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (33807, 33979, 33814);

-- Ashenvale, 13798 Rain of Destruction, fix round 1 (dossier B event brief E-2, walk W2): Draaka yells and fires, and the
-- elves at the mark die when her shot lands. Both halves are S1's by the orchestrator's ruling (bunny 33965 included).
--
-- What the player sees (comment 2010-08-12: "a green flame will appear ... A few seconds later, Draaka will yell 'Blood
--   and Thunder!' and fire off a fel-bomb"; wiki: Draaka yells "For the Horde!!" / "Blood and thunder!!"; quest text "Her
--   projectiles will strike your target"): the ore lands, a fel flame marks the spot, Draaka yells, a fel shot flies from
--   her demolisher (64080 Fel Fire Shot, missile speed 14: 4-8 s over 60-118 yd), and when it lands the elves and
--   ancients within 5 yd die and are credited.
-- Sourced: Draaka's lines are the female-only broadcast texts 33956-33959 in the block of 13798 ("For the Horde!!", "Die,
--   elves!!", "Lok'tar Ogar!!", "Blood and thunder!!"); 64080 in the DBC.
-- Ours: the wiring. The Felfire Projectile Bunny 33965 (summoned by the player's 64075, it stores him) makes the nearest
--   attack-state demolisher 33960 cast 64080 at it and the nearest Draaka 33961 yell to the thrower only (TextRange 5: she
--   stands on the normal Draaka's spot). The bunny's kill step moves from its first tick to "hit by 64080". The old loop
--   stays as a fallback from 12 s on (every 2 s), so a shot that does not arrive cannot cost the credit, and elves that
--   walk into the fire later still die. 64083 Ping Demolisher is not used (a dummy needing its own target condition).
-- Choice points: the 12 s (row 13), who yells (row 15).

DELETE FROM `creature_text` WHERE `CreatureID` = 33961;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(33961, 0, 0, 'For the Horde!!', 14, 0, 100, 0, 0, 0, 0, 33956, 5, 'Draaka (attack state) - fires at the mark'),
(33961, 0, 1, 'Die, elves!!', 14, 0, 100, 0, 0, 0, 0, 33957, 5, 'Draaka (attack state) - fires at the mark'),
(33961, 0, 2, 'Lok''tar Ogar!!', 14, 0, 100, 0, 0, 0, 0, 33958, 5, 'Draaka (attack state) - fires at the mark'),
(33961, 0, 3, 'Blood and thunder!!', 14, 0, 100, 0, 0, 0, 0, 33959, 5, 'Draaka (attack state) - fires at the mark');

-- Bunny 33965: row 3 (end of the on-summon chain) goes on to 14 -> 15; row 4 (the kill step, linked 5 -> 6 -> 7) fires on
-- the shot's hit; row 13 is the fallback loop into the same chain.
UPDATE `smart_scripts` SET `link` = 14 WHERE `entryorguid` = 33965 AND `source_type` = 0 AND `id` = 3;
UPDATE `smart_scripts` SET `event_type` = 8, `event_param1` = 64080, `event_param2` = 0, `event_param3` = 0, `event_param4` = 0,
 `comment` = 'Felfire Projectile Bunny - On Spellhit Fel Fire Shot - Set Data 1 on Raging Ancients 33912 in 5 yd'
 WHERE `entryorguid` = 33965 AND `source_type` = 0 AND `id` = 4;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 33965 AND `source_type` = 0 AND `id` IN (13, 14, 15);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(33965, 0, 13, 5,  1,  0, 100, 0, 12000, 12000, 2000, 2000, 0, 45, 1, 0, 0, 0, 0, 0, 9, 33912, 0, 5, 0, 0, 0, 0, 0, 'Felfire Projectile Bunny - OOC 12 s then every 2 s (fallback) - Set Data 1 on Raging Ancients 33912 in 5 yd'),
(33965, 0, 14, 15, 61, 0, 100, 0, 0, 0, 0, 0, 0, 86, 64080, 2, 19, 33960, 200, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Felfire Projectile Bunny - Linked (summoned) - Closest Splintertree Demolisher 33960 Casts Fel Fire Shot On Self'),
(33965, 0, 15, 0,  61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 33961, 200, 0, 0, 0, 0, 0, 0, 'Felfire Projectile Bunny - Linked (summoned) - Closest Draaka 33961 Yells To The Thrower');

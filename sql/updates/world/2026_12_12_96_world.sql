-- Lost Isles, 25214 Escape Velocity: a rocketed cage lifts off with a parting line (dossier L6 E4; plan LI-C3).
--
-- Sourced: Wowhead 25214 comments [+3] [+1] and wiki "On launching" (the cage blasts off into orbit with a last word: "Tell
-- my wife I love her very much!", "3... 2... 1...", "Mommy!" ...); texts 39456 groups 0-5 with BroadcastTexts 39496-39500
-- (TDB 4.4.2 / 12.1.0); DBC 73948 "Escape Velocity: Rockets" (aura on the goblin, unused until now). Today the goblin
-- just vanished on the click.
-- Ours: the six lines put into group 0 so one is picked at random; the climb (fly 25 yd up in about 4 s, then despawn), and
-- the spellclick flag taken off at once so a second player cannot launch the same cage. Credit and the 300 s respawn are
-- unchanged (the respawn restores the template's flags).
UPDATE `creature_text` SET `ID` = `GroupID`, `GroupID` = 0 WHERE `CreatureID` = 39456 AND `GroupID` BETWEEN 1 AND 5 AND `ID` = 0;
-- Groups 0 and 3 are the same BroadcastText 39499 (the core picks the husband or wife wording by gender), so one row goes and
-- the five lines are equally likely (review round 1, M5).
DELETE FROM `creature_text` WHERE `CreatureID` = 39456 AND `GroupID` = 0 AND `ID` = 3 AND `BroadcastTextId` = 39499;
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 39456;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39456 AND `source_type` = 0 AND `id` BETWEEN 0 AND 7;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39456, 0, 0, 1, 73, 0, 100, 0, 0, 0, 0, 0, 0, 33, 39456, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Goblin - On Spellclick - Quest Credit Escape Velocity'),
(39456, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 83, 16777216, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Goblin - Linked - Remove Spellclick Flag'),
(39456, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Goblin - Linked - Say Parting Line (random)'),
(39456, 0, 3, 4, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 73948, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Goblin - Linked - Cast Escape Velocity: Rockets'),
(39456, 0, 4, 5, 61, 0, 100, 0, 0, 0, 0, 0, 0, 60, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Goblin - Linked - Set Fly'),
(39456, 0, 5, 6, 61, 0, 100, 0, 0, 0, 0, 0, 0, 114, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 25, 0, 'Captured Goblin - Linked - Move 25 yd Up'),
(39456, 0, 6, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 4000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Goblin - Linked - Despawn In 4 s'),
(39456, 0, 7, 0, 11, 0, 100, 0, 0, 0, 0, 0, 0, 60, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Goblin - On Respawn - Unset Fly (back in its cage on the ground)');

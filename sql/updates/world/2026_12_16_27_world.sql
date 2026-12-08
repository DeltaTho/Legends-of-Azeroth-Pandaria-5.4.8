-- Azshara, Shore Leave (24449): the Military Gyrocopter behind Captain Tork is there for the next player.
-- How the ride works (unchanged): clicking the parked copter 37145 (guid 244256) makes the clicker cast 69946, which
-- summons his own copter 37147 under him and seats him on it in the same call (summon category "vehicle"); a second
-- later it flies its 11 waypoints to Bilgewater Harbor, sets him down beside Uncle Bedlam and despawns.
-- Before: the parked copter's SmartAI answered every spellclick with a second ride cast onto the nearest 37147
-- (always refused: the clicker is seated already) and then despawned itself for its 300 s respawn. The click event
-- fires even when the summon failed, e.g. for a mounted player ("can't do that while mounted"), so one failed click
-- removed the copter for five minutes with nobody aboard; so did every real ride, and the next player of a group
-- waited five minutes.
-- Now: the parked copter hides only when a copter was really summoned for somebody (37147, on being summoned, sets
-- data 1 1 on guid 244256) and is back 10 s later. It is made invisible, not despawned: a force-despawned spawn
-- returns after the 5 s hide + spawntimesecs + its 60 s corpse time, 65 s at the least. Only a player who has Shore
-- Leave can take the ride (spellclick condition): the copter is Tork's offer to him, and anybody else's ride hid it.
-- Sourced: the copter behind the quest giver is the way back (Wowhead 24449 2010-12-02 [+12]). Ours: hiding it at all
-- (kept from the old script: the rider's own copter appears where he stands, beside the parked one), the 10 s, and
-- the quest condition (neither TDB has a script or a condition).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 37145 AND `source_type` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 37147 AND `source_type` = 0 AND `id` IN (3, 4, 5);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
    `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`,
    `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`,
    `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(37145, 0, 0, 1, 38, 0, 100, 0, 1, 1, 0, 0, 0, 47, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0,
    'Military Gyrocopter (parked) - On data 1 1 (a rider''s copter was summoned) - Set invisible'),
(37145, 0, 1, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 10000, 10000, 0, 0, 100, 1, 0, 0, 0, 0, 0, 0, 0, 0,
    'Military Gyrocopter (parked) - Linked - Timed event 1 in 10 s'),
(37145, 0, 2, 0, 59, 0, 100, 0, 1, 0, 0, 0, 0, 47, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0,
    'Military Gyrocopter (parked) - On timed event 1 - Set visible'),
(37147, 0, 3, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 10, 244256, 37145, 0, 0, 0, 0, 0, 0,
    'Military Gyrocopter - On just summoned - Set data 1 1 on the parked copter (guid 244256)'),
-- The parked copter's own timer runs only while a player is near enough to keep its map cell updated; the rider flies
-- out of that range after about 5 s. His copter, which is updated wherever it carries him, calls it back as well.
(37145, 0, 3, 0, 38, 0, 100, 0, 2, 2, 0, 0, 0, 47, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0,
    'Military Gyrocopter (parked) - On data 2 2 (the rider''s copter, 10 s after take-off) - Set visible'),
(37147, 0, 4, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 67, 2, 10000, 10000, 0, 0, 100, 1, 0, 0, 0, 0, 0, 0, 0, 0,
    'Military Gyrocopter - On just summoned - Timed event 2 in 10 s'),
(37147, 0, 5, 0, 59, 0, 100, 0, 2, 0, 0, 0, 0, 45, 2, 2, 0, 0, 0, 0, 10, 244256, 37145, 0, 0, 0, 0, 0, 0,
    'Military Gyrocopter - On timed event 2 - Set data 2 2 on the parked copter (guid 244256)');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (37145, 37147);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 37145 AND `SourceEntry` = 69946;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`,
    `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`,
    `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 37145, 69946, 0, 0, 47, 0, 24449, 10, 0, 0, 0, 0, '', 'Military Gyrocopter (parked): the ride needs Shore Leave in the log');

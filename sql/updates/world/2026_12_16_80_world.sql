-- Azshara, Airborne Again (24497): Wings of Steel 37139 flies with its Airborne Priest pilot.
--
-- Sourced: both TDBs (4.4.2, 12.1.0) have creature_template 37139 VehicleId 576 and vehicle_template_accessory
-- (37139, 37140, seat 0, minion 1, summontype 5). 5.4.8 Vehicle.dbc 576 = seats 6786 (seat 0, the pilot) and 6787
-- (seat 1); mop had 564, a single seat. Wowhead 24497 2010-12-13 [+11], 2011-01-02 [+7] (only planes with a priest fly);
-- wiki ("the goblin priest pilot will fly you to Valormok where you will parachute down automatically").
-- The ten Airborne Priests standing 0.55 yd beside and 1 yd below each plane are the sniffed pilots (the TDB has the same
-- ten beside its accessory); with the accessory they would double the pilot, and they wandered off (MovementType 1).
-- Ours: the players-only condition on the take-off, the stored rider for the parachute, the triggered parachute cast.
--
-- Code: 46598 has BasePoints 0, so a player's click takes the first empty seat (Vehicle::AddPassenger seat -1): seat 1
-- once the pilot holds seat 0; with both seats taken the core drops the spellclick flag until the plane empties.
-- Vehicle::InstallAccessory boards the pilot through Unit::HandleSpellClick, which raises SMART_EVENT_ON_SPELLCLICK with
-- the priest as invoker: without the condition every plane would take off empty at spawn.

-- 1. Vehicle 576 and the pilot.
UPDATE `creature_template` SET `VehicleId` = 576 WHERE `entry` = 37139;
DELETE FROM `vehicle_template_accessory` WHERE `entry` = 37139;
INSERT INTO `vehicle_template_accessory` (`entry`,`accessory_entry`,`seat_id`,`minion`,`description`,`summontype`,`summontimer`)
VALUES (37139, 37140, 0, 1, 'Wings of Steel - Airborne Priest', 5, 0);

-- 2. The ten sniffed pilots beside the planes (no formation, pool, event, linked respawn or script names them).
DELETE FROM `creature_addon` WHERE `guid` IN (194789,194793,194795,194798,195009,195011,195014,195016,195613,195701);
DELETE FROM `creature` WHERE `id` = 37140
  AND `guid` IN (194789,194793,194795,194798,195009,195011,195014,195016,195613,195701);

-- 3. Only a player's click starts the flight; the plane remembers its rider and gives the parachute to him, not to the
--    player closest to the drop point (a second plane arriving in the same second could take it).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 37139;
-- Rows 0 and 4 are rewritten whole (as on main, with link 6 on row 0 and the triggered cast on the
-- stored rider in row 4), row 6 is new; rows 1-3 and 5 are left alone.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 37139 AND `source_type` = 0 AND `id` IN (0,4,6);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
  `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,
  `action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,
  `target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(37139,0,0,6,73,0,100,0,0,0,0,0,0,53,0,37139,0,24497,0,0,1,0,0,0,0,0,0,0,0,'Wings of Steel - On Spellclick - Waypoint Start'),
(37139,0,4,5,61,0,100,0,0,0,0,0,0,11,61243,2,0,0,0,0,12,1,0,0,0,0,0,0,0,'Wings of Steel - Linked To Id 3 - Cast Parachute On Stored Rider'),
(37139,0,6,0,61,0,100,0,0,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Wings of Steel - Linked To Id 0 - Store Clicker As Target 1');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 37139 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,37139,0,0,31,0,4,0,0,0,0,0,'','Wings of Steel - the click starts the flight only for a player (not for the pilot accessory)');

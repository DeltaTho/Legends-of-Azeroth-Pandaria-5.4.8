-- Stonetalon Mountains (Horde), 25945 We're Here to Do One Thing, Maybe Two...: every rider completes, and no rider is left in
-- (or taken out of) the caravan's phase by another caravan
-- The wagon puts its rider in Generic Phase Shift 1 (65141: phase mask 2, the world beyond the caravan disappears). LoA's harness
-- credited only the CLOSEST player within 10 yd at the end of the path, released on Saurboz's data to the CLOSEST harness, then
-- despawned the CLOSEST wagon / hauler / Dontrag / Utvoch / kodo and every infantry within 10 yd and took 65141 off every player
-- within 10 yd. With two caravans at the Fold (riders clicking within about half a minute of each other) the second rider could
-- get no credit, lose his phase while still seated, or have his wagon despawned by the other caravan.
-- Sourced: the ride, the dialogue (comment 2010-11-24 [+19]); hotfix 2010-12-08 (wiki): the quest "can now be completed by simply
-- going to Saurboz ... and is not affected by the wagon"; "if no NPCs are there, relog" (2011-02-13; the core no longer saves 65141).
-- Ours:
--  * Saurboz completes 25945 for any player with it incomplete who comes within 15 yd of him (OOC line of sight, the hotfix; the
--    caravan stops 11.4 yd from him). A logout mid-ride, a missed credit or a second rider all finish there.
--  * Each caravan acts on its own units only: the wagon stores its rider when he boards (Passenger Boarded, players only) and
--    credits him at the end of the path; on release the harness tells its own wagon (accessory seat 1) and kodo (seat 0), the
--    wagon takes 65141 off its stored rider and tells its own hauler / Dontrag / Utvoch / infantry (seats 0, 2-5), then each
--    despawns (the rider is set down as the wagon goes). Nobody else's phase is touched.
--  * The wagon seats its own clicker, not the closest player: the static wagon stores the harness it summons and, on the click,
--    sends it the clicker; the harness passes him on to its wagon (0.5 s), which cross-casts the ride from him (1 s). A clicker
--    who is not seated 3 s after the click (died, ported away) loses 65141 and his empty caravan is released (the wagon
--    signals its summoner, the harness, which releases kodo, wagon and actors and despawns).
--  * The harness releases itself 45 s after arriving if Saurboz's chain (about 34 s) went to the other caravan.
--  Saurboz's dialogue still picks the closest hauler / Dontrag / harness (cosmetic with two caravans).
-- Not changed: the wagon's second click spell 77848 is what seats the static hauler 41743 on the static wagon (accessory install
-- clicks with the accessory; its conditions row requires clicker 41743), and a player's click without 25945 casts nothing.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (41736,41737,41744,34341);
-- Harness: end of path -> credit through its own wagon; release -> its own wagon and kodo, then despawn
DELETE FROM `smart_scripts` WHERE `entryorguid`=41736 AND `source_type`=0 AND `id` IN (3,5,6,7,8,9,10,11,12,13,14,15);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(41736,0,3,4,58,0,100,0,35,41736,0,0,0,45,2,1,0,0,0,0,29,1,0,0,0,0,0,0,0,'Krom''gar Caravan Harness - On Waypoint Ended - Set Data 2 1 on own wagon (credit its rider)'),
(41736,0,5,6,38,0,100,0,0,1,0,0,0,45,1,1,0,0,0,0,29,1,0,0,0,0,0,0,0,'Krom''gar Caravan Harness - On Data Set 0 1 - Set Data 1 1 on own wagon (release)'),
(41736,0,6,7,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,29,0,0,0,0,0,0,0,0,'Krom''gar Caravan Harness - Linked - Set Data 1 1 on own kodo'),
(41736,0,7,0,61,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar Caravan Harness - Linked - Despawn'),
(41736,0,14,0,58,0,100,0,35,41736,0,0,0,67,2,45000,45000,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar Caravan Harness - On Waypoint Ended - Create Timed Event 2 (release backstop)'),
(41736,0,15,0,59,0,100,0,2,0,0,0,0,45,0,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar Caravan Harness - On Timed Event 2 - Set Data 0 1 on self (release)');
-- Wagon: store the rider; credit him; on release take the phase off him, release its own passengers, despawn
DELETE FROM `smart_scripts` WHERE `entryorguid`=41737 AND `source_type`=0 AND `id` BETWEEN 3 AND 11;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(41737,0,3,5,38,0,100,0,1,1,0,0,0,28,65141,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Krom''gar Caravan Wagon - On Data Set 1 1 - Remove Generic Phase Shift 1 from its rider'),
(41737,0,5,6,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,29,0,0,0,0,0,0,0,0,'Krom''gar Caravan Wagon - Linked - Set Data 1 1 on own hauler'),
(41737,0,6,7,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,29,2,0,0,0,0,0,0,0,'Krom''gar Caravan Wagon - Linked - Set Data 1 1 on own Dontrag'),
(41737,0,7,8,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,29,3,0,0,0,0,0,0,0,'Krom''gar Caravan Wagon - Linked - Set Data 1 1 on own Utvoch'),
(41737,0,8,9,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,29,4,0,0,0,0,0,0,0,'Krom''gar Caravan Wagon - Linked - Set Data 1 1 on own infantry (seat 4)'),
(41737,0,9,10,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,29,5,0,0,0,0,0,0,0,'Krom''gar Caravan Wagon - Linked - Set Data 1 1 on own infantry (seat 5)'),
(41737,0,10,0,61,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar Caravan Wagon - Linked - Despawn (sets the rider down)'),
(41737,0,11,0,38,0,100,0,2,1,0,0,0,15,25945,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Krom''gar Caravan Wagon - On Data Set 2 1 - Quest Credit to its rider');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=5 AND `SourceEntry`=41737 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,5,41737,0,0,31,0,4,0,0,0,0,0,'','Krom''gar Caravan Wagon - store only a player passenger as the rider');
-- Seat the clicker: static wagon -> harness -> wagon; unseated clicker loses the phase
DELETE FROM `smart_scripts` WHERE `entryorguid`=41744 AND `source_type`=0 AND `id` BETWEEN 0 AND 3;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(41744,0,0,1,73,0,100,0,0,0,0,0,0,11,65141,16,0,0,0,0,7,0,0,0,0,0,0,0,0,'Krom''gar Wagon - On Spellclick - Cast Generic Phase Shift 1'),
(41744,0,1,2,61,0,100,0,0,0,0,0,0,64,2,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Krom''gar Wagon - Linked - Store Clicker (list 2)'),
(41744,0,2,0,61,0,100,0,0,0,0,0,0,100,2,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Krom''gar Wagon - Linked - Send Clicker to the harness it summoned'),
(41744,0,3,0,17,0,100,0,41736,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Krom''gar Wagon - On Summoned Harness - Store Harness (list 1)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=41736 AND `source_type`=0 AND `id` IN (1,16,17);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(41736,0,1,16,61,0,100,0,0,0,0,0,0,67,41736,2000,2000,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar Caravan Harness - Linked To Id 0 - Create Timed Event'),
(41736,0,16,0,61,0,100,0,0,0,0,0,0,67,3,500,500,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar Caravan Harness - Linked - Create Timed Event 3 (0.5 s)'),
(41736,0,17,0,59,0,100,0,3,0,0,0,0,100,2,0,0,0,0,0,29,1,0,0,0,0,0,0,0,'Krom''gar Caravan Harness - On Timed Event 3 - Send Clicker to own wagon');
DELETE FROM `smart_scripts` WHERE `entryorguid`=41737 AND `source_type`=0 AND `id` IN (1,2,4,12,13,14,15,16);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(41737,0,1,12,61,0,100,0,0,0,0,0,0,67,41737,1000,1000,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar Caravan Wagon - Linked To Id 0 - Create Timed Event'),
(41737,0,2,0,59,0,100,0,41737,0,0,0,0,86,46598,0,12,2,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar Caravan Wagon - On Timed Event Triggered - Cross Cast Ride Vehicle Hardcoded from its clicker'),
(41737,0,4,14,27,0,100,0,0,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Krom''gar Caravan Wagon - On Passenger Boarded (player) - Store Rider'),
(41737,0,12,13,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar Caravan Wagon - Linked - Set Event Phase 1 (no rider yet)'),
(41737,0,13,0,61,0,100,0,0,0,0,0,0,67,2,3000,3000,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar Caravan Wagon - Linked - Create Timed Event 2 (seat check, 3 s)'),
(41737,0,14,0,61,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Krom''gar Caravan Wagon - Linked - Set Event Phase 2 (rider seated)'),
(41737,0,15,16,59,1,100,0,2,0,0,0,0,28,65141,0,0,0,0,0,12,2,0,0,0,0,0,0,0,'Krom''gar Caravan Wagon - On Timed Event 2 (no rider) - Remove Generic Phase Shift 1 from the clicker'),
(41737,0,16,0,61,0,100,0,0,0,0,0,0,45,0,1,0,0,0,0,23,0,0,0,0,0,0,0,0,'Krom''gar Caravan Wagon - Linked - Set Data 0 1 on its harness (summoner: release the whole empty caravan)');

-- Saurboz: the 2010-12-08 hotfix
DELETE FROM `smart_scripts` WHERE `entryorguid`=34341 AND `source_type`=0 AND `id`=5;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34341,0,5,0,10,0,100,0,1,15,0,0,1,15,25945,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Saurboz - OOC LOS (friendly player, 15 yd) - Quest Credit We''re Here to Do One Thing, Maybe Two...');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=6 AND `SourceEntry`=34341 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,6,34341,0,0,47,0,25945,8,0,0,0,0,'','Saurboz - credit only while We''re Here to Do One Thing, Maybe Two... is incomplete');

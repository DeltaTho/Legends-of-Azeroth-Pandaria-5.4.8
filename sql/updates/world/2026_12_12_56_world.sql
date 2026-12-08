-- Lost Isles (LI-Q2): 24925 Free the Captives - the freed captive speaks and leaves (dossier L4 F1, F3).
-- What the player sees: kill the shaman beside a captive, the cyclone goes, the captive says one of its lines and is
-- gone 4 s later; captive and shaman are back after 5 minutes.
-- Sourced: wiki Free the Captives notes (the captive lines, "kill the shaman to free the captives"); creature_text 38643
-- groups 0-3 = TDB both (BroadcastText 38568-38572). Ours: one line picked at random (the four rows regrouped into
-- group 0), the 4 s despawn, the 300 s respawn (= the shaman's), and the trigger (a death SetData from the shaman to
-- the captive within 10 yd - the static pairs stand 4-5 yd apart; retail summoned the shaman from the captive).
-- F3: the dying shaman's cyclone removal also limited to 10 yd (today the closest captive within the default 100 yd,
-- which can be another shaman's).
UPDATE `creature_text` SET `GroupID` = 0, `ID` = 1 WHERE `CreatureID` = 38643 AND `GroupID` = 1 AND `ID` = 0;
UPDATE `creature_text` SET `GroupID` = 0, `ID` = 2 WHERE `CreatureID` = 38643 AND `GroupID` = 2 AND `ID` = 0;
UPDATE `creature_text` SET `GroupID` = 0, `ID` = 3 WHERE `CreatureID` = 38643 AND `GroupID` = 3 AND `ID` = 0;
UPDATE `creature` SET `spawntimesecs` = 300 WHERE `id` = 38643 AND `map` = 648;
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 38643 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38643 AND `source_type` = 0 AND `id` IN (0, 1);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (38644, 38574) AND `source_type` = 0 AND `id` = 205;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(38643,0,0,1,38,0,100,1,1,1,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Goblin Captive - On Data 1 1 (shaman died) - Say Line 0 (random of 4) (No Repeat)'),
(38643,0,1,0,61,0,100,0,0,0,0,0,0,41,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Goblin Captive - Linked - Despawn In 4 s'),
(38644,0,205,0,6,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,38643,10,0,0,0,0,0,0,'Oomlot Shaman - On Death - Set Data 1 1 on closest Goblin Captive within 10 yd'),
(38574,0,205,0,6,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,38643,10,0,0,0,0,0,0,'Oomlot Shaman - On Death - Set Data 1 1 on closest Goblin Captive within 10 yd');
UPDATE `smart_scripts` SET `target_param2` = 10 WHERE `entryorguid` IN (38644, 38574) AND `source_type` = 0 AND `id` = 202 AND `action_type` = 28 AND `target_type` = 19;

-- Azshara, Secret Lab: When Science Attacks (14308). The fires burn, the interns shout and thank their rescuer.
-- Section B4, dossier B05-secret-lab (14308 claims 1, 2, 8 and the F-layout-counts hand-off).
-- Already there: the fires cast their two visuals and the interns their Immolation on spawn; a Fireliminator hit runs
-- the action lists 3602500 / 3606100 (credit to the caster, visuals off).
--
-- How a fire or an intern comes back. They were despawned by the list, and SmartAI's despawn hides the creature, removes
-- it 5 s later and the respawn then waits spawntimesecs plus the corpse time: a fire was back about 97 s after the
-- spray and an intern about 129 s, with 9 fires for 8 and (lab only) 8 interns for 6. Now nothing despawns: a fire
-- goes out and burns again 30 s later, a rescued intern says its line, is hidden after 4 s and is back burning
-- 26 s after that. The spray counts only on what burns (aura conditions on the two spellhit rows), which replaces
-- the cooldowns: one credit per burn, to the sprayer alone (no source shows sharing). So two players in the lab at once
-- find the first fires alight again before they have done their rounds. spawntimesecs is left alone.
--
-- Fires 36025. Sourced: both TDBs give them the aura 68277 Burnination (every 3 s 68278 "Fire Bad": 39 fire damage to
-- everything within 7 yd). The core's environmental damage effect hurts players only and sends just a combat-log line
-- for any other unit; the players-only condition on 68278 keeps those false lines off the interns. Ours: that
-- condition and the 30 s.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (36025, 36061);
UPDATE `smart_scripts` SET `event_flags` = 0, `event_param3` = 0, `event_param4` = 0 WHERE `entryorguid` = 36025 AND `source_type` = 0 AND `id` = 2;
DELETE FROM `smart_scripts` WHERE (`entryorguid` = 36025 AND `source_type` = 0 AND `id` = 3) OR (`entryorguid` = 3602500 AND `source_type` = 9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36025,0,3,0,11,0,100,0,0,0,0,0,0,75,68277,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Secret Lab Fires - On Respawn - Add Burnination'),
(3602500,9,1,0,0,0,100,0,0,0,0,0,0,33,36025,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Secret Lab Fires - Script - Kill credit to the Fireliminator''s user'),
(3602500,9,2,0,0,0,100,0,0,0,0,0,0,28,68277,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Secret Lab Fires - Script - Remove Burnination (out: no second credit)'),
(3602500,9,3,0,0,0,100,0,0,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Secret Lab Fires - Script - Remove fire visual'),
(3602500,9,4,0,0,0,100,0,0,0,0,0,0,28,65734,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Secret Lab Fires - Script - Remove smoke visual'),
(3602500,9,5,0,0,0,100,0,30000,30000,0,0,0,75,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Secret Lab Fires - Script - After 30 s the fire visual again'),
(3602500,9,6,0,0,0,100,0,0,0,0,0,0,75,65734,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Secret Lab Fires - Script - Smoke visual again'),
(3602500,9,7,0,0,0,100,0,0,0,0,0,0,75,68277,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Secret Lab Fires - Script - Burnination again (can be put out again)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 1 AND `SourceEntry` = 68278;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 3 AND `SourceEntry` = 36025 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,68278,0,0,32,0,16,0,0,0,0,0,'','Fire Bad (Secret Lab Fires) burns players only'),
(22,3,36025,0,0,1,1,68277,0,0,0,0,0,'','Secret Lab Fires - the spray counts only while the fire burns (Burnination)');

-- Research Interns 36061, the eight in the lab. Sourced: the on-fire shouts 36117-36123 (Wowhead 2011-11-06, 2010-11-27)
-- and the thanks of a rescued intern 36130 / 36132 / 36136 / 36137 (2011-02-14); 36128 / 36131 / 36133 are in the same
-- text block and inferred. Ours: how often they shout, the 4 s a rescued intern stays so that its line is read, the
-- 30 s, and that only an intern still burning (68294 Immolation) shouts an on-fire line: none follows its thanks.
-- SourceGroup = event id + 1, target 1 = the intern.
UPDATE `smart_scripts` SET `event_flags` = 0, `event_param3` = 0, `event_param4` = 0 WHERE `entryorguid` = 36061 AND `source_type` = 0 AND `id` = 1;
DELETE FROM `smart_scripts` WHERE (`entryorguid` = 36061 AND `source_type` = 0 AND `id` IN (2,3)) OR (`entryorguid` = 3606100 AND `source_type` = 9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36061,0,2,0,1,0,40,0,5000,20000,20000,40000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Research Intern - Out of Combat - On-fire shout'),
(36061,0,3,0,11,0,100,0,0,0,0,0,0,47,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Research Intern - On Respawn - Visible (killed while hidden after a rescue)'),
(3606100,9,1,0,0,0,100,0,0,0,0,0,0,33,36061,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Research Intern - Script - Kill credit to the Fireliminator''s user'),
(3606100,9,2,0,0,0,100,0,0,0,0,0,0,28,68294,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Research Intern - Script - Remove Immolation (rescued: no second credit)'),
(3606100,9,3,0,0,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Research Intern - Script - Rescue line'),
(3606100,9,4,0,0,0,100,0,4000,4000,0,0,0,47,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Research Intern - Script - Hidden after 4 s'),
(3606100,9,5,0,0,0,100,0,26000,26000,0,0,0,75,68294,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Research Intern - Script - 26 s later on fire again'),
(3606100,9,6,0,0,0,100,0,0,0,0,0,0,47,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Research Intern - Script - Visible again');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` IN (2,3) AND `SourceEntry` = 36061 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,36061,0,0,1,1,68294,0,0,0,0,0,'','Research Intern - the spray counts only while it burns (Immolation)'),
(22,3,36061,0,0,1,1,68294,0,0,0,0,0,'','Research Intern - the on-fire shout only while it burns (Immolation)');

-- The three interns at the Southern Rocketway Terminus (guids 243057, 243135, 243059; beside Greely and the end of
-- the 14310 cart) are not part of the fire: per-spawn SmartAI, which replaces the entry's rows, so they neither burn
-- nor shout nor count as rescues. The quest sends the player to "the inferno at the Secret Lab", and they are the
-- interns who admire the delivered core: 36162 / 36163 (inferred lines) are said when Automated Lab Transport 36098
-- id 6 sends data 1 1 at the cart's last node (243057 is the one within its 15 yd).
-- Evidence is split and this is a judgment: both TDBs carry 68294 in the template addon of 36061 and have no
-- per-spawn row for these three (taken literally, they burn too); this database has per-spawn addon rows without
-- auras for exactly these three and none for the lab's.
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (-243057, -243135, -243059) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-243057,0,0,0,38,0,100,0,1,1,10000,10000,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Research Intern (terminus) - On Data 1 1 (core delivered) - Say'),
(-243135,0,0,0,38,0,100,0,1,1,10000,10000,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Research Intern (terminus) - On Data 1 1 (core delivered) - Say'),
(-243059,0,0,0,38,0,100,0,1,1,10000,10000,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Research Intern (terminus) - On Data 1 1 (core delivered) - Say');

DELETE FROM `creature_text` WHERE `CreatureID` = 36061;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(36061,0,0,'The goggles! They do nothing!',12,0,100,0,0,0,0,36117,0,'Research Intern - on fire'),
(36061,0,1,'Fire ... FIRE!',12,0,100,0,0,0,0,36118,0,'Research Intern - on fire'),
(36061,0,2,'Again with the flames and the hurt.',12,0,100,0,0,0,0,36119,0,'Research Intern - on fire'),
(36061,0,3,'This whole place is gonna blow!',12,0,100,0,0,0,0,36120,0,'Research Intern - on fire'),
(36061,0,4,'This is one of our less productive colossal disasters.',12,0,100,0,0,0,0,36121,0,'Research Intern - on fire'),
(36061,0,5,'I''m on fire. Note that in the logs!',12,0,100,0,0,0,0,36122,0,'Research Intern - on fire'),
(36061,0,6,'My flesh!',12,0,100,0,0,0,0,36123,0,'Research Intern - on fire'),
(36061,1,0,'Thank you, thank you!',12,0,100,0,0,0,0,36128,0,'Research Intern - rescued'),
(36061,1,1,'Whew, thanks! I''m going to check and see if these results are repeatable.',12,0,100,0,0,0,0,36130,0,'Research Intern - rescued'),
(36061,1,2,'I should really try to burst into flames less often.',12,0,100,0,0,0,0,36131,0,'Research Intern - rescued'),
(36061,1,3,'Make a note: Fire bad.',12,0,100,0,0,0,0,36132,0,'Research Intern - rescued'),
(36061,1,4,'Hurry - save the others!',12,0,100,0,0,0,0,36133,0,'Research Intern - rescued'),
(36061,1,5,'I''m gonna go find some ointment.',12,0,100,0,0,0,0,36136,0,'Research Intern - rescued'),
(36061,1,6,'That wasn''t as bad as it looked.',12,0,100,0,0,0,0,36137,0,'Research Intern - rescued'),
(36061,2,0,'Wow - is that refined Azsharite?',12,0,100,0,0,0,0,36162,0,'Research Intern - core delivered (terminus)'),
(36061,2,1,'I never thought I''d see such a pure sample.',12,0,100,0,0,0,0,36163,0,'Research Intern - core delivered (terminus)');

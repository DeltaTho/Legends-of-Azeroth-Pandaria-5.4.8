-- Azshara, Commando Drop (24434): the stone's text, the reward scene and the way back to Valormok; the greetings of Andorel
-- and Chawg. Section C3, dossier C7-valormok-offensive (24434 claims 4, 6-10; finding F1).
--
-- What the player sees. At the Lorekeeper's Summoning Stone in Talrendis Point: "The enormous stone shimmers with focused
-- arcane energy.", and with the quest in the log the second paragraph "If Andorel's instructions are to be believed ..."
-- (broadcast_text 36738 / 36740). On turn-in Andorel's Image appears beside the stone, turns to the player and says "Well
-- done, <name>! Now then, let me assemble the team..."; three seconds later Ticker, Volt, Patch, Newt and Grit stand in a
-- row before the stone; Ticker "Boom, baby!", Patch "Okay, form it up! ...", Grit "Gassed up and good to go."; the image
-- "Very good. Whatever it is you boys do... Do a lot of it." and to the player "Don't forget, <name> - you can now use the
-- summoning stone to port yourself back to my location in Valormok!"; eight seconds later all six are gone. From then on
-- the stone offers "<Use the stone to teleport back to Valormok.>" and sets the player down in front of Andorel Sunsworn.
--
-- Sourced: the wiki's "Upon completion" notes (order and lines); QuestCompletionLog "Afterwards, it can be used as a
--   shortcut back to Valormok"; 5.4.8 DBC: 69590 Force Player to Summon Andorel (the stone's spell1; forces 69589 Summon
--   Andorel's Image 36924), 69594-69598 Summon Ticker / Volt / Patch / Newt / Grit (36926-36930), 69588 Teleport to
--   Valormok; all of them TARGET_DEST_DB with no spell_target_position row in any database (without one the destination
--   is the target itself: the teleport went nowhere); broadcast_text 36738-36743, 36756-36758; npc_text 15063 (= 36737)
--   and 15036 (= 36638).
-- Ours: every position (the image 4 yd south-west of the stone, the squad in a row 7.5 yd south of it, on open ground
--   clear of the Lorekeeper and kodo spawn points; the arrival 3 yd in front of Andorel); the timing; that the squad simply
--   appears ("drops in" has no spell or visual in the data); the squad immune and passive while it stands there, so the
--   Lorekeepers that respawn around the stone leave it alone; the menu-to-text pairs 10852 -> 15063 and 10844 -> 15036
--   (by id order; the TDB assigns the menus to the two NPCs and has no gossip_menu rows for them).
-- Not built: the vision of Teldrassil, Sulfuron Spire, Hyjal, Winterspring and Frostwhisper Gorge is the reward text;
--   there is no spell or creature for it.
-- The summons are not personal (SummonProperties 64): bystanders see the cameo. Two players handing in within the same
-- half minute get two overlapping scenes, and the first scene's ending also clears the second's squad (accepted).

-- 1. The stone's two texts (one passes in each quest state), the option, and the two empty greetings.
UPDATE `npc_text` SET `text0_0` = (SELECT `Text` FROM `broadcast_text` WHERE `ID` = 36738), `text0_1` = '',
  `BroadcastTextID0` = 36738, `Probability0` = 1 WHERE `ID` = 15064;
DELETE FROM `npc_text` WHERE `ID` = 15065;
INSERT INTO `npc_text` (`ID`,`text0_0`,`text0_1`,`BroadcastTextID0`,`lang0`,`Probability0`,`VerifiedBuild`)
SELECT 15065, `Text`, '', 36740, 0, 1, 0 FROM `broadcast_text` WHERE `ID` = 36740;
DELETE FROM `gossip_menu` WHERE (`MenuID` = 10853 AND `TextID` = 15065) OR (`MenuID` = 10852 AND `TextID` = 15063)
  OR (`MenuID` = 10844 AND `TextID` = 15036);
INSERT INTO `gossip_menu` (`MenuID`,`TextID`,`VerifiedBuild`) VALUES (10853,15065,0),(10852,15063,0),(10844,15036,0);
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 10853;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,
  `OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`)
SELECT 10853, 0, 0, `Text`, 36739, 1, 1, 0, 0, 0, 0, '', 0, 0 FROM `broadcast_text` WHERE `ID` = 36739;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` IN (14, 15) AND `SourceGroup` = 10853;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,10853,15064,0,0,47,0,24434,10,0,1,0,0,'','Lorekeeper''s Summoning Stone - plain text unless Commando Drop is in the log'),
(14,10853,15065,0,0,47,0,24434,10,0,0,0,0,'','Lorekeeper''s Summoning Stone - refocus text while Commando Drop is in the log (in progress or complete)'),
(15,10853,0,0,0,8,0,24434,0,0,0,0,0,'','Lorekeeper''s Summoning Stone - teleport option after Commando Drop');

-- 2. Positions (ours; z = terrain + 0.3).
DELETE FROM `spell_target_position` WHERE `id` IN (69588,69589,69594,69595,69596,69597,69598);
INSERT INTO `spell_target_position` (`id`,`effIndex`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(69588,0,1,3007.36,-4138.36,101.55,0.524),
(69589,0,1,2810.0,-3951.4,96.47,3.4),
(69594,0,1,2805.3,-3950.6,95.81,0.0),
(69595,0,1,2805.3,-3952.6,95.77,0.0),
(69596,0,1,2805.3,-3954.6,95.75,0.0),
(69597,0,1,2805.3,-3956.6,95.74,0.0),
(69598,0,1,2805.3,-3958.6,95.74,0.0);

-- 3. Lines (say, as the wiki's {{Text|say}}), copied from broadcast_text.
DELETE FROM `creature_text` WHERE `CreatureID` IN (36924,36926,36928,36930);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 36924, 0, 0, `Text`, 12, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Andorel''s Image - Commando Drop reward 1' FROM `broadcast_text` WHERE `ID` = 36741
UNION ALL SELECT 36924, 1, 0, `Text`, 12, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Andorel''s Image - Commando Drop reward 2' FROM `broadcast_text` WHERE `ID` = 36742
UNION ALL SELECT 36924, 2, 0, `Text`, 12, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Andorel''s Image - Commando Drop reward 3' FROM `broadcast_text` WHERE `ID` = 36743
UNION ALL SELECT 36926, 0, 0, `Text`, 12, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Ticker - Commando Drop' FROM `broadcast_text` WHERE `ID` = 36758
UNION ALL SELECT 36928, 0, 0, `Text`, 12, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Patch - Commando Drop' FROM `broadcast_text` WHERE `ID` = 36756
UNION ALL SELECT 36930, 0, 0, `Text`, 12, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Grit - Commando Drop' FROM `broadcast_text` WHERE `ID` = 36757;

-- 4. Scripts. The stone casts 69590 on the player it rewards, so the player casts the summon and is the image's
--    summoner (the lines carry his name); option 0 casts the teleport on him. The image runs the scene and removes
--    itself 27 s after it appeared; each squad member leaves by itself 23 s after it appeared, the same moment. Nobody
--    removes anybody else: two hand-ins within 27 s give two scenes that each end on their own, and a player who logs
--    out during his scene (the image is his summon and goes with him) leaves no squad behind.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (36918,36924,36926,36927,36928,36929,36930);
DELETE FROM `smart_scripts` WHERE (`source_type` = 0 AND `entryorguid` IN (36918,36924,36926,36927,36928,36929,36930))
  OR (`source_type` = 9 AND `entryorguid` = 3692400);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36918,0,0,0,20,0,100,0,24434,0,0,0,0,11,69590,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Lorekeeper''s Summoning Stone - On Quest ''Commando Drop'' Rewarded - Cast ''Force Player to Summon Andorel'' on Invoker'),
(36918,0,1,2,62,0,100,0,10853,0,0,0,0,11,69588,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Lorekeeper''s Summoning Stone - On Gossip Option 0 Selected - Cast ''Teleport to Valormok'' on Invoker'),
(36918,0,2,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Lorekeeper''s Summoning Stone - Linked - Close Gossip'),
(36924,0,0,1,54,0,100,0,0,0,0,0,0,66,0,0,0,0,0,0,23,0,0,0,0,0,0,0,0,'Andorel''s Image - On Just Summoned - Face Summoner'),
(36924,0,1,0,61,0,100,0,0,0,0,0,0,80,3692400,0,2,0,0,0,1,0,0,0,0,0,0,0,0,'Andorel''s Image - Linked - Run Script'),
(3692400,9,0,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,23,0,0,0,0,0,0,0,0,'Andorel''s Image - Script - Say Line 0 (to summoner)'),
(3692400,9,1,0,0,0,100,0,3000,3000,0,0,0,11,69594,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorel''s Image - Script - Cast ''Summon Ticker'''),
(3692400,9,2,0,0,0,100,0,0,0,0,0,0,11,69595,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorel''s Image - Script - Cast ''Summon Volt'''),
(3692400,9,3,0,0,0,100,0,0,0,0,0,0,11,69596,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorel''s Image - Script - Cast ''Summon Patch'''),
(3692400,9,4,0,0,0,100,0,0,0,0,0,0,11,69597,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorel''s Image - Script - Cast ''Summon Newt'''),
(3692400,9,5,0,0,0,100,0,0,0,0,0,0,11,69598,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorel''s Image - Script - Cast ''Summon Grit'''),
(3692400,9,6,0,0,0,100,0,2000,2000,0,0,0,84,0,0,0,0,0,0,19,36926,20,0,0,0,0,0,0,'Andorel''s Image - Script - Ticker Says Line 0'),
(3692400,9,7,0,0,0,100,0,3000,3000,0,0,0,84,0,0,0,0,0,0,19,36928,20,0,0,0,0,0,0,'Andorel''s Image - Script - Patch Says Line 0'),
(3692400,9,8,0,0,0,100,0,3000,3000,0,0,0,84,0,0,0,0,0,0,19,36930,20,0,0,0,0,0,0,'Andorel''s Image - Script - Grit Says Line 0'),
(3692400,9,9,0,0,0,100,0,3000,3000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorel''s Image - Script - Say Line 1'),
(3692400,9,10,0,0,0,100,0,4000,4000,0,0,0,1,2,0,0,0,0,0,23,0,0,0,0,0,0,0,0,'Andorel''s Image - Script - Say Line 2 (to summoner)'),
(3692400,9,11,0,0,0,100,0,8000,8000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorel''s Image - Script - Despawn Self'),
(36926,0,0,1,54,0,100,0,0,0,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ticker - On Just Summoned - Set Immune to PC and NPC'),
(36926,0,1,2,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ticker - Linked - Set Passive'),
(36926,0,2,0,61,0,100,0,0,0,0,0,0,41,23000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ticker - Linked - Despawn after 23 s'),
(36927,0,0,1,54,0,100,0,0,0,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Volt - On Just Summoned - Set Immune to PC and NPC'),
(36927,0,1,2,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Volt - Linked - Set Passive'),
(36927,0,2,0,61,0,100,0,0,0,0,0,0,41,23000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Volt - Linked - Despawn after 23 s'),
(36928,0,0,1,54,0,100,0,0,0,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Patch - On Just Summoned - Set Immune to PC and NPC'),
(36928,0,1,2,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Patch - Linked - Set Passive'),
(36928,0,2,0,61,0,100,0,0,0,0,0,0,41,23000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Patch - Linked - Despawn after 23 s'),
(36929,0,0,1,54,0,100,0,0,0,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Newt - On Just Summoned - Set Immune to PC and NPC'),
(36929,0,1,2,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Newt - Linked - Set Passive'),
(36929,0,2,0,61,0,100,0,0,0,0,0,0,41,23000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Newt - Linked - Despawn after 23 s'),
(36930,0,0,1,54,0,100,0,0,0,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Grit - On Just Summoned - Set Immune to PC and NPC'),
(36930,0,1,2,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Grit - Linked - Set Passive'),
(36930,0,2,0,61,0,100,0,0,0,0,0,0,41,23000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Grit - Linked - Despawn after 23 s');

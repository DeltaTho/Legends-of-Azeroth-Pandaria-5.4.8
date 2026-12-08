-- Azshara, The Blackmaw Doublecross (14435): what Haggrum and Andorel say when the disguise goes on, and Andorel's page.
-- Sourced:
--   * warcraft.wiki.gg quest Notes: on donning the disguise at Haggrum's Smokepit, Haggrum Bloodfist says "Har! You look
--     uglier than usual, <name>!" (broadcast_text 36552) and Andorel Sunsworn "That's a primitive disguise spell, orc, but
--     it should suffice." (36555). The hook is in the spell: effect 1 of 69054 Ambassador Disguise is a dummy on
--     TARGET_UNIT_SRC_AREA_ENTRY within 15 yd, which had no entry list and nobody listening.
--   * broadcast_text 36566 ("Haggrum's plan to infiltrate Blackmaw Hold is an ambitious one ... Put on that enchanted
--     disguise ..."), 36567 ("The magic that makes that disguise possible will hold up only a few minutes. I will teleport
--     you ...") and 36569 ("Poor $n. You've sent him on a suicide mission, Haggrum.") sit around his option 36568 "I am
--     ready. Teleport me to Blackmaw Hold." in the 5.4.8 client data.
-- Ours: which state shows which page (by their wording: 36566 while the quest is in progress, 36567 while disguised) and
-- that 36569 is said as the player is teleported away: the line goes out before the teleport, so that he reads it too
-- (after it he is 660 yd away). npc_text ids 15009 and 15014 are free ids next to his 15008.
-- Ours: the relay. The spell reaches 15 yd from the caster, the Smokepit allows the cast up to 15 yd from the fire, and
-- the two stand 5 and 7 yd from it on opposite sides, so one of them could be out of reach and stay silent. Whoever is
-- hit passes the player on and tells both to speak; each speaks once per 3 s, so two hits give one line each.
-- Andorel's ruins text 15008 stays the default. His menu had one text, so no row of it needed a condition before.

-- 1. Effect 1 of 69054 reaches only the two of them.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 69054;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,2,69054,0,0,31,0,3,8586,0,0,0,0,'','Ambassador Disguise effect 1 - Haggrum Bloodfist'),
(13,2,69054,0,1,31,0,3,36596,0,0,0,0,'','Ambassador Disguise effect 1 - Andorel Sunsworn');

-- 2. Lines.
DELETE FROM `creature_text` WHERE (`CreatureID` = 8586 AND `GroupID` = 0) OR (`CreatureID` = 36596 AND `GroupID` IN (0, 1));
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,
  `SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT v.c, v.g, 0, b.`Text`, 12, 0, 100, 0, 0, 0, 0, v.bt, 0, v.cm
FROM (SELECT 8586 c, 0 g, 36552 bt, 'Haggrum Bloodfist - the disguise goes on' cm UNION ALL
      SELECT 36596, 0, 36555, 'Andorel Sunsworn - the disguise goes on' UNION ALL
      SELECT 36596, 1, 36569, 'Andorel Sunsworn - as he teleports the player to Blackmaw Hold') v
JOIN `broadcast_text` b ON b.`ID` = v.bt;

-- 3. Scripts. Haggrum had none. Andorel's option: "Poor $n", close, teleport (ids 0, 1, 3).
--    Disguise: spell hit -> remember the player (list 1), hand him to the other one, set data 1/1 on both;
--    data 1/1 (3 s cooldown) -> say line 0 to that player.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (8586, 36596);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 8586 AND `source_type` = 0 AND `id` BETWEEN 0 AND 4;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36596 AND `source_type` = 0 AND `id` BETWEEN 0 AND 7;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
  `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,
  `action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,
  `target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8586,0,0,1,8,0,100,0,69054,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Haggrum Bloodfist - On Spellhit Ambassador Disguise - Store the player (list 1)'),
(8586,0,1,2,61,0,100,0,0,0,0,0,0,100,1,0,0,0,0,0,19,36596,30,0,0,0,0,0,0,'Haggrum Bloodfist - Linked - Send list 1 to Andorel'),
(8586,0,2,3,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Haggrum Bloodfist - Linked - Set Data 1 1 on self'),
(8586,0,3,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,36596,30,0,0,0,0,0,0,'Haggrum Bloodfist - Linked - Set Data 1 1 on Andorel'),
(8586,0,4,0,38,0,100,0,1,1,3000,3000,0,1,0,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Haggrum Bloodfist - On Data Set 1 1 - Say Line 0 to the disguised player'),
(36596,0,0,1,62,0,100,0,10824,0,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Andorel Sunsworn - On Gossip Select 10824/0 - Say Line 1 (Poor $n)'),
(36596,0,1,3,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Andorel Sunsworn - Linked - Close Gossip'),
(36596,0,3,0,61,0,100,0,0,0,0,0,0,62,1,0,0,0,0,0,7,0,0,0,0,4287.44,-5097.76,131.788,0,'Andorel Sunsworn - Linked - Teleport the player into Blackmaw Hold'),
(36596,0,2,4,8,0,100,0,69054,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Andorel Sunsworn - On Spellhit Ambassador Disguise - Store the player (list 1)'),
(36596,0,4,5,61,0,100,0,0,0,0,0,0,100,1,0,0,0,0,0,19,8586,30,0,0,0,0,0,0,'Andorel Sunsworn - Linked - Send list 1 to Haggrum'),
(36596,0,5,6,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Andorel Sunsworn - Linked - Set Data 1 1 on self'),
(36596,0,6,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,8586,30,0,0,0,0,0,0,'Andorel Sunsworn - Linked - Set Data 1 1 on Haggrum'),
(36596,0,7,0,38,0,100,0,1,1,3000,3000,0,1,0,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Andorel Sunsworn - On Data Set 1 1 - Say Line 0 to the disguised player');

-- 4. Andorel's page by state. The last matching gossip_menu row wins and rows load in key order 15008 < 15009 < 15014.
DELETE FROM `npc_text` WHERE `ID` IN (15009, 15014);
INSERT INTO `npc_text` (`ID`,`text0_0`,`text0_1`,`BroadcastTextID0`,`lang0`,`Probability0`,`VerifiedBuild`)
SELECT v.id, b.`Text`, b.`Text1`, v.bt, 0, 1, 0
FROM (SELECT 15009 id, 36566 bt UNION ALL SELECT 15014, 36567) v JOIN `broadcast_text` b ON b.`ID` = v.bt;
DELETE FROM `gossip_menu` WHERE `MenuID` = 10824 AND `TextID` IN (15009, 15014);
INSERT INTO `gossip_menu` (`MenuID`,`TextID`,`VerifiedBuild`) VALUES (10824, 15009, 0), (10824, 15014, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 10824;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,10824,15009,0,0,9,0,14435,0,0,0,0,0,'','Andorel text 15009 (put on the disguise) - The Blackmaw Doublecross in progress'),
(14,10824,15014,0,0,1,0,69059,0,0,0,0,0,'','Andorel text 15014 (it holds only a few minutes) - disguised (Friend of the Blackmaw)');
UPDATE `gossip_menu_option` SET `OptionNpcflag` = 1 WHERE `MenuID` = 10824 AND `OptionID` = 0;

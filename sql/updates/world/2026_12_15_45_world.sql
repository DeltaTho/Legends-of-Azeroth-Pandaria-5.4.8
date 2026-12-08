-- Azshara, Xylem's Asylum (14299): offered after the three trials, with Xylem's line and the portal he opens.
-- Ships with zone_azshara_b3.cpp (spell_azshara_see_tower_portal, spell_azshara_trial_stone_hides_tower_portal).
--
-- 1. Gate (user question Q4, default taken: all three trials). Both TDBs and Wowhead record no prerequisite; the
--    quest's own texts ("Quite marvelous of you! A pleasure to observe."; Joanna: "You seem to have survived the
--    trials") and the chain list of 2010-11-24 (trials 17-19, Asylum 20) place it after the trials. Conditions, so
--    that the trials' own addon rows (section B2) stay untouched. For "offered at once", delete this block.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 14299;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,14299,0,0,8,0,14300,0,0,0,0,0,'','Xylem''s Asylum requires The Trial of Fire'),
(19,0,14299,0,0,8,0,24478,0,0,0,0,0,'','Xylem''s Asylum requires The Trial of Frost'),
(19,0,14299,0,0,8,0,24479,0,0,0,0,0,'','Xylem''s Asylum requires The Trial of Shadow');

-- 2. The portal Xylem opens. Xylem's Retreat 201606 (guid 183686) stands on the very spot of the three trial portals
--    at the summit, and was visible and usable by everybody at all times: it overlapped whichever trial portal a stone
--    showed and let anyone skip to Bear's Head. Sourced from the DBC: 69952 "See Tower Portal" detects invisibility
--    type 5 (1000), can be cast in area 4801 only (AreaGroup 1843) and is built like the stones' 68694-68696 (types
--    7 / 8 / 9, section B2); its twin 93380 "See Tower Portal" is limited to Bear's Head 1224 (AreaGroup 2103), where
--    the second Xylem's Retreat (guid 183688, at the foot of the mountain) stands. So both portals get invisibility
--    type 5, and the detections go to players who have accepted Xylem's Asylum.
--    OURS: the detections' window (14299 in the log, complete or rewarded - the portals are used again for 14389 to
--    14391: "go back to the tower, take the portal again", "take the portal to his retreat"). spell_area gives them on
--    entering the area and on every quest status change there (Player::SendQuestUpdate -> UpdateAreaDependentAuras),
--    so accepting 14299 at the summit shows the portal and abandoning it hides both at once.
--    One portal at a time: a stone's spell removes 69952, and 69952 is not cast while a stone's detection is on the
--    player (C++), so a quest status change at the summit does not undo the stone he clicked. Step 3 gives it back.
DELETE FROM `gameobject_addon` WHERE `guid` IN (183686,183688);
INSERT INTO `gameobject_addon` (`guid`,`invisibilityType`,`invisibilityValue`) VALUES
(183686,5,1),   -- 201606 Xylem's Retreat, summit of the Arcane Pinnacle
(183688,5,1);   -- 201606 Xylem's Retreat, foot of Bear's Head

DELETE FROM `spell_area` WHERE (`spell` = 69952 AND `area` = 4801) OR (`spell` = 93380 AND `area` = 1224);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(69952,4801,14299,0,0,0,2,1,74,0),
(93380,1224,14299,0,0,0,2,1,74,0);

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_azshara_see_tower_portal','spell_azshara_trial_stone_hides_tower_portal');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(69952,'spell_azshara_see_tower_portal'),
(68694,'spell_azshara_trial_stone_hides_tower_portal'),   -- second script on section B2's three stone spells
(68695,'spell_azshara_trial_stone_hides_tower_portal'),
(68696,'spell_azshara_trial_stone_hides_tower_portal');

-- 3. Xylem's Image 36361 at the summit. Sourced: on accept he says broadcast 36943 "I have opened the portal to my
--    retreat. Go and rest. ..." (wiki, "Upon accept"). OURS: on accept, and whenever a player who has the quest
--    greets him, the Image takes the stones' detections off the player and the player casts 69952 on himself - the
--    retreat's portal shows, whichever stone was clicked before. (The cast is the player's: a cast by the Image would
--    fail the spell_area check of step 2, which needs a player caster. Without a stone's detection the accept is
--    already covered by spell_area and the cast is skipped: flag 32, aura not present.)
--    Text group 1 and SmartAI ids 10-15: group 0 is section B2's line for Watch Your Step (2026_12_15_26), and the
--    entry had no SmartAI. If another section gives 36361 a ScriptName, these rows and the UPDATE below do nothing.
DELETE FROM `creature_text` WHERE `CreatureID` = 36361 AND `GroupID` = 1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(36361,1,0,'I have opened the portal to my retreat. Go and rest. I''ll need you lively when our studies resume in the morning, you nimble little thing.',12,0,100,0,0,0,0,36943,0,'Image of Archmage Xylem - on accepting Xylem''s Asylum');

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36361 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36361 AND `source_type` = 0 AND `id` BETWEEN 10 AND 15;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
  `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,
  `action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,
  `target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36361,0,10,11,19,0,100,0,14299,0,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Image of Archmage Xylem - On Quest Accepted Xylem''s Asylum - Say Line 1'),
(36361,0,11,12,61,0,100,0,0,0,0,0,0,28,68694,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Image of Archmage Xylem - Linked - Remove See Shadow Portal From Invoker'),
(36361,0,12,13,61,0,100,0,0,0,0,0,0,28,68695,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Image of Archmage Xylem - Linked - Remove See Fire Portal From Invoker'),
(36361,0,13,14,61,0,100,0,0,0,0,0,0,28,68696,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Image of Archmage Xylem - Linked - Remove See Frost Portal From Invoker'),
(36361,0,14,0,61,0,100,0,0,0,0,0,0,85,69952,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Image of Archmage Xylem - Linked - Invoker Cast See Tower Portal'),
(36361,0,15,12,64,0,100,0,0,0,0,0,0,28,68694,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Image of Archmage Xylem - On Gossip Hello - Remove See Shadow Portal From Invoker (Xylem''s Asylum taken or done)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` IN (13,16) AND `SourceEntry` = 36361 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,16,36361,0,0,47,0,14299,74,0,0,0,0,'','Image of Archmage Xylem - show the tower portal again only with Xylem''s Asylum in the log, complete or rewarded');

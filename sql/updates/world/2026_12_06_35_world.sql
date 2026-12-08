-- DB/Stranglethorn Vale: The Final Voyage of the Brashtide 26697 flown on Kebok's Bold Wind Rider (plan S8: F2-I, EB1; Zone: stranglethorn-vale)
--
-- Sourced: Kebok's two options as both TDBs (menu 12643: 0 "Sorry, not here to chat.  I need a wind rider to take on a special
--   mission." BT 43820, 1 "Yes - I need another wind rider." BT 44118); option 0 summons the Bold Wind Rider 43777 (81883, the DBC
--   summon), option 1 the Brave Wind Rider 43855 (82051, Bloodsail's End: its script and positions are in 2026_12_06_36);
--   the rider's action bar 81886 Throw Handbombs / 81887 Return to Booty Bay (Wowhead 43777 abilities; UWOW template spell1-2);
--   81885 hits only Brashtide Crewmen 43717 and Attack Boats 43790 (the objectives), its knock-back only crewmen.
-- Ours: each option only while its quest is in progress; the summon point beside Kebok (UWOW/Legion smart_scripts row, no sniff)
--   and the landing of 81896 "Wyvern Exit Spell" at the same spot; the leash warning text (no broadcast text exists).
-- Pending Q9 (default built: free flight with a harbour leash; rails would replace npc_booty_bay_bold_wind_rider's control).

-- Kebok 737: menu 12643 options as both TDBs, each while its quest is in progress (mop had one option, shown to everyone,
-- that teleported the player onto the fleet's Crimson Veil)
DELETE FROM `gossip_menu_option` WHERE `MenuID`=12643;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(12643,0,0,'Sorry, not here to chat.  I need a wind rider to take on a special mission.',43820,1,1,0,0,0,0,'',0,0),
(12643,1,0,'Yes - I need another wind rider.',44118,1,1,0,0,0,0,'',0,0);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12643;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12643,0,0,0,47,0,26697,8,0,0,0,0,'','Kebok - option 0 while The Final Voyage of the Brashtide is in progress'),
(15,12643,1,0,0,47,0,26703,8,0,0,0,0,'','Kebok - option 1 while Bloodsail''s End is in progress');

UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=737;
DELETE FROM `smart_scripts` WHERE `entryorguid`=737 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(737,0,0,1,62,0,100,0,12643,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kebok - On Gossip Option 0 Selected - Close Gossip'),
(737,0,1,0,61,0,100,0,0,0,0,0,0,85,81883,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kebok - Linked - Invoker Casts ''The Final Voyage of the Brashtide: Summon Wind Rider'''),
(737,0,2,3,62,0,100,0,12643,1,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kebok - On Gossip Option 1 Selected - Close Gossip'),
(737,0,3,0,61,0,100,0,0,0,0,0,0,85,82051,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kebok - Linked - Invoker Casts ''Bloodsail''s End: Summon Wind Rider''');

-- Where the wind riders appear (beside Kebok, on his platform) and where 81896 sets a rider down: ours (UWOW row's spot)
DELETE FROM `spell_target_position` WHERE `id` IN (81883,81896);
INSERT INTO `spell_target_position` (`id`,`effIndex`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(81883,0,0,-14438.6,522.559,26.579,0.58),
(81896,0,0,-14438.6,522.559,26.579,0.58);

-- Bold Wind Rider 43777: the C++ rider (free flight, leash, return) and its two buttons
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_booty_bay_bold_wind_rider', `spell1`=81886, `spell2`=81887 WHERE `entry`=43777;
DELETE FROM `smart_scripts` WHERE `entryorguid`=43777 AND `source_type`=0;

DELETE FROM `creature_text` WHERE `CreatureID`=43777;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(43777,0,0,'Return to Blackwater Cove, or the wind rider will take you back to Booty Bay!',42,0,100,0,0,0,0,0,0,'Bold Wind Rider - leash warning (ours, no broadcast text)');

-- Explosives Impact 81885 (TARGET_UNIT_DEST_AREA_ENTRY, 10 yd): effects 0 and 2 (dummies) on crewmen and attack boats, effect 1
-- (knock-back 150/150) on crewmen only - without these it hits every unit near the impact and throws bystanders
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=81885;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,5,81885,0,0,31,0,3,43717,0,0,0,0,'','Explosives Impact - effects 0 and 2 on Brashtide Crewman'),
(13,5,81885,0,1,31,0,3,43790,0,0,0,0,'','Explosives Impact - effects 0 and 2 on Brashtide Attack Boat'),
(13,2,81885,0,0,31,0,3,43717,0,0,0,0,'','Explosives Impact - knock-back on Brashtide Crewman only');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (81885,81887);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(81885,'spell_booty_bay_explosives_impact'),
(81887,'spell_booty_bay_return_to_booty_bay');

-- Ashenvale (Horde), S6: Vhulgra 12616 flies a player on 13848 Bad News Bear-er to Zoram'gar (dossier B, draft B_for_G).
-- Sourced: quest text "Speak to Vhulgra when you're ready to make the trip"; wiki Notes; comment 2010-12-20 [+7]; option text BT 34238;
--   spell 64577 "Splintertree to Zoramgar" = SEND_TAXI path 1200 (nodes 344 -> 345) on the caster, so the player casts it.
-- Condition: 13848 has no objectives and completes on accept, so QUESTTAKEN (incomplete only) would never be true: QUESTSTATE 47
--   mask 10 (complete 2 | incomplete 8); gone once rewarded (D's correction, ConditionMgr.cpp:517).
-- Ours: the option stays while 13848 is in the log (the ride can be repeated), as no source limits it.
-- 13848: "Speak to Vhulgra when you're ready to make the trip"; option text BT 34238; TaxiPath 1200 (nodes 344 -> 345
-- "Quest - Splintertree Post -> Zoramgar"); 64577 is SEND_TAXI on the caster, so the player casts it (INVOKER_CAST).
DELETE FROM `gossip_menu_option` WHERE `MenuID`=10434 AND `OptionID`=1;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(10434,1,0,'I am on a task from Kadrak. I must get to Zoram''gar right away!',34238,1,1,0,0,0,0,'',0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10434 AND `SourceEntry`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10434,1,0,0,47,0,13848,10,0,0,0,0,'','Vhulgra - free ride to Zoram''gar while Bad News Bear-er is in the log (complete or incomplete)');
DELETE FROM `smart_scripts` WHERE `entryorguid`=12616 AND `source_type`=0 AND `id` IN (3,4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(12616,0,3,4,62,0,100,0,10434,1,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Vhulgra - On Gossip Option 1 Selected - Close Gossip'),
(12616,0,4,0,61,0,100,0,0,0,0,0,0,85,64577,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Vhulgra - Linked - Invoker Cast Splintertree to Zoramgar');

-- Ashenvale, To Hellscream's Watch (13923): Andruk flies you there. Sourced: quest text "Speak with Andruk. I've arranged for
-- him to transport you directly"; wiki gossip "Grimfang has ordered me to Hellscream's Watch." (BT 34549); TaxiPath 1223 =
-- node 349 "Andruk, Zoram'gar" (2 yd from Andruk) -> node 350 "Hellscream's Watch", cost 0, Horde mount 2224 (DBC).
-- Ours: neither TDB has the option; wiring by SmartAI (close gossip, ACTIVATE_TAXI 1223 on the player; the player must be
-- within 10 yd of node 349, which gossip range from Andruk keeps). 13923 has no objectives and is complete on accept, so the
-- option is keyed on QUESTSTATE complete|incomplete (mask 10), not QUESTTAKEN (incomplete only in this core). It stays while
-- the quest is in the log (a second free flight is possible; harmless).
DELETE FROM `gossip_menu_option` WHERE `MenuID`=10500 AND `OptionID`=1;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(10500,1,0,'Grimfang has ordered me to Hellscream''s Watch.',34549,1,1,0,0,0,0,'',0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10500 AND `SourceEntry`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10500,1,0,0,47,0,13923,10,0,0,0,0,'','Andruk - ride to Hellscream''s Watch while To Hellscream''s Watch is in the log');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=11901;
DELETE FROM `smart_scripts` WHERE `entryorguid`=11901 AND `source_type`=0 AND `id` IN (3,4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(11901,0,3,4,62,0,100,0,10500,1,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Andruk - On Gossip Option 1 Selected - Close Gossip'),
(11901,0,4,0,61,0,100,0,0,0,0,0,0,52,1223,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Andruk - Linked - Activate Taxi Zoram''gar to Hellscream''s Watch');

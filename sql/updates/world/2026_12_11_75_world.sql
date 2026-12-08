-- Kezan KB-5 (14109 / 14110 The New You, abandon path): the bank teller pays out ten more Stacks of Macaroons.
-- Abandoning The New You destroys the ten Stack of Macaroons 47044 (ItemDrop4, Player::DestroyQuestItems) and any piece already
-- bought; retaking it from the teller left no way to pay the merchants (26711/26712, the only source, are rewarded): the chain
-- stopped for good. OURS, inferred: the teller's completion text of 26711/26712 says "Come back anytime if you need more", 5.4.8
-- keeps the option text (BroadcastText 35351 "I need to make a withdrawal. Ten stacks of macaroons!"), and 66779 "The New You:
-- Create Macaroons" (orphan, creates the item on its unit target, the teller - hence ADD_ITEM). No TDB has the option row.
-- Shown only while The New You (male 14109 / female 14110) is in progress and the player has no macaroons in bags or bank, so it
-- never doubles the ten (item max count 10). 35120's SmartAI rows 0-2 are kz-q's (2026_12_11_18): this file owns ids 3-4 only.
-- Idempotent.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=35120 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=35120 AND `source_type`=0 AND `id` IN (3,4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35120,0,3,4,62,0,100,0,10618,0,0,0,0,56,47044,10,0,0,0,0,7,0,0,0,0,0,0,0,0,'FBoK Bank Teller - On Gossip Option 0 Selected - Add 10 Stack of Macaroons (withdrawal)'),
(35120,0,4,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'FBoK Bank Teller - Linked - Close Gossip');
DELETE FROM `gossip_menu_option` WHERE `MenuID`=10618 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(10618,0,0,'I need to make a withdrawal. Ten stacks of macaroons!',35351,1,1,0,0,0,0,'',0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10618 AND `SourceEntry`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10618,0,0,0,9,0,14109,0,0,0,0,0,'','FBoK Bank Teller: withdrawal while The New You (male) is in progress'),
(15,10618,0,0,0,2,0,47044,1,1,1,0,0,'','FBoK Bank Teller: withdrawal only without macaroons (bags or bank)'),
(15,10618,0,0,1,9,0,14110,0,0,0,0,0,'','FBoK Bank Teller: withdrawal while The New You (female) is in progress'),
(15,10618,0,0,1,2,0,47044,1,1,1,0,0,'','FBoK Bank Teller: withdrawal only without macaroons (bags or bank)');

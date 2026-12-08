-- Cape of Stranglethorn, Let's See What You've Got, Zanzil (26534, Horde): Jasper's three test subjects in the Hardwrench
-- Hoosegow take the drink.
--
-- Sourced (wiki Notes, broadcast texts 43210-43229 / 43244 / 43247, comment 2011-07-26 [+21]): each prisoner greets you and has
-- "<Offer the ... a drink.>"; Gmurgl heads for the door and a Hardwrench Guard yells "Not so fast, wet guy!" and shoots him;
-- Orgus feels ill and blows up (80746 Orgus' Belly Bomb: credit, knockback, kills him); Softbeard turns into a zombie (80754
-- Bartholomew's Demise: credit, transform into 1488) and a guard yells "Zombie pirates?! Kill it!" and shoots him (80756
-- Hardwrench Instakill Shot, "shot down by the guard"). mop had no options, "Missing npc_text" greetings, no texts and no script,
-- so nothing credited. The prisoners respawn in 60 s (hotfix 2010-11-30: usable again; the respawn gives back the gossip flag).
-- Ours: Gmurgl walks 6 yd along his facing (the door position is unknown); the timings between lines; the option shows only with
-- the quest in the log; the gossip flag is taken while a prisoner reacts, so a second player waits for the respawn.
UPDATE `npc_text` SET `text0_0` = '<The murloc looks at you with thirsty eyes.>', `BroadcastTextID0` = 43210, `Probability0` = 1 WHERE `ID` = 16380;
UPDATE `npc_text` SET `text0_0` = '$R come to look at Orgus?  Take picture, last longer.', `BroadcastTextID0` = 43212, `Probability0` = 1 WHERE `ID` = 16381;
UPDATE `npc_text` SET `text0_0` = 'Yarr, thar be nary a soul s''thirsty as me, says I.', `BroadcastTextID0` = 43214, `Probability0` = 1 WHERE `ID` = 16382;
DELETE FROM `gossip_menu_option` WHERE `MenuID` IN (11700,11701,11702) AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(11700,0,0,'<Offer the murloc a drink.>',43211,1,1,0,0,0,0,NULL,0,0),
(11701,0,0,'<Offer the ogre a drink.>',43213,1,1,0,0,0,0,NULL,0,0),
(11702,0,0,'<Offer the pirate a drink.>',43215,1,1,0,0,0,0,NULL,0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` IN (11700,11701,11702);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,11700,0,0,0,9,0,26534,0,0,0,0,0,'','Gmurgl - offer the drink only with Let''s See What You''ve Got, Zanzil'),
(15,11701,0,0,0,9,0,26534,0,0,0,0,0,'','Orgus - offer the drink only with Let''s See What You''ve Got, Zanzil'),
(15,11702,0,0,0,9,0,26534,0,0,0,0,0,'','Softbeard - offer the drink only with Let''s See What You''ve Got, Zanzil');
-- Orgus' Belly Bomb's knockback (effect 1, 10 yd area of any unit) only throws players back ("you are knocked back"), not the
-- guards or the other prisoners (ours).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 80746;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,2,80746,0,0,32,0,16,0,0,0,0,0,'','Orgus'' Belly Bomb - knockback only players');
DELETE FROM `creature_text` WHERE `CreatureID` IN (43204,43205,43219);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(43204,0,0,'Oh... Orgus not feel so good...',12,0,100,0,0,0,0,43224,0,'Orgus - drink 1'),
(43204,1,0,'Orgus think something wrong with $r lemonade...',12,0,100,0,0,0,0,43225,0,'Orgus - drink 2'),
(43205,0,0,'Well blow me down!  The landlubber scalawag comes bearin'' rum!',12,0,100,0,0,0,0,43227,0,'Softbeard - drink 1'),
(43205,1,0,'Yarr?',12,0,100,0,0,0,0,43228,0,'Softbeard - drink 2'),
(43205,2,0,'Shiver me timbers!',12,0,100,0,0,0,0,43229,0,'Softbeard - transformed'),
(43219,0,0,'Not so fast, wet guy!',14,0,100,0,0,0,0,43244,0,'Hardwrench Guard - Gmurgl escapes'),
(43219,1,0,'Zombie pirates?!  Kill it!',14,0,100,0,0,0,0,43247,0,'Hardwrench Guard - Softbeard turns');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (43203,43204,43205) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (43203,43204,43205) AND `source_type` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (4320300,4320400,4320500) AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43203,0,0,1,62,0,100,0,11700,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gmurgl - Gossip Select - Close Gossip'),
(43203,0,1,2,61,0,100,0,0,0,0,0,0,33,43203,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gmurgl - Gossip Select - Credit invoker'),
(43203,0,2,0,61,0,100,0,0,0,0,0,0,80,4320300,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Gmurgl - Gossip Select - Run Script'),
(4320300,9,0,0,0,0,100,0,0,0,0,0,0,83,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Gmurgl - Script - Remove gossip flag'),
(4320300,9,1,0,0,0,100,0,500,500,0,0,0,69,1,0,0,0,0,0,8,0,0,0,0,-13307.1,698.6,4.0,0,'Gmurgl - Script - Walk towards the guards at the door (OURS: 6 yd along his facing)'),
(4320300,9,2,0,0,0,100,0,3000,3000,0,0,0,1,0,0,0,0,0,0,19,43219,20,0,0,0,0,0,0,'Gmurgl - Script - Hardwrench Guard yells'),
(4320300,9,3,0,0,0,100,0,1000,1000,0,0,0,86,80756,2,19,43219,20,0,1,0,0,0,0,0,0,0,0,'Gmurgl - Script - Guard shoots Gmurgl (Hardwrench Instakill Shot)'),
(43204,0,0,1,62,0,100,0,11701,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Orgus - Gossip Select - Close Gossip'),
(43204,0,1,2,61,0,100,0,0,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Orgus - Gossip Select - Store invoker'),
(43204,0,2,0,61,0,100,0,0,0,0,0,0,80,4320400,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Orgus - Gossip Select - Run Script'),
(4320400,9,0,0,0,0,100,0,0,0,0,0,0,83,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Orgus - Script - Remove gossip flag'),
(4320400,9,1,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Orgus - Script - Say 0'),
(4320400,9,2,0,0,0,100,0,4000,4000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Orgus - Script - Say 1'),
(4320400,9,3,0,0,0,100,0,3000,3000,0,0,0,33,43204,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Orgus - Script - Credit stored player'),
(4320400,9,4,0,0,0,100,0,0,0,0,0,0,11,80746,2,0,0,0,0,12,1,0,0,0,0,0,0,0,'Orgus - Script - Cast Orgus'' Belly Bomb (knockback, kills Orgus)'),
(43205,0,0,1,62,0,100,0,11702,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Softbeard - Gossip Select - Close Gossip'),
(43205,0,1,2,61,0,100,0,0,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Softbeard - Gossip Select - Store invoker'),
(43205,0,2,0,61,0,100,0,0,0,0,0,0,80,4320500,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Softbeard - Gossip Select - Run Script'),
(4320500,9,0,0,0,0,100,0,0,0,0,0,0,83,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Softbeard - Script - Remove gossip flag'),
(4320500,9,1,0,0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Softbeard - Script - Say 0'),
(4320500,9,2,0,0,0,100,0,4000,4000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Softbeard - Script - Say 1'),
(4320500,9,3,0,0,0,100,0,2000,2000,0,0,0,11,80754,2,0,0,0,0,12,1,0,0,0,0,0,0,0,'Softbeard - Script - Cast Bartholomew''s Demise (credit + ghoul form)'),
(4320500,9,4,0,0,0,100,0,0,0,0,0,0,33,43205,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Softbeard - Script - Credit stored player'),
(4320500,9,5,0,0,0,100,0,1500,1500,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Softbeard - Script - Say 2'),
(4320500,9,6,0,0,0,100,0,2000,2000,0,0,0,1,1,0,0,0,0,0,19,43219,20,0,0,0,0,0,0,'Softbeard - Script - Hardwrench Guard yells'),
(4320500,9,7,0,0,0,100,0,1000,1000,0,0,0,86,80756,2,19,43219,20,0,1,0,0,0,0,0,0,0,0,'Softbeard - Script - Guard shoots Softbeard');

-- Kezan: three both-TDB rows nobody had disposed of (coverage audit list 3: 3.1, 3.2, 3.5).
--
-- 3.1 Vinny Slapchop 37500 (phase 32, the bank-heist chapter): npcflag gossip + vendor and four vendor items, but gossip menu
-- 10903 has no option, so his rocks cannot be bought; no AI, so his seven lines are never said.
-- Sourced: TDB 4.4.2 / 12.1.0: menu 10903 option "Vinny, I just gotta get me a genuine Cataclysm souvenir!" (vendor icon;
-- BroadcastText 37107) and SmartAI "On Update - Say Line 0" (initial 15-60 s, repeat 30-350 s); Wowhead 14122 2012-01-01 [+6]
-- ("buy your souvenir rocks from Vinny Slapchop"). Ours: out of combat only (event 1 instead of 60; he never fights).
-- 3.2 Micro Mechachicken 48519 (KTC HQ): TDB 4.4.2 / 12.1.0 template auras 71423 "The Biggest Egg Ever: Mechachicken
-- Overload" and 89125 "Micro Mechachicken: Grow" (scale), missing here.
-- 3.5 Training Dummy 48304: mop's unit_flags2 adds CANNOT_TURN (0x8000); it is in neither TDB.
-- Not changed (disposed in K-Q.md): 3.3 homie copies 35207/35209/35210/37708-37710 - both TDBs name SmartAI but have no rows
-- for them; 3.4 bunny 23837's 40163 Teleport is a Northrend data-set row of the generic bunny (noise).
DELETE FROM `gossip_menu_option` WHERE `MenuID`=10903 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(10903,0,1,'Vinny, I just gotta get me a genuine Cataclysm souvenir!',37107,3,128,0,0,0,0,'',0,0);
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=37500 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=37500 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(37500,0,0,0,1,0,100,0,15000,60000,30000,350000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Vinny Slapchop - Out of Combat - Yell Line 0');
UPDATE `creature_template_addon` SET `auras`='71423 89125' WHERE `entry`=48519;
UPDATE `creature_template` SET `unit_flags2`=`unit_flags2`&~0x8000 WHERE `entry`=48304;

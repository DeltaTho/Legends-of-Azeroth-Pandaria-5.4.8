-- Stranglethorn Vale (Cape), 4621 Avast Ye, Admiral!: Firallon cheers the new admiral; Fleet Master Seahorn's attack text in the attack
-- (internal notes F2.md 4621 row 5 / F2-G, F1.md H5 and F2.md H4; plan S2: 2546 SAI id 3 and actionlist 254600 -
-- S8 owns 2546 ids 1-2 and 4-9 and lists 254601-254609 and keeps 2546 on SmartAI).
-- Sourced: both TDBs: on the 4621 reward Firallon runs list 254600 - line 0 "Three cheers for <name> -- Admiral o' the Bloodsail
-- Buccaneers!" after 0.4 s, then line 1 "Hip hip... arrrrr..." three times (2 s, 1.5 s, 1.5 s); his texts 0 / 1 exist, nothing said them.
-- Seahorn: both TDBs list npc_text 16589 ("I'm getting too old for this! There's too many of them!", BT 44558) in his menu 11744 beside
-- 16441; mop lacks the row. Ours: shown only in the attack, by the attack phase's own test (Doublerum 26678 rewarded, Bloodsail's End
-- 26703 neither rewarded nor complete - the end S3's F2-E gives the phase), as Revilgaz's 16588 (G-L). Player::GetGossipTextId keeps
-- the last fitting text by TextID, so 16589 wins over 16441 while the conditions hold.
-- Not done: Yancey's traitor text after Bloodsail's End (broadcast 43566) - neither TDB has an npc_text or gossip row for it (menu 11740
-- holds only 16434 / 16435 in both), and mop has no npc_text carrying 43566; skipped as the plan says.

DELETE FROM `smart_scripts` WHERE (`entryorguid`=2546 AND `source_type`=0 AND `id`=3) OR (`entryorguid`=254600 AND `source_type`=9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2546,0,3,0,20,0,100,0,4621,0,0,0,0,80,254600,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Fleet Master Firallon - On Quest ''Avast Ye, Admiral!'' Rewarded - Run Actionlist'),
(254600,9,0,0,0,0,100,0,400,400,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Fleet Master Firallon - Actionlist - Say Line 0'),
(254600,9,1,0,0,0,100,0,2000,2000,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Fleet Master Firallon - Actionlist - Say Line 1'),
(254600,9,2,0,0,0,100,0,1500,1500,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Fleet Master Firallon - Actionlist - Say Line 1'),
(254600,9,3,0,0,0,100,0,1500,1500,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Fleet Master Firallon - Actionlist - Say Line 1');

DELETE FROM `gossip_menu` WHERE `MenuID`=11744 AND `TextID`=16589;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`,`VerifiedBuild`) VALUES (11744,16589,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=11744 AND `SourceEntry`=16589;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,11744,16589,0,0,8,0,26678,0,0,0,0,0,'','Fleet Master Seahorn - attack text after Doublerum'),
(14,11744,16589,0,0,8,0,26703,0,0,1,0,0,'','Fleet Master Seahorn - attack text until Bloodsail''s End is rewarded'),
(14,11744,16589,0,0,28,0,26703,0,0,1,0,0,'','Fleet Master Seahorn - attack text ends with Firallon dead (Bloodsail''s End complete)');

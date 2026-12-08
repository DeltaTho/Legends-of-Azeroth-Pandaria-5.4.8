-- Lost Isles (LI-Q2): 25123 Throw It On the Ground! - Blastshadow, Delicia and the soulstone (dossier L5 F4).
-- What the player sees: Blastshadow says "What? You're not supposed to be here. You're dead!" and Delicia "Kill that goblin,
-- quickly!" as they engage; when he dies Delicia yells "NOOOOOOO!" and is gone 2 s later; the soulstone used on HIS
-- corpse gives the credit, the corpse vanishes and the follower Greely yells "We're not a part of your system!"; he is
-- back within 30 s. Delicia's corpse is no longer a target and drops no soulstone (61).
-- Sourced: quest text (kill him quickly and the demon goes back), wiki ("The succubus will die when he does"; Greely's line
-- on success), comment 2010-12-10 [+71] (use the stone on his corpse; respawn within 30 s); texts 39194 / 39195 / 39199
-- = TDB both; 73711 "Throw It On The Ground!: Dummy To Assistant Greely" (condition 13 -> 39199 exists).
-- Ours: the trigger of the yells (aggro / death), the 1 s / 2 s despawns, Delicia found within 40 yd, and Delicia's
-- respawn set to his 30 s so the pair comes back together.
-- Greely's yell needs her SmartAI row (66, spellhit 73711).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceEntry` = 73702 AND `ConditionTypeOrReference` = 31;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,73702,0,0,31,1,3,39194,0,0,0,0,'','Blastshadow''s Soulstone - only on Blastshadow the Brutemaster');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39194 AND `source_type` = 0 AND `id` BETWEEN 0 AND 4;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39195 AND `source_type` = 0 AND `id` BETWEEN 0 AND 2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39194,0,0,1,8,0,100,0,73702,0,0,0,0,33,39276,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Blastshadow - On Spellhit Soulstone - Kill Credit'),
(39194,0,1,2,61,0,100,0,0,0,0,0,0,85,73711,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Blastshadow - Linked - Invoker Casts Dummy To Assistant Greely'),
(39194,0,2,0,61,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blastshadow - Linked - Despawn In 1 s'),
(39194,0,3,0,4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Blastshadow - On Aggro - Say Line 0'),
(39194,0,4,0,6,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,39195,40,0,0,0,0,0,0,'Blastshadow - On Death - Set Data 1 1 on Delicia'),
(39195,0,0,0,4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Delicia Whipsnaps - On Aggro - Say Line 0'),
(39195,0,1,2,38,0,100,0,1,1,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Delicia Whipsnaps - On Data 1 1 - Yell Line 1'),
(39195,0,2,0,61,0,100,0,0,0,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Delicia Whipsnaps - Linked - Despawn In 2 s');
UPDATE `creature` SET `spawntimesecs` = 30 WHERE `id` IN (39194, 39195) AND `map` = 648;

-- Northern Stranglethorn: A Lashtail Hatchling starts on the 12th egg; the Bal'lal skull pile calls a lost hatchling back.
--
-- F10 A Lashtail Hatchling 26317 (H): nothing launched it. Sourced: auto-accepted with the egg and the hatchling at your side when
--   the 12th Lashtail Egg of Raptor Risk dies (wiki "Automatic or Mok'thardin"; 2011-05-08 [+45]; 2010-12-05 [+2] "the game will
--   auto accept the quest ... you will notice him following you"). Retail did it with server-side 79643 Launch Quest / 79689
--   Forcecast Summon Hatchling (names only in both TDBs, no effects). Ours: SmartAI on the egg 42620. Kill credit is given before
--   the death event (Unit::Kill), so on the 12th egg Raptor Risk is already complete: the killer gets 26317 (AddQuest gives the egg
--   item, the auto-accept details window is shown) and summons the hatchling (79648); 26317 has no objectives, so it is then
--   completed (CALL_AREAEXPLOREDOREVENTHAPPENS -> CompleteQuest, as the accept handler does): Mok'thardin shows a yellow "?". A pet's killing blow or a group member's
--   kill fails the player conditions: Mok'thardin stays the sourced fallback. The egg is a civilian (flags_extra 2): its new
--   SmartAI starts no fights.
-- F9 Favored Skull 26323 (H) / 26745 (A), lost hatchling: sourced (2012-04-18 [+19], 2013-02-21, 2012-03-01 [+3]) entering the
--   Bal'lal Ruins without a hatchling, she appears, grabs a skull and offers the quest (retail 79681 Skull Bunny Calls Players ->
--   79689, nothing casts them here). Ours: the skull pile bunny 42762 casts nothing itself; a player in its line of sight within
--   30 yd who is at the Favored Skull step (H: I Think She's Hungry rewarded, Favored Skull never taken; A: the same plus Spared
--   from Madness rewarded) and has no hatchling of his own within 60 yd (the search runs from the player, so only his private
--   hatchling counts) summons one (79648). 5 s cooldown per bunny, restarting only when the conditions pass, so a second player is
--   served at once and a player standing there keeps the same hatchling.
-- After the chain (review round 1, ours): A Lashtail Hatchling: Summon Questgiver Hatchling 79648 is refused once Bloodlord Mandokir
-- (H 26334 or A 26748) is rewarded, so Bad Medicine's reward spell (79648, both TDBs) handed in late does not bring her back after
-- Mandokir took her (the egg is consumed then, so nothing else casts it).
-- Plan Q13 (pending, default no): the hatchling coming back by herself at Bal'lal after the whole chain is NOT built
-- (A1_q13_variant.sql not loaded).
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=42620 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=42620 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42620,0,0,1,6,0,100,0,0,0,0,0,0,7,26317,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Lashtail Egg - On Death (Raptor Risk complete) - Add quest A Lashtail Hatchling to the killer'),
(42620,0,1,2,61,0,100,0,0,0,0,0,0,85,79648,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Lashtail Egg - Linked - Killer summons the Lashtail Hatchling'),
(42620,0,2,0,61,0,100,0,0,0,0,0,0,15,26317,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Lashtail Egg - Linked - Complete A Lashtail Hatchling (complete on accept)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=42620;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,42620,0,0,28,0,26278,0,0,0,0,0,'','Lashtail Egg death - killer has Raptor Risk complete'),
(22,1,42620,0,0,47,0,26317,1,0,0,0,0,'','Lashtail Egg death - killer has never taken A Lashtail Hatchling (none)');

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=42762 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=42762 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42762,0,0,0,10,0,100,0,1,30,5000,5000,1,85,79648,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Mandokir Skull Pile Bunny - Player in LOS at the Favored Skull step - Player summons the Lashtail Hatchling');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=42762;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,42762,0,0,8,0,26321,0,1,0,0,0,'','Skull pile - H: I Think She''s Hungry rewarded'),
(22,1,42762,0,0,47,0,26323,1,0,0,0,0,'','Skull pile - H: Favored Skull never taken'),
(22,1,42762,0,0,29,0,42736,60,0,1,0,0,'','Skull pile - H: no own Lashtail Hatchling within 60 yd'),
(22,1,42762,0,1,8,0,26739,0,1,0,0,0,'','Skull pile - A: I Think She''s Hungry rewarded'),
(22,1,42762,0,1,8,0,26736,0,1,0,0,0,'','Skull pile - A: Spared from Madness rewarded'),
(22,1,42762,0,1,47,0,26745,1,0,0,0,0,'','Skull pile - A: Favored Skull never taken'),
(22,1,42762,0,1,29,0,42736,60,0,1,0,0,'','Skull pile - A: no own Lashtail Hatchling within 60 yd');DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=79648;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,79648,0,0,8,0,26334,0,1,1,0,0,'','Summon Questgiver Hatchling - not after Bloodlord Mandokir (H)'),
(17,0,79648,0,0,8,0,26748,0,1,1,0,0,'','Summon Questgiver Hatchling - not after Bloodlord Mandokir (A)');

-- Lost Isles (LI-Q2, walk LW6): the labor mine - Greely's lines personal, the follower Gobber banks, no cola wasted.
-- 1. The follower Greely 39199 is personal (only her owner sees her); her four lines went to every player in range, who
--    read text from an NPC they cannot see. Each line has a player target (invoker / owner): TEXT_RANGE_PERSONAL.
-- 2. The follower Gobber 39205 (LI-C2's resummoned follower) gets the banker flag and the mine Gobber's menu 11248 with
--    its "Gobber, I need to look in my pack." option (64). Sourced: comment 25122 2010-12-09 [+4] ("the blobby character
--    that gives you access to the bank", not limited to before he is freed). Ours: carrying it over to the follower.
-- 3. A Kaja'Cola Zero-One on a Goblin Survivor or Kezan Citizen already freed (Intimidated 73617 gone, despawning in 6 s)
--    was used up for nothing: the cola now needs a still Intimidated survivor / citizen (else-groups 0 / 1 of 62). Ours.
UPDATE `creature_text` SET `TextRange` = 5 WHERE `CreatureID` = 39199 AND `GroupID` IN (0, 1, 2, 3);
UPDATE `creature_template` SET `npcflag` = `npcflag` | 1 | 131072, `gossip_menu_id` = 11248 WHERE `entry` = 39205;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceEntry` = 73583 AND `ElseGroup` IN (0, 1) AND `ConditionTypeOrReference` = 1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,73583,0,0,1,1,73617,0,0,0,0,0,'','Kaja''Cola Zero-One - Goblin Survivor still Intimidated'),
(17,0,73583,0,1,1,1,73617,0,0,0,0,0,'','Kaja''Cola Zero-One - Kezan Citizen still Intimidated');

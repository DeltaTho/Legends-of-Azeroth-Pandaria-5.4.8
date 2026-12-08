-- Stranglethorn Vale (Cape), Bloodsail arc I small data: map areas on the right objective, Charts / Orders respawn, a stray vehicle
-- spawn, Yancey's greeting for players not on the chain (internal notes F1.md F1-30c, F1-12c, F1-12b, F1-30d,
-- F1-24c; tdb-diff section 6; plan S2).
-- Sourced: TDB 12.1.0 quest_poi: 26630 Bossy's area (-14410,402) is the Cow Head, Narkk's (-14335,426) the Oversized Pirate Hat; 26612's
-- second Elder Magus blob is objective 1 and (-14678,501) the Bloodsail Charts. Ours: (-14681,500) the Bloodsail Orders (retail has
-- no Orders blob). Charts 2086 / Orders 2087 respawn 2 s (both TDBs; mop 300 s held every next player for 5 minutes).
-- Seahorn's Head Vehicle 43507 guid 317158: invisible models, random movement, spawned by neither TDB, used by nothing (the kick scene
-- summons its own head 43506).
-- Yancey Grillsen: "Yarr, and what be ye? A bilge-lickin' <race>..." (npc_text 16434, both TDBs list it in menu 11740; 2010-12-25 [+22])
-- for players who have not done Details of the Attack, "Yarr." (16435) after it. Ours: the switch at 26612 rewarded (the step that sends
-- players on to the Bloodsail chain at Yancey).

UPDATE `quest_poi` SET `ObjectiveIndex`=2, `QuestObjectiveId`=266328 WHERE `QuestID`=26630 AND `Idx1`=2;
UPDATE `quest_poi` SET `ObjectiveIndex`=1, `QuestObjectiveId`=266327 WHERE `QuestID`=26630 AND `Idx1`=3;
UPDATE `quest_poi` SET `ObjectiveIndex`=1, `QuestObjectiveId`=267517 WHERE `QuestID`=26612 AND `Idx1`=3;
UPDATE `quest_poi` SET `ObjectiveIndex`=2, `QuestObjectiveId`=267518 WHERE `QuestID`=26612 AND `Idx1`=4;
UPDATE `quest_poi` SET `ObjectiveIndex`=3, `QuestObjectiveId`=267519 WHERE `QuestID`=26612 AND `Idx1`=5;

UPDATE `gameobject` SET `spawntimesecs`=2 WHERE `id` IN (2086,2087);
-- Review round 1 (M4): the charts 160034 stood ~52 yd from their map area (-14678,501); both TDBs keep charts and orders side by side
-- there. Moved to TDB 200762's spot, beside the orders 160035.
UPDATE `gameobject` SET `position_x`=-14686.3, `position_y`=488.541, `position_z`=4.28859, `orientation`=5.61996, `rotation0`=0, `rotation1`=0, `rotation2`=0.325568, `rotation3`=-0.945518 WHERE `guid`=160034 AND `id`=2086;

DELETE FROM `creature_addon` WHERE `guid`=317158;
DELETE FROM `creature` WHERE `guid`=317158 AND `id`=43507;

DELETE FROM `gossip_menu` WHERE `MenuID`=11740 AND `TextID`=16434;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`,`VerifiedBuild`) VALUES (11740,16434,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=14 AND `SourceGroup`=11740 AND `SourceEntry` IN (16434,16435);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,11740,16434,0,0,8,0,26612,0,0,1,0,0,'','Yancey Grillsen - bilge-lickin'' text before Details of the Attack is done'),
(14,11740,16435,0,0,8,0,26612,0,0,0,0,0,'','Yancey Grillsen - Yarr. after Details of the Attack');

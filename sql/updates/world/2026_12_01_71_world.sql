-- Stonetalon Mountains (Horde), S2 fix round 1: 26028 Mr. D's Wild Ride.
-- 26028 is sharable: a party member accepting it far away cast Summon Mr. D anyway and got a robot at the fortress spot
-- (review W2). Call Large Daddy 78256 (cast by the player on accept and through Clarissa's option) now needs Clarissa 40907
-- within 50 yd; elsewhere the accept gives no robot and her "Let me in" option is the way in. Ours: the 50 yd.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=78256;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,78256,0,0,29,0,40907,50,0,0,0,0,'','Call Large Daddy - only beside Clarissa (a shared 26028 accepted elsewhere summons nothing)');
-- Clarissa the companion 41984 ended 25984 Promontory Point (Vashj'ir): a stray row; Erunak Stonespeaker 41636 still ends it.
DELETE FROM `creature_questender` WHERE `id`=41984 AND `quest`=25984;
-- Map areas: the area at (1045-1156, -227..19) is the Gnome Engineers' (index 1, 267205) in TDB 12.1.0, not the Pounders'
-- (dossier B lead, tdb-diff section 6; areas matched by their points).
UPDATE `quest_poi` SET `ObjectiveIndex`=1, `QuestObjectiveId`=267205 WHERE `QuestID`=26028 AND `Idx1`=2;

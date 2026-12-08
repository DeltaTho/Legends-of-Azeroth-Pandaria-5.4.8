-- Kezan: quest map areas on the right objective (dossier KB, KB-10; dossier KA, F-20).
--
-- 14109 / 14110 The New You: the area at Gappy Silvertooth (-8143,1659) is tied to the Hip New Outfit, Szabo's (-8231,1620) to
-- the Cool Shades and Missa Spekkies' (-8143,1584) to the Shiny Bling. 14125 447: the area at the Gasbot Control Panel
-- (-8420,1325) is tied to the first sabotage objective instead of the Gasbot.
-- 14075 Trouble in the Mines: besides the hand-in area at Foreman Dampwick (HQ) and the three mines, a second hand-in area on
-- the yacht (-7853,1837; Idx1 1) and copies of both hand-in areas with ObjectiveIndex 32 (Idx1 5, 6).
-- Sourced: TDB 12.1.0 quest_poi (Bling = objective 0 at Gappy, Outfit 1 at Szabo, Shades 2 at Missa; 14125 panel area =
-- objective 3, the Gasbot); TDB 4.4.2 quest_poi 14075: one hand-in area (HQ) and the three mine areas only. 12.1.0 carries the
-- yacht area and the index-32 copies behind retail PlayerCondition ids (337606 / 448415), which this client and core do not
-- have, so 4.4.2's set is used. Whether the 5.4.8 client draws an ObjectiveIndex 32 area is not known; removing the copies is
-- right either way (they duplicate the two -1 areas).
UPDATE `quest_poi` SET `ObjectiveIndex`=0, `QuestObjectiveId`=264824 WHERE `QuestID`=14109 AND `Idx1`=1;
UPDATE `quest_poi` SET `ObjectiveIndex`=1, `QuestObjectiveId`=264825 WHERE `QuestID`=14109 AND `Idx1`=2;
UPDATE `quest_poi` SET `ObjectiveIndex`=2, `QuestObjectiveId`=264826 WHERE `QuestID`=14109 AND `Idx1`=3;
UPDATE `quest_poi` SET `ObjectiveIndex`=0, `QuestObjectiveId`=264967 WHERE `QuestID`=14110 AND `Idx1`=1;
UPDATE `quest_poi` SET `ObjectiveIndex`=1, `QuestObjectiveId`=264968 WHERE `QuestID`=14110 AND `Idx1`=2;
UPDATE `quest_poi` SET `ObjectiveIndex`=2, `QuestObjectiveId`=264969 WHERE `QuestID`=14110 AND `Idx1`=3;
UPDATE `quest_poi` SET `ObjectiveIndex`=3, `QuestObjectiveId`=266734 WHERE `QuestID`=14125 AND `Idx1`=4;
DELETE FROM `quest_poi` WHERE `QuestID`=14075 AND `Idx1` IN (1,5,6);
DELETE FROM `quest_poi_points` WHERE `QuestID`=14075 AND `Idx1` IN (1,5,6);

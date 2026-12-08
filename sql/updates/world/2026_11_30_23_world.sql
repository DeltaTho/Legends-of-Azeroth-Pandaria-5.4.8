-- Ashenvale (Horde) S3: Wet Work 13865 map areas and idle lumber camp spawns (dossier C 13865 / 13815). Sourced: TDB 12.1.0
-- quest_poi pairing (checked against the protectors' spawns) and both TDBs' MovementType 0.
-- Wet Work 13865 map areas: each objective's area sits on the wrong protector (tdb-diff 6); pair them as TDB 12.1.0
UPDATE `quest_poi` SET `ObjectiveIndex`=0,`QuestObjectiveId`=264476 WHERE `QuestID`=13865 AND `Idx1`=1;
UPDATE `quest_poi` SET `ObjectiveIndex`=1,`QuestObjectiveId`=264477 WHERE `QuestID`=13865 AND `Idx1`=2;
UPDATE `quest_poi` SET `ObjectiveIndex`=2,`QuestObjectiveId`=264478 WHERE `QuestID`=13865 AND `Idx1`=3;
UPDATE `quest_poi` SET `ObjectiveIndex`=3,`QuestObjectiveId`=264479 WHERE `QuestID`=13865 AND `Idx1`=4;
-- protectors stand by their pavilions / benches (comment 2011-09-07 [+6]; both TDBs mt 0)
UPDATE `creature` SET `MovementType`=0,`wander_distance`=0 WHERE `guid` IN (237989,237986) AND `id` IN (34204,34294);
-- Ashenvale Oak Bunny 34138 idle as both TDBs (invisible model 19595 on every spawn; cosmetic)
UPDATE `creature` SET `MovementType`=0,`wander_distance`=0 WHERE `id`=34138;

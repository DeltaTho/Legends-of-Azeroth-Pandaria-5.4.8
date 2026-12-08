-- Kezan: Necessary Roughness (24502) map areas on the right objectives (coverage audit 1.3; dossier KA 24502 Leads; tdb-diff s6).
--
-- Mop: the area at the parked shredder (-8253,1485) is tied to objective 1 (8 Steamwheedle Sharks) and the shark field
-- (-8290..-8267, 1475..1493) to objective 0 (Bilgewater Buccaneer, i.e. get into the shredder).
-- Sourced: TDB 4.4.2 and 12.1.0 quest_poi 24502: objective 0 (266618, 48271) at the shredder, objective 1 (266619, 37114) on
-- the field; same points as mop.
UPDATE `quest_poi` SET `ObjectiveIndex`=0, `QuestObjectiveId`=266618 WHERE `QuestID`=24502 AND `Idx1`=1;
UPDATE `quest_poi` SET `ObjectiveIndex`=1, `QuestObjectiveId`=266619 WHERE `QuestID`=24502 AND `Idx1`=2;

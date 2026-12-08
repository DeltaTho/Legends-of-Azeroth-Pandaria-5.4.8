-- Ashenvale, Hellscream's Watch hub, cosmetic fixes as both TDBs:
-- Small Hands, Short Fuse (13944): the invisible Broken-down Wagon Bunny 34424 wandered 3 yd off its wagon; both TDBs idle.
-- Stalemate (13962): Keeper Ordanus 4273 idle on his platform (both TDBs MovementType 0); Thagg 34518 on the sniffed spot
-- behind the Raynewood tower (both TDBs agree; mop was 22 yd off).
-- Building Your Own Coffin (13983): the small map area at (2265,-593) is drawn round the three Locking Bolt 195135 spawns
-- there (TDB 12.1.0 index 2 / objective 267100) but was labelled Bronze Cog (index 0 / 267098).
UPDATE `creature` SET `MovementType`=0, `wander_distance`=0 WHERE `guid`=241035 AND `id`=34424;
UPDATE `creature` SET `MovementType`=0, `wander_distance`=0 WHERE `guid`=239453 AND `id`=4273;
UPDATE `creature` SET `position_x`=2627.06, `position_y`=-1759.89, `position_z`=180.574, `orientation`=2.11628 WHERE `guid`=239363 AND `id`=34518;
UPDATE `quest_poi` SET `ObjectiveIndex`=2, `QuestObjectiveId`=267100 WHERE `QuestID`=13983 AND `Idx1`=3;

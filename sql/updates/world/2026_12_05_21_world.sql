-- Stranglethorn Vale (Cape), side-quest supply: the Holy Spring, Akiris Reeds, gems, Naga Icons, the Plush Pelts map area
-- (internal notes E2.md F11, F12, F14, F15, F16; gate SP-3; plan S2).
-- Sourced: the Holy Spring (one object, count 1) gives the quest's water every time (both TDBs 100 %; mop 36 % / 63 %, so a third to
-- two thirds of the openings were empty); gems 204398 / 204399 and Naga Icons 204336 respawn 120 s (both TDBs; mop 300 s); the map
-- area near the camp is the panther objective (retail objective index 1, TDB quest_poi).
-- Less grindy (not certain): Akiris Reed 4029 from Naga Explorer 1907 at 80 % (both TDBs; mop 30 %).
-- Not done (SP-3): the second Bloodsail Ruby (TDB 201106) - retail's twin gems vanish together (2011-03-02 [+5]) and this core cannot
-- link them, so a second ruby would only be another leftover. The Naga Icon layout is left (E2 X6).

UPDATE `gameobject_loot_template` SET `ChanceOrQuestChance`=-100 WHERE `entry`=759 AND `item` IN (58811,60386);
UPDATE `creature_loot_template` SET `ChanceOrQuestChance`=-80 WHERE `entry`=1907 AND `item`=4029;
UPDATE `gameobject` SET `spawntimesecs`=120 WHERE `id` IN (204398,204399,204336);
UPDATE `quest_poi` SET `ObjectiveIndex`=1, `QuestObjectiveId`=267250 WHERE `QuestID`=26818 AND `Idx1`=3;

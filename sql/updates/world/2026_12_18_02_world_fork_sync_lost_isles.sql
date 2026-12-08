-- Merge of the fork's playerbot branch (bc7c4bcd4): where one of its world updates changes rows that a later local
-- update had already settled, the local state stays. On a database that has the local updates the fork's files run
-- last, so this file puts the local state back. Idempotent. Lost Isles; 9 is needed on a fresh install too.

-- 7. Lost Isles, Light at the End of the Tunnel (25125). Fork 2026_11_29_00 makes it wait for both 25122 and 25123; the
--    Lost Isles research (dossier L5) keeps it after either, as on retail.
UPDATE `quest_template_addon` SET `ExclusiveGroup`=0 WHERE `ID` IN (25122,25123);

-- 8. Lost Isles, Release the Valves (25204). Fork 2026_11_30_00 groups 25200 and 25201, which also makes 25203 wait for
--    25201; 2026_12_12_68 gates 25204 with a condition on the quest itself instead.
UPDATE `quest_template_addon` SET `ExclusiveGroup`=0 WHERE `ID` IN (25200,25201);
UPDATE `quest_template_addon` SET `NextQuestID`=0 WHERE `ID`=25201;

-- 9. Lost Isles phase masks. Fork 2026_12_03_04 moves the phase-1 spawns into quest-stage phases, the job 2026_12_12_02
--    did. Where the two differ, ours: the Biggest Egg and Blastshadow's Soulstones stay hidden, and 71 creatures keep the
--    wider masks (on a fresh install the fork's file runs first and 2026_12_12_02 then skips the rows it touched).
UPDATE `gameobject` SET `phaseMask`=1 WHERE `id`=202104 AND `guid` IN (169095);
UPDATE `gameobject` SET `phaseMask`=1 WHERE `id`=202574 AND `guid` IN (217155,217156);
UPDATE `creature` SET `phaseMask`=31744 WHERE `id`=13321 AND `guid` IN (235301,235364,235365);
UPDATE `creature` SET `phaseMask`=8192 WHERE `id`=38745 AND `guid` IN (232726);
UPDATE `creature` SET `phaseMask`=130048 WHERE `id`=40064 AND `guid` IN (234601,235317,235346);
UPDATE `creature` SET `phaseMask`=15360 WHERE `id`=40064 AND `guid` IN (232759,232938,232980,233014,233999,234543,234576,234627,234652,234681,233072,234690,234785,234008,234660,234001,234005,234074,234568,234595,234628,232925,232943,232971,232983,233038,233049,234590,234786,233121);
UPDATE `creature` SET `phaseMask`=3072 WHERE `id`=40064 AND `guid` IN (232994,233063);
UPDATE `creature` SET `phaseMask`=31744 WHERE `id`=40064 AND `guid` IN (232934,233041,233034,232939,233039,233036,233261,233270,233299,235294,233052,233071,233202,232922,233177,232965,233077);
UPDATE `creature` SET `phaseMask`=64512 WHERE `id`=40064 AND `guid` IN (235358,235378,235356,234645,234659,235287,234563);
UPDATE `creature` SET `phaseMask`=7168 WHERE `id`=40064 AND `guid` IN (232933,232963,232949,232887,233023,232979,233011,233257);

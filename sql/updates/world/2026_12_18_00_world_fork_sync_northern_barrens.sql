-- Merge of the fork's playerbot branch (bc7c4bcd4): where one of its world updates changes rows that a later local
-- update had already settled, the local state stays. On a database that has the local updates the fork's files run
-- last, so this file puts the local state back. Idempotent. Northern Barrens; 3, 5 and 6 are needed on a fresh install too.

-- 1. Northern Barrens, Echeyakee (881). Fork 2026_11_22_01 moves the summon point of event 2980 to the lair it expects;
--    2026_11_29_05 moved the lair (gameobject 3144400) and the summon point with it.
UPDATE `event_scripts` SET `x`=140,`y`=-2540,`z`=95.58,`o`=0.43 WHERE `id`=2980 AND `command`=10 AND `datalong`=3475;

-- 2. Northern Barrens, Love it or Limpet (14038). Fork 2026_11_22_03 summons the mine for 60 s; 2026_11_29_42 uses 9 s as
--    the backstop behind the mine's own countdown.
UPDATE `event_scripts` SET `datalong2`=9000 WHERE `id`=21873 AND `command`=10 AND `datalong`=34767;

-- 3. Northern Barrens, Nugget Slugs (29027). Fork 2026_11_22_04 adds seven Tool Buckets; 2026_11_29_12 already placed 26
--    at the Burning Blade farm (3145214-3145239).
DELETE FROM `gameobject` WHERE `guid` BETWEEN 4310001 AND 4310007 AND `id`=161752;

-- 5. Northern Barrens, Club Foote (14034). Fork 2026_11_23_00 adds a quest-taken condition to option 0 of menu 10556;
--    2026_11_29_41 already has the same test as a quest-state condition.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10556 AND `SourceEntry`=0 AND `ConditionTypeOrReference`=9 AND `ConditionValue1`=14034;

-- 6. Northern Barrens, The Baron's Demands (14046). Fork 2026_11_23_01, the same on menu 10567; ours: 2026_11_29_43.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=10567 AND `SourceEntry` IN (0,1) AND `ConditionTypeOrReference`=9 AND `ConditionValue1`=14046;

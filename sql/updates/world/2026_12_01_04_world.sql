-- Stonetalon Mountains (Horde), scope A: 26002 Alliance Attack Plans - Huntress Davinia comes back quickly
-- One spawn carries the 100 % quest drop; comment 2010-12-30 (reply [+1]): "her respawn time is ridiculously low, about 20-30 sec".
-- mop 300 s, both TDBs 120 s (the sniff default). The sourced, less grindy value: 30 s.
UPDATE `creature` SET `spawntimesecs`=30 WHERE `guid`=272101 AND `id`=41864;

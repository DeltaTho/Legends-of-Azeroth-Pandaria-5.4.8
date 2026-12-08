-- Lost Isles 14021 Miner Troubles: the Frightened Miner fights the monkeys (LI-C1, coverage list 4 #1, dossier L1 B2 ii).
--
-- Sourced: quest text ("Keep the monkeys off him", he helps you when the monkeys attack), comment 2011-02-11 [+5]; TDB 12.1.0
-- creature_template 35813 faction 775 (mop 35). 775: friendly to the Horde, hostile to the Smart Mining Monkeys 35812
-- (faction 14 attacks it; hostile.py). The fighting itself is C++ (npc_mineur_gob keeps the escort AI's combat handling).
-- 35813 is only the quest summon (no static spawn).
UPDATE `creature_template` SET `faction`=775 WHERE `entry`=35813;

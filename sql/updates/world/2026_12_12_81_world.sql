-- Lost Isles 14021 Miner Troubles: the ore cart leaves with its miner (LI-C1, dossier L1 B2 iv).
--
-- Ours: the Miner Troubles Ore Cart 35814 (a manual-despawn summon of the player, no AI before) gets a script that follows
-- its Frightened Miner 35813 and despawns as soon as he is gone (escort far-check, end of path, new miner from Dampwick's
-- gossip, abandon). The summon itself and Dampwick's "Er, Dampwick, I need another miner...." option are LI-Q1's gossip rows
-- (menu 10677 option 0 -> 10712, L1 draft F6a) and the C++ in zone_lost_isles.cpp.
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_loi_miner_ore_cart' WHERE `entry`=35814;

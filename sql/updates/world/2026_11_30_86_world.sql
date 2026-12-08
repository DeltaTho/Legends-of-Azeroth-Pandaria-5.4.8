-- Ashenvale fix round 1 (S5, item 5): 13884 Put Out The Fire - the Freezing Surger's lifecycle (npc_put_out_the_fire_freezing_surger
-- in zone_ashenvale_vehicles.cpp replaces its SmartAI). Sourced: the 65178 tooltip "You must stay within the bounds of Thunder
-- Peak or you will lose your freezing surger"; reply 2010-07-09 "the ragers must attack you before the surger will fight". It
-- was aggressive (pulled elites on its own), stayed after abandon and outside Thunder Peak, and Arctanus' On Rewarded row
-- despawned the surger closest to him (target 19), maybe another player's. Now: defensive, helps its owner, goes when he leaves
-- area 4690, dies, or no longer has 13884 in his log (which also covers the hand-in, so Arctanus' row goes). Its spells as
-- before (Frostbolt 65172 since 2026_11_30_41, Chains of Ice 65173).
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_put_out_the_fire_freezing_surger' WHERE `entry`=34317;
DELETE FROM `smart_scripts` WHERE `entryorguid`=34317 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=34292 AND `source_type`=0 AND `id`=1;

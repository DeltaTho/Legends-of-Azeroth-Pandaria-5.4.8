-- DB/Stranglethorn Vale: The Gurubashi Arena challenger matched to the player (plan S9: G EB1, G10; Zone: stranglethorn-vale)
--
-- Sourced: Gurubashi Challenge: Free-For-All Arena Combat 26451 and the daily 26452 - the flag brings a challenger "of same level",
--   random class, race and old gear, ~75K health at 85, and its death credits the flag's owner whoever kills it (G.md M3, EB1).
-- Ours: the class kits, the end conditions and the rest listed at npc_gurubashi_arena_challenger (zone_gurubashi_arena.cpp).
-- Supersedes G-A (the SmartAI death credit): 43110 runs the C++ challenger and has no smart_scripts (G10: one AI on 43110).
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_gurubashi_arena_challenger' WHERE `entry`=43110;
DELETE FROM `smart_scripts` WHERE `entryorguid`=43110 AND `source_type`=0;

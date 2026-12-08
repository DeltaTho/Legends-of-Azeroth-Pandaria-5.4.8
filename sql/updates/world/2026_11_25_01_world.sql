-- The Scarlet Monastery (26982): retired. Sourced: Wowhead MoP Classic marks it obsolete ("This quest was marked obsolete by Blizzard and cannot be obtained or completed"); warcraft.wiki.gg "The Scarlet Monastery (quest)": Classic only from patch 5.0.4, "Patch 5.0.4: Removed".
-- Its ender Joseph the Awakened 44728 stands in the old Scarlet Monastery map 189, which the 5.4.8 Graveyard entrance no longer leads to. Same as 2026_11_08_21 for the Horde's 26986.
-- Captain Nials 2700 no longer offers it. Ours: Joseph stays its ender, so a character who already holds it keeps an ender.
DELETE FROM `creature_queststarter` WHERE `id` = 2700 AND `quest` = 26982;

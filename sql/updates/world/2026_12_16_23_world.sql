-- Azshara, Hand-me-downs (14469): pets and guardians set the land mines off too. Needs the worldserver that has
-- go_azshara_land_mine (zone_azshara_c1.cpp); without it the mines still work for players, as before.
-- The core's search for an environmental trap takes players only (GameObject::Update, "affect only players"), so a pet
-- that ran ahead never tripped a mine. Sourced: Wowhead 14469 2010-11-25 [+17] (voidwalker as minesweeper) and replies
-- [+8] (a cat bouncing "from one mine to another like a pinball") / [+3], 2013-01-19 [+8], 2013-05-09 [+1].
-- The template keeps its radius (data2 5): the core still handles players, the script adds what they control.
UPDATE `gameobject_template` SET `ScriptName` = 'go_azshara_land_mine' WHERE `entry` = 195360;

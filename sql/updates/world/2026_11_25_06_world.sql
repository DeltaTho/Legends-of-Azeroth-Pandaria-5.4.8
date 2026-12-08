-- Sniffed PvP flag on the Refuge Pointe NPCs and the Alliance quest NPCs of Arathi Highlands (Quae, Kinelory, Skuerto, Apprentice Kryten).
-- Sourced: TDB 4.4.2 and 12.1.0 creature_template_addon, PvPFlags 1 on all of these templates (17 on the League of Arathor Elite 15130); mop 0.
-- Ours: six spawns (Commander Amaren 217297, Androd Fadran 217148, four Refuge Pointe Defenders) have their own creature_addon row,
-- which replaces the template addon in this core, so they get the template's flag too. Same as 2026_11_08_24 for Hammerfall.
UPDATE `creature_template_addon` SET `PvPFlags` = 1 WHERE `entry` IN (1471,2608,2700,2712,2713,2789,2808,2810,2812,2814,2816,2835,10696,14983,14984,15124,15127,30231,41983,44123);
UPDATE `creature_template_addon` SET `PvPFlags` = 17 WHERE `entry` = 15130;
UPDATE `creature_addon` SET `PvPFlags` = 1 WHERE `guid` IN (217297,217148,217302,217308,217311,217327);

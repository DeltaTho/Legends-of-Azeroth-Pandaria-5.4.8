-- Night Elf Mohawk (game event 73, a Wrath-era one-off, "always on": occurrence = length = 60) shows a Night Elf camp in Mulgore at
-- (-2950,205,72) all year: Night Elf Mohawk 31111 (92320), Mighty Frostsaber 36778 (83021), a stool 182077 (891) and a tent
-- 201388 (9566), faction 35. Neither TDB 1210 nor 442 spawns any of them in Mulgore (both carry only the templates and no spawn
-- of 31111 / 36778 / 182077 / 201388 anywhere in the sniffed Cataclysm-era data), and no Wowhead MoP page of them was gathered,
-- so nothing sources the camp in the 4.x/5.x world. Removed from Mulgore only (the same event's copies in other zones are not
-- ours). Rechecked: no addon, formation, pool, linked respawn or SmartAI row ties to them; gameobject_swap rows stay (unused).
DELETE FROM `game_event_creature` WHERE `eventEntry`=73 AND `guid` IN (83021,92320);
DELETE FROM `creature` WHERE `guid` IN (83021,92320) AND `id` IN (31111,36778);
DELETE FROM `game_event_gameobject` WHERE `eventEntry`=73 AND `guid` IN (891,9566);
DELETE FROM `gameobject` WHERE `guid` IN (891,9566) AND `id` IN (182077,201388);

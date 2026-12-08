-- Lost Isles: no idle copies of the rescued Goblin Survivor round the bay (dossier L1 F4, 14001 / 14474 Goblin Escape Pods).
--
-- 34748 is the survivor each escape pod summons (GO 195188 SAI -> 66137); he says a line, swims ashore and despawns. 18 static
-- copies (guids 372125-372142, mask 6, IMMUNE, idle) stood about the bay and the slopes for good. Neither TDB spawns 34748; the
-- beach crowd Sassy points at is 36179 (left alone). No addon, formation, pool, game event, linked respawn or SAI row names them.
DELETE FROM `creature` WHERE `guid` BETWEEN 372125 AND 372142 AND `id` = 34748;

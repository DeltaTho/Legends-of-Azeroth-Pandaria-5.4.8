-- Kezan phasing review round 1: worms in the mine during the heist, supermodels in the last chapter.
--
-- W2: both TDBs (12.1, 4.4.2) keep Tunneling Worms 34865 in the mine (area 4766) in 383 (x7) and 384 (x3) beside the 378
-- ones; the comment "phase out after the pirates attack" (Wowhead 2011-12-15) applies to the town worms. The worms standing on
-- the TDB 383/384 spots keep mask 7 and gain the later chapters: 383 spots -> 7|32 = 39 (230581 230582 230626 230627 230658
-- = TDB 252854 252863 252868 252866 252865; path worms 229213 229214 stand on 252856 / 252870); 384 spots -> 7|64|128 = 199
-- (230628 230657 = TDB 253322 253323; 228923 is the nearest to 253327, 7 yd off = ours). All other worms stay at 7.
-- M5: both TDBs have Goblin Supermodels 37054-37057 in 378 and 383 only; the second copy (240 = 382-384) -> 48 (382-383;
-- 382 kept as ours, the villa photo-shoot chapter is unsniffed there).
UPDATE `creature` SET `phaseMask`=39  WHERE `id`=34865 AND `guid` IN (230581,230582,230626,230627,230658,229213,229214) AND `phaseMask`=7;
UPDATE `creature` SET `phaseMask`=199 WHERE `id`=34865 AND `guid` IN (230628,230657,228923) AND `phaseMask`=7;
UPDATE `creature` SET `phaseMask`=48 WHERE `id` IN (37054,37055,37056,37057) AND `map`=648 AND `phaseMask`=240;

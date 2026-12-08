-- Stranglethorn Vale: event spawns only during their events (H-E).
--
-- - Chillwind Lieutenant 26204 (guid 373403, level 43, hostile, beside the Midsummer Ice Stones in area 301): the kill target of
--   the Midsummer quest Striking Back 11948 ("Kill Chillwind Lieutenant", Earthen Ring Elder 26221, event 1), live in mop_world and
--   in both TDBs. Both TDBs summon him from Ice Stone 188143 (gossip 9264, shown with 11948 in the log; actionlist 18814300, 2 min)
--   and have no static spawn; mop has the static instead, standing hostile all year. The dossier read him as a retired Ahune
--   pre-event actor and parked him in a disabled game_event 123: overturned (that would leave 11948 with nothing to kill). He is
--   linked to Midsummer (event 1) instead, so the quest works as today during the festival and the mob is gone the rest of the
--   year. Porting the Ice Stone summon is holiday work (out of scope). game_event 123 stays unused.
-- - Midsummer helpers that stand outside the event all year: Alliance bonfire bunnies 26258 (352778, 352816) and the four Ribbon
--   Pole Debug Targets 17066: linked to event 1 like their Horde / festival counterparts.
-- - Booty Bay Elite 15088 x2 (level 71) on the fishing-contest stage all year: "appears only during the Stranglethorn fishing
--   contest on Sunday afternoons ... If killed, they do not respawn until the following week" (2011-11-27 [+6]; 2007 replies
--   [+30]): linked to event 15 (Stranglethorn Fishing Extravaganza), respawn 86400 s (dead for the rest of the 2-hour contest; a day
--   is short of next week's spawn).
DELETE FROM `game_event_creature` WHERE `guid` IN (373403,352778,352816,370209,370289,370293,370302,315468,315469);
INSERT INTO `game_event_creature` (`eventEntry`,`guid`) VALUES
(1,373403),
(1,352778),(1,352816),(1,370209),(1,370289),(1,370293),(1,370302),
(15,315468),(15,315469);
UPDATE `creature` SET `spawntimesecs`=86400, `spawntimesecs_max`=0 WHERE `guid` IN (315468,315469) AND `id`=15088;

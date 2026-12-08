-- The Lost Isles: three spawn-level rows where both TDBs differ from mop. Coverage audit list 3.
-- Scout Brax 39067: npcflag GOSSIP in TDB 12.1.0 and 4.4.2, 0 in mop (he could not be clicked). Neither TDB gives him a menu,
--   so he answers with the default greeting. Template; his spawns are all on the Lost Isles.
-- Geargrinder Gizmo 36600: the "missing sit aura 91298" of tdb-diff is a template-level comparison. In both TDBs only the
--   crash-site spawn sits (addon 68327 91298), and mop's crash-site Gizmo 375711 already has both: nothing to change there.
--   What does differ (L1 hand-off H3): the phase-179 Gizmo 232237 at Wild Overlook and the phase-185 Gizmo 375896 have no
--   addon of their own and take the template's emote 234 (working); TDB gives each its own addon with 68327 and no emote.
-- Spirit Healer 6491 aura 9036 Ghost (TDB template addon "9036 10848", mop "10848"): NOT changed here. The template serves
--   409 spawns in every zone of the game and mop's own Spirit Healer 39660 lacks it too: a world-wide row, not a Lost Isles
--   one (lead for internal notes _core-issues.md).
-- Sourced: both TDBs. Idempotent: absolute UPDATE; DELETE + INSERT.

UPDATE `creature_template` SET `npcflag` = `npcflag` | 1 WHERE `entry` = 39067;
DELETE FROM `creature_addon` WHERE `guid` IN (232237, 375896);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`StandState`,`AnimTier`,`VisFlags`,`SheathState`,`PvPFlags`,`emote`,`auras`) VALUES
  (232237,0,0,0,0,0,1,0,0,'68327'), -- TDB 1210 391455
  (375896,0,0,0,0,0,0,0,0,'68327'); -- TDB 1210 395085

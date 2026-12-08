-- Azshara, Xylem's Asylum (14299) and the Azuregos chain: where "Xylem's Retreat" leads, and the way back.
--
-- 69953 "Tower Portal" (TELEPORT_UNITS, TARGET_DEST_DB) is cast by both Xylem's Retreat portals 201606: guid 183686 in
-- the portal stack at the summit of the Arcane Pinnacle and guid 183688 at the foot of Bear's Head ("27.1 40.9",
-- Wowhead 14299 2012-12-22 reply). It had no spell_target_position row in mop_world or either TDB, and Spell.cpp then
-- uses the target itself as the destination: the portal moved the player onto his own spot.
--
-- Destination. Sourced, not sniffed:
--   * 201604 "Bear's Head Portal" (guid 170679, 3778.55 -4611.37 227.25) is a type-5 object with display 1167, the
--     display of every "Portal Hub" (the summit 196463, the three trial platforms 196406 / 196409 / 196410) and of
--     207425 "Bear's Head Portal" under the foot portal. It is the only one of the six with no portal on it, and
--     Xylem's apprentice Nyrill 36374 stands 7 yd from it; Coral Moongale 36373 stands on the way from it to the tower.
--   * 14299's objective: "Take the portal to Archmage Xylem's tower and seek out Joanna inside"; 14390 2010-11-30
--     "Take the portal to the tower. Enter the tower and behind Joanna take the portal".
--   * 14299 2012-12-22 [+3]: "If you fall off when you're transported, there is a portal at the base of the mountain
--     toward the east that will take you up to the top" - the arrival is on the plateau's edge, the foot portal is east
--     of this hub, and both portals cast the same spell.
--   So the arrival is at the Bear's Head hub on the plateau (z 227); Joanna's tower is a 300 yd walk over the plateau
--   (terrain checked walkable, slopes under 35 degrees). OURS: the exact point (3 yd from the hub, facing the path) and
--   the choice of this hub over a point inside the tower. If the play test shows the walk is wrong, the alternative
--   is in front of Joanna: (69953,0,1,3983.40,-4778.40,270.40,4.97).
DELETE FROM `spell_target_position` WHERE `id` = 69953 AND `effIndex` = 0;
INSERT INTO `spell_target_position` (`id`,`effIndex`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(69953,0,1,3781.4,-4612.3,227.3,5.94);

-- The way back. Sourced: 14391 2010-12-02 [+17] "Just take the portal to his retreat, then the portal to the Arcane
-- Pinnacle" - the retreat's arrival point has a portal to the summit. INFERRED: which object it is. 195681 "Waning
-- Sanity" is the only object that casts 66827 "Arcane Portal" (back to the summit; its destination row is section
-- B2's, 2026_12_15_25), it has the same display 9383 as Xylem's Retreat, and it stands on the hub object of the fire
-- and shadow platforms 0.4 yd above it; the Bear's Head hub is the one hub left without a portal. No DB has this
-- spawn (neither TDB has the 201606 spawns either). Position and rotation are the hub's.
DELETE FROM `gameobject` WHERE `guid` = 4102600;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`position_x`,`position_y`,`position_z`,`orientation`,
  `rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(4102600,195681,1,16,1224,1,1,3778.55,-4611.37,227.7,-0.794123,0,0,-0.38671,0.922201,300,255,1);

-- Who sees it. OURS: the same players as the two Xylem's Retreat portals - invisibility type 5, detected by 93380 "See
-- Tower Portal", which 2026_12_15_45 gives in Bear's Head while Xylem's Asylum 14299 is in the log, complete or
-- rewarded (until that file is applied nobody sees this portal). Left open, it took anyone who reached the plateau
-- (a flyer, an Alliance player, a player without the quests) to the summit past the climb of Watch Your Step. The
-- Waning Sanity portals of the fire and shadow platforms are other spawns of the entry and stay open to everybody.
DELETE FROM `gameobject_addon` WHERE `guid` = 4102600;
INSERT INTO `gameobject_addon` (`guid`,`invisibilityType`,`invisibilityValue`) VALUES
(4102600,5,1);

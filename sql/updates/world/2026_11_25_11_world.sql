-- Stromgarde: a Witherbark Berserker (161129) and a Boulderfist Mauler (161185) stood 0.24 yd apart at (-1685.8, -1742.2).
-- Sourced: TDB 4.4.2 and 12.1.0 have neither entry within 15 yd of that spot, and 3 Witherbark Berserkers in Stromgarde where mop
-- had 4 (two of mop's on the TDB spots, 160897 16 yd from the third). The Berserker goes, leaving mop with the TDB's count; the
-- Mauler stays (mop's Maulers are another layout, 14 against the TDB's 10, not matched here).
DELETE FROM `creature` WHERE `guid` = 161129 AND `id` = 2558;
DELETE FROM `creature_addon` WHERE `guid` = 161129;
DELETE FROM `creature_formations` WHERE `memberGUID` = 161129 OR `leaderGUID` = 161129;
DELETE FROM `pool_creature` WHERE `guid` = 161129;
DELETE FROM `game_event_creature` WHERE `guid` = 161129;

-- The Lost Isles: static copies of named NPCs, summons and vehicle accessories that have no retail spawn. LI-P hand-offs
-- L4 G5, L6 F6, L1 H2, L2 (handoff-doubles) and three of our own findings. Every row has phaseMask 1 today, which no player
-- in zone 4720 ever has: nothing a player sees changes. They are deleted so that the mask file (2026_12_12_02) cannot be
-- "completed" later by phasing them in. Sourced: no spawn of the entry at the spot in TDB 12.1.0 / 4.4.2; the entry's retail
-- spawn in that phase already exists as another row (named below). Ours: deleting instead of leaving them hidden.
-- Idempotent: every DELETE names guid AND id.

-- L4 G5: Sassy Hardwrench 38928 beside the Flying Bomber (1163.6 1094.1): sniff copy of the bomber's seat accessory
-- (vehicle_template_accessory 38929 -> 38928; the live one rides bomber 371833, mask 16384, and takes 24958 / gives 25023).
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 38928 AND `guid` IN (375293));
DELETE FROM `waypoint_data` WHERE `id` IN (375293) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 38928 AND `guid` IN (375293);
-- L4 G5: Voodoo Illusion 40722 at Oomlot Village: copy of the summon of Yngwie's 75942.
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 40722 AND `guid` IN (371685));
DELETE FROM `waypoint_data` WHERE `id` IN (371685) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 40722 AND `guid` IN (371685);
-- L6 F6: Chip Endale 39363: the retail spawn is 372087 (2463.2 2132.1 = TDB 394604, mask 32768); these two stand 92-97 yd
-- from it (old oil-platform layout). LP's draft rule R2b would have shown three Chips in 184.
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 39363 AND `guid` IN (372088,372089));
DELETE FROM `waypoint_data` WHERE `id` IN (372088,372089) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 39363 AND `guid` IN (372088,372089);
-- L6 F6: Candy Cane 39426: the retail spawn is 372056 (2063.5 2591.8 = TDB 394764, mask 32768); 372057 is the pre-2011 dock spot
-- the Wowhead comments say she was moved away from (she evaded there), 372058 is 23 yd off.
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 39426 AND `guid` IN (372057,372058));
DELETE FROM `waypoint_data` WHERE `id` IN (372057,372058) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 39426 AND `guid` IN (372057,372058);
-- Ours (overturns LP rule R2 and the L6 dossier's "Bastia x3 in 184"): Bastia 39147, Kilag's wolf. TDB has one spawn per phase;
-- its 184 spawn 394720 (2310 2474) is mop 371962 (mask 32768, 11 yd). These three stand in a line 34-48 yd from it.
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 39147 AND `guid` IN (371963,371964,371965));
DELETE FROM `waypoint_data` WHERE `id` IN (371963,371964,371965) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 39147 AND `guid` IN (371963,371964,371965);
-- Ours (overturns LP rule R2b): Grimy Greasefingers 38510. TDB 184 = mop 371775, TDB 185 = mop 375894 (phased in by 2026_12_12_02);
-- these two are 132 and 344 yd from any retail spot and would have been a second and third Grimy in 184 and 185.
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 38510 AND `guid` IN (371776,371777));
DELETE FROM `waypoint_data` WHERE `id` IN (371776,371777) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 38510 AND `guid` IN (371776,371777);
-- L2 / handoff-doubles: Bastia 36578 at Wild Overlook: TDB 179 has one (897 2771); mop 232817 (5.7 yd) gets 1024 in 2026_12_12_02,
-- this second copy 6 yd beside it does not.
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 36578 AND `guid` IN (232144));
DELETE FROM `waypoint_data` WHERE `id` IN (232144) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 36578 AND `guid` IN (232144);
-- L1 H2: Pygmy Witchdoctor 35838 patrolling the Kaja'mite cavern: both TDBs have only the altar spawn (= mop 231202, mask 2);
-- LP rule R2 would have put this hostile patrol on the 14021 escort route in phase 170.
DELETE FROM `creature_addon` WHERE `guid` IN (SELECT `guid` FROM `creature` WHERE `id` = 35838 AND `guid` IN (231803));
DELETE FROM `waypoint_data` WHERE `id` IN (231803) AND `id` NOT IN (SELECT `path_id` FROM `creature_addon` WHERE `path_id` <> 0);
DELETE FROM `creature` WHERE `id` = 35838 AND `guid` IN (231803);

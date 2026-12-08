-- The Lost Isles (zone 4720): one phase state machine instead of two that disagree. LI-P / dossier LP 4.2.
-- The zone is phased twice: by the "Quest Phase 01-10" auras (spell_area, zone 4720; SPELL_AURA_PHASE, MiscValue = mask,
-- MiscValueB = retail PhaseId 170-172 / 179-185) and by phase_definitions 4720 (conditions source 25). A player's mask is the OR
-- of both (PhaseData::GetPhaseMaskForSpawn), so wherever the two switch at different moments two story layers show at once:
-- from the 14245 plunger to its hand-in (3072: the landing-site crowd inside the new town) and from the 25251 hand-in until
-- 25265 is taken (98304: both casts on Gallywix's platform). Three more steps (14245, 24958, 25184 in progress) had no
-- definition at all and were held by the aura alone.
-- Sourced: 71091 "Town-In-A-Box Plunger - Effect 2" force-casts 68750 Quest Phase 05 (SpellEffect.dbc) = the town phase starts
-- at the plunger; the ten masks are the auras' own MiscValues. Ours: the quest statuses of the rows (neither TDB has spell_area
-- or phase rows for the Lost Isles); the other switch points are kept as they were.
-- Idempotent: absolute UPDATEs keyed on the whole row, DELETE + INSERT for the conditions.

-- 1. 14245 It's a Town-In-A-Box: at "complete" (plunger used) phase 179 must end and 180 begin.
--    Before: 67854 held until 14245 rewarded (end status 11) while phase_definitions 5 already gave 2048 at complete -> mask 3072:
--    the pre-town crowd (36470 Dampwick, survivors 36417-36429, the plunger) stood inside the new town until the hand-in.
UPDATE `spell_area` SET `quest_end_status` = 9  WHERE `spell` = 67854 AND `area` = 4720 AND `quest_start` = 14326 AND `quest_end` = 14245;
UPDATE `spell_area` SET `quest_start_status` = 66 WHERE `spell` = 68750 AND `area` = 4720 AND `quest_start` = 14245 AND `quest_end` = 24868;

-- 2. phase_definitions 4720 mirror the auras exactly (same switch points), so that they can never add a second layer.
--    entry 4 (1024): 14326 complete, or rewarded until 14245 is complete/rewarded   (was: dropped while 14245 was in progress)
--    entry 7 (8192): 24929 rewarded until 24958 complete/rewarded                   (was: dropped while 24958 was in progress)
--    entry 8 (16384): 24958 complete, or rewarded until 25184 complete/rewarded     (was: dropped while 25184 was in progress)
--    entry 9 (32768): 25184 complete, or rewarded until 25251 rewarded              (was: until 25265 taken -> 98304 with aura 74025)
--    entry 10 (65536): 25251 rewarded                                               (was: 25265 complete/rewarded)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 25 AND `SourceGroup` = 4720 AND `SourceEntry` IN (4, 7, 8, 9, 10);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(25,4720,4,0,0, 8,0,14326,0,0,0,0,0,'','Lost Isles 1024 (phase 179): Meet Me Up Top rewarded'),
(25,4720,4,0,0, 8,0,14245,0,0,1,0,0,'','Lost Isles 1024 (phase 179): Town-In-A-Box not rewarded'),
(25,4720,4,0,0,28,0,14245,0,0,1,0,0,'','Lost Isles 1024 (phase 179): Town-In-A-Box not complete (plunger not used)'),
(25,4720,4,0,1,28,0,14326,0,0,0,0,0,'','Lost Isles 1024 (phase 179): Meet Me Up Top complete (= accepted)'),
(25,4720,7,0,0, 8,0,24929,0,0,0,0,0,'','Lost Isles 8192 (phase 182): Send a Message rewarded'),
(25,4720,7,0,0, 8,0,24958,0,0,1,0,0,'','Lost Isles 8192 (phase 182): Volcanoth! not rewarded'),
(25,4720,7,0,0,28,0,24958,0,0,1,0,0,'','Lost Isles 8192 (phase 182): Volcanoth! not complete'),
(25,4720,8,0,0, 8,0,24958,0,0,0,0,0,'','Lost Isles 16384 (phase 183): Volcanoth! rewarded'),
(25,4720,8,0,0, 8,0,25184,0,0,1,0,0,'','Lost Isles 16384 (phase 183): Wild Mine Cart Ride not rewarded'),
(25,4720,8,0,0,28,0,25184,0,0,1,0,0,'','Lost Isles 16384 (phase 183): Wild Mine Cart Ride not complete'),
(25,4720,8,0,1,28,0,24958,0,0,0,0,0,'','Lost Isles 16384 (phase 183): Volcanoth! complete'),
(25,4720,9,0,0, 8,0,25184,0,0,0,0,0,'','Lost Isles 32768 (phase 184): Wild Mine Cart Ride rewarded'),
(25,4720,9,0,0, 8,0,25251,0,0,1,0,0,'','Lost Isles 32768 (phase 184): Final Confrontation not rewarded'),
(25,4720,9,0,1,28,0,25184,0,0,0,0,0,'','Lost Isles 32768 (phase 184): Wild Mine Cart Ride complete'),
(25,4720,10,0,0,8,0,25251,0,0,0,0,0,'','Lost Isles 65536 (phase 185): Final Confrontation rewarded');
UPDATE `phase_definitions` SET `comment` = 'Lost Isles: phase 179 - 14326 taken until the 14245 plunger' WHERE `zoneId` = 4720 AND `entry` = 4;
UPDATE `phase_definitions` SET `comment` = 'Lost Isles: phase 182 - 24929 rewarded until Volcanoth dies (24958 complete)' WHERE `zoneId` = 4720 AND `entry` = 7;
UPDATE `phase_definitions` SET `comment` = 'Lost Isles: phase 183 - 24958 complete until the mine cart ride ends (25184 complete)' WHERE `zoneId` = 4720 AND `entry` = 8;
UPDATE `phase_definitions` SET `comment` = 'Lost Isles: phase 184 - 25184 complete until 25251 rewarded' WHERE `zoneId` = 4720 AND `entry` = 9;
UPDATE `phase_definitions` SET `comment` = 'Lost Isles: phase 185 - 25251 rewarded' WHERE `zoneId` = 4720 AND `entry` = 10;

-- 3. terrain_swap_defaults comments were crossed (Map.dbc: 659 = LostIslesPhase1 "Lost Isles Volcano Eruption", 661 = LostIslesPhase2
--    "Lost Isles Town in a Box"). The staging itself is already right (conditions source 29): 661 from the plunger until Volcanoth!
--    is rewarded, 659 from then on.
UPDATE `terrain_swap_defaults` SET `Comment` = 'Lost Isles - Volcano Eruption (LostIslesPhase1); conditions 29: 24958 rewarded' WHERE `MapId` = 648 AND `TerrainSwapMap` = 659;
UPDATE `terrain_swap_defaults` SET `Comment` = 'Lost Isles - Town in a Box (LostIslesPhase2); conditions 29: 14245 complete until 24958 rewarded' WHERE `MapId` = 648 AND `TerrainSwapMap` = 661;

-- Not applied (inferred, needs one look in game): terrain_worldmap for the two swaps. WorldMapArea.dbc has 681
-- TheLostIsles_terrain1 and 682 TheLostIsles_terrain2; which belongs to which swap is in neither TDB.

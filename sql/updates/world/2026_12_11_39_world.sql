-- Kezan coverage round (b): Trade Prince Gallywix in town during chapter 1.
--
-- Two spawns of 35222 stand in town with mask 1: 229242 (mounted 29681, area 4767, -8281,1684) and 228943 (path walker, area 4773).
-- Neither TDB (12.1, 4.4.2, identical rows) has a Gallywix in 378..382: its spawns are 383 villa (253263, = our 230064), 384 dock
-- (253740, = our 230614) and one unphased 169 spawn at (-8270,1446) that no chapter shows (169 is not in phase_area 4737, so a
-- Trinity player never sees it). Wowhead's pins for npc 35222 (research wowhead page for npc 35222) are two spots only: KTC HQ (21,13) and the
-- villa/dock (56,77), none in town. The comments on the New You quests only say he is "joined" by the boyfriend at the party. No
-- source has a chapter-1 tour, so both town spawns are removed. They give no quest (14120 / 14126 are Gallywix at HQ 24, villa 32
-- and dock 192), have no script and no text, and nothing references their guids. Ours: reading the unphased TDB spawn as unseen.
DELETE FROM `waypoint_data` WHERE `id`=228943;
DELETE FROM `creature_addon` WHERE `guid` IN (228943,229242);
DELETE FROM `creature` WHERE `map`=648 AND `id`=35222 AND `guid` IN (228943,229242) AND `phaseMask`=1;

-- Ashenvale (Horde), S6: statics no source spawns, and inert triggers that wander (dossier G P6, draft G_08; B's hand-off).
-- Sourced: neither TDB nor the TCPP 4.3.4 sniff spawns 34620 / 34621 (Silverwind), 51770 / 51816 / 51507 (4.1 hub defenders,
--   deleted as statics in the Northern Barrens too), 3811 in zone 331. No SmartAI, spell or C++ summons them.
-- Ours: Cosmetic Flower 33494 and Demon Duty Bunny 33858 (13806's invisible triggers, B) stand still instead of wandering 3 yd.
-- 34620 Rampaging Furbolg x14 + 34621 Silverwind Defender x13, paired 2-3 yd apart at Silverwind Refuge (guids 308344-
--   308370, no AI; both TDB templates are IMMUNE_TO_PC - scenery of something that is not sniffed). Silverwind is Horde-held
--   in 4.x (Silverwind Conqueror 34592, E): an Alliance-defended refuge under furbolg attack is the pre-Cataclysm state. No source spawns them in 4.x: deleted. Dossier G U5 stays open (nothing found that summons them).
-- 51770 Astranaar Sentinel x6, 51816 Stardust Sentinel x2, 51507 Forest Song Peacekeeper x2: the level-85 4.1 hub defenders,
--   summoned when a quest giver is attacked; deleted as statics in the Northern Barrens (internal notes _held.md, a feature decision).
-- 3811 Giant Ashenvale Bear x5 (Xavian / Satyrnaar): a classic mob neither TDB spawns in the zone.
DELETE FROM `waypoint_data` WHERE `id` IN (241446);
DELETE FROM `creature_addon` WHERE `guid` IN (41153,41187,41215,41236,41270,238026,238034,241402,241403,241437,241438,241440,241441,241446,241549,308344,308345,308346,308347,308348,308349,308350,308351,308352,308353,308354,308355,308356,308357,308358,308359,308360,308361,308362,308363,308364,308365,308366,308367,308368,308369,308370);
DELETE FROM `creature` WHERE `map`=1 AND `zoneId`=331 AND `id` IN (34620,34621,51770,51816,51507,3811) AND `guid` IN (41153,41187,41215,41236,41270,238026,238034,241402,241403,241437,241438,241440,241441,241446,241549,308344,308345,308346,308347,308348,308349,308350,308351,308352,308353,308354,308355,308356,308357,308358,308359,308360,308361,308362,308363,308364,308365,308366,308367,308368,308369,308370);
-- Cosmetic Flower 33494 walks 3 yd: idle.
UPDATE `creature` SET `MovementType`=0,`wander_distance`=0 WHERE `map`=1 AND `zoneId`=331 AND `id`=33494;
-- Demon Duty Bunnies 33858 (22, invisible, only seen with 64008 on 13806): idle.
UPDATE `creature` SET `MovementType`=0,`wander_distance`=0 WHERE `map`=1 AND `zoneId`=331 AND `id`=33858;

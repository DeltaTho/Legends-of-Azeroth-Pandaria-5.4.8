-- Stonetalon Mountains (Horde), S2 fix round 1: the fights that 2026_12_01_16 started.
-- Battlescar: the unstunned Warders 35151 / Paladins 35153 fight the Krom'gar Berserkers 35158, Warriors 35161, Witch
-- Doctors 35159 and Loggers 35160 standing among them. 2026_12_01_16 capped NPC damage on the Alliance side only, so the
-- Krom'gar side died and the battle never ended (review W3). The same 55% cap on the Horde side (ours).
DELETE FROM `creature_sparring_template` WHERE `creature_id` IN (35158,35159,35160,35161);
INSERT INTO `creature_sparring_template` (`creature_id`,`health_limit_pct`,`comment`) VALUES
(35158,55,'Krom''gar Berserker - NPC damage stops at 55% (Battlescar battle)'),
(35159,55,'Krom''gar Witch Doctor - NPC damage stops at 55% (Battlescar battle)'),
(35160,55,'Krom''gar Logger - NPC damage stops at 55% (Battlescar battle)'),
(35161,55,'Krom''gar Warrior - NPC damage stops at 55% (Battlescar battle)');
-- Gnomebot Pounders 35203 now fight (2026_12_01_16) and wandered 3 yd before that; their Gnome Pilots 35205 are separate
-- static spawns (both TDBs; unselectable and idle since 2026_12_01_63), so a Pounder that moves leaves its pilot hanging in
-- the air. The Pounders are rooted: they fight what stands in reach and turn, the pilot stays in its seat (ours).
DELETE FROM `creature_template_movement` WHERE `CreatureId`=35203;
INSERT INTO `creature_template_movement` (`CreatureId`,`Ground`,`Swim`,`Flight`,`Rooted`) VALUES (35203,NULL,NULL,NULL,1);

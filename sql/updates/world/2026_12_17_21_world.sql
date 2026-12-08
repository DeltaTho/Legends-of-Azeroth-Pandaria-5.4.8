-- Azshara: Twilight Skies (26388) - the Parachute Fling spells land where the flight ends and credit only its questers;
-- the demonstration parachute and Greely as sniffed.
--
-- 1. Parachute Fling 79418 (the click on a deck parachute) summons the Emergency Rampless Debarkation Device 50368 at
--    a spell_target_position row that names map 736 "Twilight Highlands Dragonmaw Phase". Map.dbc: 736 is a terrain
--    swap of Eastern Kingdoms, the server keeps players on map 0; Spell.cpp (TARGET_DEST_DB) uses a row for a summon
--    only when its map is the caster's. Same point (sniffed), map 0 (ours). It is the spot beside the Spear of
--    Durotar's last stop (TaxiPathNode 2265 node 119). 94154 is the identical second Parachute Fling (the automatic one
--    for whoever stays aboard) and has no row in mop or either TDB: the same point (ours).
--    Review round 1: the rows stay as the record of the sniffed point, but spell_azshara_parachute_fling moves the
--    destination to the jumper. Node 119 is the path's teleport frame in this core: the ship does not hold there, the
--    jump is made on the approach, up to 800 yd away from this point.
DELETE FROM `spell_target_position` WHERE `id` IN (79418,94154) AND `effIndex` = 0;
INSERT INTO `spell_target_position` (`id`,`effIndex`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(79418,0,0,-3928.53,-6788.88,229.783,1.59137),
(94154,0,0,-3928.53,-6788.88,229.783,1.59137);

-- 2. Effect 1 of both is KILL_CREDIT 42977 on TARGET_UNIT_SRC_AREA_ENTRY, radius 40 (SpellEffect.dbc); without a
--    condition every unit in 40 yd is a target. Ours: players with 26388 in progress (a second quester within 40 yd
--    of the jumper shares the credit: both are bailing out).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (79418,94154);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,2,79418,0,0,47,0,26388,8,0,0,0,0,'','Parachute Fling - credit only players with Twilight Skies (26388) in progress'),
(13,2,94154,0,0,47,0,26388,8,0,0,0,0,'','Parachute Fling (automatic) - credit only players with Twilight Skies (26388) in progress');

-- 3. The demonstration parachute at the terminus carries Parachute Holder (both TDBs: creature_template_addon 47217).
DELETE FROM `creature_template_addon` WHERE `entry` = 47217;
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`StandState`,`AnimTier`,`VisFlags`,`SheathState`,`emote`,`aiAnimKit`,`auras`) VALUES
(47217,0,0,0,0,0,1,0,0,'79428');

-- 4. Assistant Greely: unit_flags2 as both TDBs (133120 = 2048 + UNIT_FLAG2_PLAY_DEATH_ANIM). Cosmetic.
UPDATE `creature_template` SET `unit_flags2` = 133120 WHERE `entry` = 47208;

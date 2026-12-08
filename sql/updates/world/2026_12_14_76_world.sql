-- Azshara, quest 14250 Renewable Resource: the basalt comes out of Balboa, not from static chunks.
-- Ships with spell_azshara_besalt_bunny_spawner in src/server/scripts/Kalimdor/zone_azshara_a3.cpp. Never apply the
-- DELETE without that script: the five statics are the only Animate Besalt Chunks 195602 until Balboa's 67964 works.
--
-- Sourced: Wowhead 2010-11-24 +38 and the wiki ("several chunks fly out", five of them); the DBC chain 67964 Besalt Bunny
--   Spell Spawner -> 67960 / 67961 / 67962 Summon Besalt Bunny 35772 -> 67950 Summon Animate Besalt Chunk (the bunny's
--   SmartAI already casts it); neither TDB spawns 195602.
-- Ours: two bunnies at 10 yd, two at 12 yd, one at 15 yd (in the script).
DELETE FROM `spell_script_names` WHERE `spell_id` = 67964;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(67964, 'spell_azshara_besalt_bunny_spawner');

DELETE FROM `gameobject` WHERE `id` = 195602 AND `guid` IN (171350,171351,171352,171353,171354);

-- The charge 35762 is the player's guardian. Its pulse 67926 Arcane Detection Pulse (dummy, 10 yd) and its blast 67915
-- Arcane Charge (47 arcane damage, 15 yd) both target "units in the area, by entry" (target 8) and no row named an
-- entry, so they landed on the placer, on bystanders and their pets and on critters, and Balboa (20 elite) came for
-- the charge's owner. Sourced: "place the charge ahead on the path, and then hide until it goes off. Once he's cleared
-- the area, you should be able to retrieve the basalt"; "we can't be killing the mountain giant" (quest text); "place
-- a charge and run" (Wowhead 2010-11-24); Balboa's SmartAI answers the pulse. Neither TDB has condition rows for the
-- two spells (they carry none for most spells of this target type); ours: the entry, the only one the design names.
--   Both spells hit Balboa 35759 only: no player, no pet, no other creature.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (67926, 67915);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 67926, 0, 0, 31, 0, 3, 35759, 0, 0, 0, 0, '', 'Arcane Detection Pulse - hits Balboa only'),
(13, 1, 67915, 0, 0, 31, 0, 3, 35759, 0, 0, 0, 0, '', 'Arcane Charge (blast) - hits Balboa only');

-- Ours: neither hit starts a fight. The blast keeps its 47 damage (DBC) and is "no threat" in the DBC (AttributesEx
-- 0x400), so it adds none; without these rows Spell::DoAllEffectOnTarget would still make Balboa attack the charge and
-- put its owner in combat (Unit::CombatStart with initial aggro), and the pulse would add its spell-level threat.
-- Balboa takes the hit, throws his chunks and walks on along his path.
DELETE FROM `spell_custom_attribute` WHERE `spell` IN (67926, 67915);
INSERT INTO `spell_custom_attribute` (`spell`, `attribute`, `comment`) VALUES
(67926, 'SPELL_ATTR0_CU_DONT_SET_IN_COMBAT_STATE', 'Arcane Detection Pulse (Arcane Charge 35762, quest 14250): Balboa is not pulled'),
(67926, 'SPELL_ATTR0_CU_NO_INITIAL_THREAT', 'Arcane Detection Pulse (Arcane Charge 35762, quest 14250): Balboa is not pulled'),
(67915, 'SPELL_ATTR0_CU_DONT_SET_IN_COMBAT_STATE', 'Arcane Charge blast (quest 14250): Balboa is not pulled');

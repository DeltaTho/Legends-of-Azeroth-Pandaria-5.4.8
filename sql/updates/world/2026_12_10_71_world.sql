-- Mulgore, Kyle's Gone Missing! (11129): Lunch for Kyle (42222, Tender Strider Meat) gets a cast check
-- (spell_mulgore_lunch_for_kyle, zone_mulgore.cpp). In this core a nearby-entry target that is not found does not fail the cast
-- (Spell::SelectImplicitNearbyTargets only returns), so the meat was used up with Kyle out of range or turned Friendly; the
-- script refuses the cast unless a living Kyle the Frenzied (23616) is within the spell's range. Ours: the mechanism and the
-- failure reasons (Invalid target / Out of range).
DELETE FROM `spell_script_names` WHERE `spell_id` = 42222 AND `ScriptName` = 'spell_mulgore_lunch_for_kyle';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (42222, 'spell_mulgore_lunch_for_kyle');

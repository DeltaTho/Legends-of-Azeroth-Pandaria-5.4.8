-- Last Rites, First Rites 24861: the Water Pitcher's Funeral Offering credits the offering (spell_mulgore_funeral_offering,
-- zone_mulgore.cpp; a new ScriptName, so it needs a worldserver restart).
--
-- Sourced intent: objective "Offering Placed" (quest_objective 263191, Mulgore Offering Credit Bunny 38438), item text, and the
-- Wowhead comments 2010-11-23 [+9] "Simply use the pitcher near the funeral stand", 2010-11-24 [+7]. Mop = both TDBs: the only
-- credit is the end of Chief Hawkwind's eulogy (actionlist 298100, 22 s after accept), which a second player's accept within
-- those 22 s restarts and takes over, leaving the first player without any way to finish.
-- Ours: the spell script credits the caster once the cast (which needs the grave's spell focus 1647 within 20 yd) goes off.
DELETE FROM `spell_script_names` WHERE `spell_id` = 71898 AND `ScriptName` = 'spell_mulgore_funeral_offering';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (71898, 'spell_mulgore_funeral_offering');

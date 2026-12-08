-- Azshara, quests 14250 Renewable Resource and 14296 Watch Your Step: the two users of 67926 Arcane Detection Pulse
-- each get their own targets. Ships with the caster check in spell_azshara_arcane_detection_pulse (zone_azshara_b2.cpp).
--
-- 67926 (dummy, 10 yd, "units in the area, by entry") is pulsed every 2 s by aura 67921 from two creatures:
--   the Arcane Charge 35762 a player sets on Balboa's path (14250): Balboa's SmartAI answers the hit (35759 id 0, spell
--     hit 67926 -> 67964 bunnies, linked: set data 1 on the charge, which then blasts 67915 and goes);
--   the Arcane Detonation orb 36295 of Xylem's climb (14296): a player within 10 yd sets it off (68602).
-- 2026_12_14_76 gave the spell "hits Balboa only"; 2026_12_15_26 deleted that row and wrote "players", so the charge
-- never reached Balboa (no Besalt chunks: 14250 could not be done) and, with the script bound to the spell, blew up
-- on its own placer. Smoke test 2026-12-07.
-- Now two else-groups, each tied to its caster (ConditionTarget 1 = the caster, Spell.cpp WorldObjectSpellTargetCheck):
--   group 0: the caster is an Arcane Charge 35762 and the target is Balboa 35759;
--   group 1: the caster is not an Arcane Charge and the target is a player (the orb 36295). Written as a negated row
--     on purpose: ConditionMgr::GetSearcherTypeMaskForConditionList ANDs the object types of every row of a group
--     without looking at ConditionTarget, so "caster is creature 36295" beside "target is a player" would leave the
--     grid search of that group with no object type at all; a negated row counts as every type.
-- Sourced: as in the two files named (the quest texts and Wowhead comments quoted there). Ours: nothing new.
-- 67915 (Balboa only) and 68602 (players) have one user each and stay as they are; the don't-pull attributes of 67926
-- from 2026_12_14_76 are still live and suit both users.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 67926;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 67926, 0, 0, 31, 1, 3, 35762, 0, 0, 0, 0, '', 'Arcane Detection Pulse - cast by an Arcane Charge (14250)'),
(13, 1, 67926, 0, 0, 31, 0, 3, 35759, 0, 0, 0, 0, '', 'Arcane Detection Pulse - the charge''s pulse hits Balboa only'),
(13, 1, 67926, 0, 1, 31, 1, 3, 35762, 0, 1, 0, 0, '', 'Arcane Detection Pulse - not cast by an Arcane Charge (the orb of 14296)'),
(13, 1, 67926, 0, 1, 31, 0, 4, 0, 0, 0, 0, 0, '', 'Arcane Detection Pulse - the orb''s pulse hits players only');

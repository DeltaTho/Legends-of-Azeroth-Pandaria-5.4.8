-- Lost Isles, 24942 Zombies vs. Super Booster Rocket Boots: the boots item 52013 puts the player back into the boots
-- (dossier L4 EB1 + E2; plan LI-C3).
--
-- Sourced: Wowhead 24942 comments 2011-02-20 [+5] "use these boots at the questgiver", 2013-01-28 "take off the boots...
-- put them back on"; DBC 72891 (the item's spell, SCRIPT_EFFECT on the caster, AreaGroup 2463 = Lost Peak + Oostan) and
-- 72889 (summon 38802 + ride 72887). The C++ is spell_super_booster_rocket_boots in zone_lost_isles_volcano.cpp.
-- The 38802 spellclick of 2026_10_29_1023 goes: VehicleAI strips UNIT_NPC_FLAG_SPELLCLICK the moment the rider leaves and
-- dismisses the boots 5 s later (CreatureAI.cpp:700-711), so it could never be used, and its 46598 is not the ride 72887 that
-- carries the burn ticks. Neither TDB has a spellclick on 38802.
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 38802 AND `spell_id` = 46598;
DELETE FROM `spell_script_names` WHERE `spell_id` = 72891;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(72891, 'spell_super_booster_rocket_boots');

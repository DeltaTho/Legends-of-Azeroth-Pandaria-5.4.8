-- Stonetalon Mountains (Horde), scope A: 26003 Lessons from the Lost Isles - the Infrared Heat Focals come off at turn-in
-- The reward spell 78052 Clear Infrared Heat Focals (cast by the player on himself at reward, Wowhead shows it) is a
-- SCRIPT_EFFECT (basepoints 78049) that nothing handled in this core, so the focals aura (red screen effect 755) stayed on the
-- player at Kilag (area 4927 is inside the focals' AreaGroup 2630). Spell::EffectScriptEffect falls through to spell_scripts:
-- command 14 REMOVE_AURA on the target (datalong2 0) removes 78049; the linked 78050 goes with it (HandleAuraLinked).
-- Ours in form (no TDB row); the effect is the spell's own name and basepoints.
DELETE FROM `spell_scripts` WHERE `id`=78052;
INSERT INTO `spell_scripts` (`id`,`effIndex`,`delay`,`command`,`datalong`,`datalong2`,`dataint`,`x`,`y`,`z`,`o`) VALUES
(78052,0,0,14,78049,0,0,0,0,0,0);

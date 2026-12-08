-- Lost Isles (LI-Q2): 25066 The Pride of Kezan - leaving the plane in the air, you parachute down (dossier L5 F9).
-- What the player sees: on leaving the Pride of Kezan (exit button, or the plane lost) he floats down under a parachute
-- (73429: feather fall, removed on landing) instead of falling to his death; the plane is dismissed 5 s later as today.
-- Sourced: comment 2011-03-25 [+11] ("parachuted out"); DBC 73455 "The Pride Of Kezan: Parachute - Master" -> 73429
-- "Parachute" (both orphans). Ours: the trigger. 73429 targets its caster only, so it is cast by the player: when the
-- ride aura 73427 (CONTROL_VEHICLE on the plane + FLY on the player) leaves the player - HandleAuraControlVehicle removes
-- the player's copy on every exit - spell_linked_spell -73427 makes him cast 73429 on himself (SpellAuras.cpp, removal
-- branch; not on death). The plane's own copy casts it on the plane, which is harmless. Chosen over a SmartAI on 39074
-- (the dossier draft): SmartAI::OnCharmed(false) would AttackStart the leaving player, and 73429 cast by the plane would
-- land on the plane.
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = -73427 AND `spell_effect` = 73429;
INSERT INTO `spell_linked_spell` (`spell_trigger`,`spell_effect`,`type`,`comment`) VALUES
(-73427, 73429, 0, 'The Pride of Kezan: leaving the plane - Parachute');

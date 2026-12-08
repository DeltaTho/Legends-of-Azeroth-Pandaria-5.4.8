-- Stonetalon Mountains (Horde), S2 post-deploy fix: the Gnomish Flying Machine 42016 really carries its pilot.
-- 2026_12_01_25 gave 42016 the accessory Gnome Wing Commander 42017, but an accessory boards through the vehicle's
-- npc_spellclick_spells row (Vehicle::InstallAccessory -> Unit::HandleSpellClick); 42016 had none, so the startup check
-- logged "creature template entry 42016 has no data in npc_spellclick_spells" and no pilot was seated or released.
-- Same row as the Gnomish Bomber 42015 has (46598 Ride Vehicle Hardcoded, cast_flags 1, user_type 0; mop, ours for 42016).
-- Players cannot use it: the click is offered only on units with UNIT_NPC_FLAG_SPELLCLICK (42016 has npcflag 0).
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=42016;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES (42016,46598,1,0);

-- Azshara, quest 14263 Waste of Thyme: Living Ire Thyme 195587 grows back in a minute.
-- Sourced: "respawn is slightly over a minute" (Wowhead 2010-12-04), "fairly quick" (2010-11-29); the players camp the
-- plants at the roots of a few trees. Here 300 s; both TDBs carry 120 s. The comments' minute is taken.
UPDATE `gameobject` SET `spawntimesecs` = 60 WHERE `id` = 195587 AND `map` = 1;

-- Living Ire (67887: +20 % damage done and taken, 60 s, stacks to 5) on every pick is the plant's linked trap 196829
-- (gameobject_template Data7, as both TDBs). No trap object stands at a spawned chest, so nothing fired; core commit
-- ea9cd1131 "Core/GameObjects: A trapped chest casts its linked trap's spell when no trap object stands next to it"
-- makes the chest cast the trap's spell at the player whose opening made the loot. That fix skips a chest with a
-- ScriptName or an AIName, so 195587 keeps both empty, and it needs no loot event: Data6 stays 0 and no event_scripts
-- row casts 67887, or the debuff would land twice per pick.
UPDATE `gameobject_template` SET `Data6` = 0, `AIName` = '', `ScriptName` = '' WHERE `entry` = 195587;
DELETE FROM `event_scripts` WHERE `id` = 195587;

-- One stack per plant and player. A chest that holds only its quest item goes back to "ready" when the loot window is
-- closed without taking it (WorldSession::DoLootRelease), so every reopening of the same plant cast Living Ire again.
-- Sourced: a stack per pick. Ours: spell_azshara_living_ire (src/server/scripts/Kalimdor/zone_azshara_a3.cpp) refuses
-- the cast when the same plant gave the same player a stack in the last 60 s, the time a picked plant needs to grow
-- back. The script hangs on the spell, not on the chest: 195587 keeps ScriptName and AIName empty (see above).
DELETE FROM `spell_script_names` WHERE `spell_id` = 67887;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(67887, 'spell_azshara_living_ire');

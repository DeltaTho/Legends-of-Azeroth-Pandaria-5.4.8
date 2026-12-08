-- Azshara, quest 14295 Sisters of the Sea: a disabled power stone de-elites its sister.
-- Ships with npc_azshara_sea_sister (zone_azshara_b1.cpp), which does the change and carries her health and mana
-- percentages, the share of the player-damage requirement still owed, her flags and her display across it.
-- Sourced: Wowhead 2010-11-29 [+3] and 2010-12-21 [+0] (the stones "de-elite" them), the quest text ("destroy the
--          powerstones that give them their strength"), and the sniffed normal twins 35884 / 35883 of both TDBs
--          (VerifiedBuild 57294, Classification 0, HealthModifier 2 in 442 creature_template_difficulty, never spawned).
-- Ours:    that the change is an entry change at the click (no source shows how it looked); the twins' level, faction,
--          class, flags, loot and gold, copied from the elite entries; that she keeps her health and mana percentages
--          and her display across the change; that she is whole again once home after an evade or after 2 min out of
--          combat, so one player's weakening is not left for the next.
-- The twins 35883 / 35884 must stay unspawned: they exist only as UpdateEntry targets.
--
-- Today: clicking a power stone (spellclick 68259/68262, quest 14295 taken) interrupts the stone's channel 68255/68266
-- 'Empowered' and makes the sister drop her shield 46933/68268 and emote. Both of those auras are SPELL_AURA_DUMMY
-- (tooltip / visual only), so the sister keeps rank 1 and Health_mod 5 whether or not her stone is disabled.
-- Only an entry change de-elites a unit frame. The twins carry the sisters' names and equipment and the same siren
-- model in another skin (creature_template_model 4979 / 11263 against 11261); the script keeps her own display.

-- 1. The twins as mop has them are placeholders (level 1, faction 35 friendly, no loot, no credit). Give them the
--    sisters' level, hostility, class, loot and gold, and KillCredit1 so the kill still counts for the objective
--    (quest_objectives 14295: 35880, 35881; Player::KilledMonster credits KillCredit[] of the current template).
UPDATE `creature_template` SET `minlevel` = 13, `maxlevel` = 13, `faction` = 74, `unit_class` = 2, `unit_flags` = 32768,
  `lootid` = 35880, `pickpocketloot` = 35880, `mingold` = 49, `maxgold` = 49, `KillCredit1` = 35880 WHERE `entry` = 35884;
UPDATE `creature_template` SET `minlevel` = 13, `maxlevel` = 13, `faction` = 74, `unit_class` = 2, `unit_flags` = 32768,
  `lootid` = 35881, `pickpocketloot` = 35881, `mingold` = 49, `maxgold` = 49, `KillCredit1` = 35881 WHERE `entry` = 35883;

-- 2. The sisters keep their SmartAI rows (ids 0-10: stone signal and shield on respawn, shield off and emote on "data
--    set 0 1" from the clicked stone, their casts) and get the script, a SmartAI that adds the entry change to that
--    "data set", the return to elite and the stone's re-channel. The AI object is not re-created by an entry change,
--    and Creature::Respawn puts the elite entry back (Creature.cpp:1958). The twins get the same ScriptName for the
--    one case that does re-create it while she is weakened (a charm ending): the script then runs without rows until
--    she has her own entry back and loads them. They get no AIName: they have no smart_scripts rows of their own.
UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = 'npc_azshara_sea_sister' WHERE `entry` IN (35880, 35881);
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_sea_sister' WHERE `entry` IN (35883, 35884);
UPDATE `smart_scripts` SET `comment` = 'Lady Vesthra - Linked To Id 0 - Cast Cosmetic - Arcane Force Shield (Green)' WHERE `entryorguid` = 35881 AND `source_type` = 0 AND `id` = 1;

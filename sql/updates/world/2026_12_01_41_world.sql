-- Stonetalon Mountains (Horde), S4 / E-2: 26076 Spy Infestation - the gas bomb reveals the spies.
-- Zone: stonetalon-mountains
-- Sourced: the cloaked spies 42035 are the quest mechanic and revealed spies 42034 exist only after Jibbly's Gas Bomb
-- uncloaks one (quest text, wiki, comments 2010-12-18 / 2011-01-30); neither TDB spawns 42034 and Wowhead npc 42034 has no
-- map pins. Ours: the conversion script on 78348 and the sparring limit.
-- Not taken from the draft (tmp\E\2026_12_01_41_world.sql): faction 14 for 42034. In this core 14 fights only the
-- Sludgewerks Enforcers (85), not the Pump Controllers (2265) or Lumbering Oafs (125) the sources name; mop's 1097 is
-- hostile to all three and to Horde players (hostile.py), so it stays. The 26099 objective of the draft ships with E-5.

-- The six revealed spies standing there for ever (the quest was done on them; the bomb did nothing)
DELETE FROM `creature_addon` WHERE `guid` IN (311279, 311280, 311284, 311285, 311286, 311299);
DELETE FROM `creature` WHERE `guid` IN (311279, 311280, 311284, 311285, 311286, 311299) AND `id` = 42034;

-- 78348 Natural Gas Bomb: the impact uncloaks the spies within the cloud (spell_stonetalon_natural_gas_bomb)
DELETE FROM `spell_script_names` WHERE `spell_id` = 78348;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(78348, 'spell_stonetalon_natural_gas_bomb');

-- The goblins fight the revealed spy (sourced) but a spy the goblins wore down gives the player no credit
-- (IsDamageEnoughForLootingAndReward): goblin damage stops at half health, the player finishes it (ours).
DELETE FROM `creature_sparring_template` WHERE `creature_id` = 42034;
INSERT INTO `creature_sparring_template` (`creature_id`, `health_limit_pct`, `comment`) VALUES
(42034, 50, 'Alliance Spy (26076) - revealed by the gas bomb, fights the Sludgewerks goblins; NPC damage stops at 50 % so the player keeps the credit');

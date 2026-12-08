-- Ashenvale, Warsong Labor Camp: 13640 Management Material and 13651 Needs a Little Lubrication (dossier A F-A6, F-A8 and
-- sections 4-5; plan.md S1).
--
-- Sourced:
--   * 13640: Freshly Cut Wood 194349 is summoned by 63043 Summon Wood when a peon has chopped (120 s); neither TDB nor the
--     TCPP sniff has a static pile. The wood comes from the pile only: Wowhead (MoP Classic) lists item 45069 as contained
--     in the object and has no "dropped by" tab; comment 2013-03-05 on the item: "They do in fact not drop from the
--     stalkers". The elf comes stealthed: 63051 "Ashenvale Stalker Stealth" (stealth + 60 % slower) is in the DBC beside
--     63052 Summon Ashenvale Stalker; comments 2011-12-05 "a Elf came Invis up to the worker", 2011-01-21 "the stalkers
--     will yell ... before attacking". mop's template speeds 0.4 / 0.457143 are the plain 1 / 1.14286 of both TDBs times
--     0.4, i.e. sniffed with that aura on.
--   * quest_offer_reward of both TDBs for 13640 and 13651 (emotes, paragraph breaks).
-- Ours: the Natural Oil rate, 32.5 -> 50 % (house rule "the less grindy value when not certain": the only stated rate is the
--   Cataclysm beta comment "about 50%"; Wowhead's 12.7 % counts kills made without the quest). Choice point: one value.

-- 1. 13640: the five static piles let the quest be done without a peon; the stalker's row gave a second bundle per peon.
DELETE FROM `gameobject` WHERE `id` = 194349 AND `guid` IN (183495, 183496, 183497, 183498, 183499);
DELETE FROM `creature_loot_template` WHERE `entry` = 33458 AND `item` = 45069;

-- 2. 13640: the Ashenvale Stalker 33458 arrives stealthed. The template goes back to the plain speeds and the aura
--    supplies the slow: the same pace as today. (It is summoned 10 yd from the peon, 63052 radius index 45, and runs
--    there at 7 x 1.14286 x 0.4 = 3.2 yd/s: about 3 s to hit it before it kills the peon, 10 s before the wood. The
--    stealth value is 20, so a player of its level who faces it sees it shimmer from far off.)
UPDATE `creature_template` SET `speed_walk` = 1, `speed_run` = 1.14286 WHERE `entry` = 33458;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 33458 AND `source_type` = 0 AND `id` = 6;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(33458, 0, 6, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 11, 63051, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ashenvale Stalker - On Just Summoned - Cast Ashenvale Stalker Stealth');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 33458;

-- 3. Turn-in texts as both TDBs.
UPDATE `quest_offer_reward` SET `Emote1` = 1 WHERE `ID` = 13640;
UPDATE `quest_offer_reward` SET `Emote1` = 5,
 `RewardText` = 'Thank you for the oil, $c. Now prepare yourself!$b$bMy runner has returned with some desperate news....$b$bSplintertree is surrounded!' WHERE `ID` = 13651;

-- 4. 13651: Natural Oil 45071 from Rotting Slime 3928 (ours).
UPDATE `creature_loot_template` SET `ChanceOrQuestChance` = -50 WHERE `entry` = 3928 AND `item` = 45071;

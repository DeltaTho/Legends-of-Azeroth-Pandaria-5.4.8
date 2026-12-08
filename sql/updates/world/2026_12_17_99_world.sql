-- Azshara, quest 14250 Renewable Resource: one Arcane Charge gives five Besalt chunks, never ten.
-- Smoke test 2026-12-07 (re-smoke, run 4): one charge, set on Balboa's spawn point while he was dead, left ten Besalt
-- Bunnies 35772 and ten chunks 195602. Each cast of 67964 Besalt Bunny Spell Spawner makes five (five casts of 67960 /
-- 67961 / 67962, one bunny each: base points 1, no die, no scaling; one chunk per bunny), so Balboa cast it twice for
-- one charge. He cast it himself on every hit of the charge's pulse 67926 that his 5 s row cooldown let through, and
-- only a linked row then told the charges within 15 yd to blast. Why the charge outlived the first of the two casts was
-- NOT established from the code (a respawn and an evade both clear the cooldown, SmartScript::OnReset; neither explains
-- a charge that is still pulsing). So the count no longer rests on a cooldown:
--   Balboa 35759 id 0: hit by the pulse -> set data 1 on the charge that pulsed (the invoker; no range search, no cast);
--   charge 35762 id 3: data 1 -> blast 67915, drop the pulse aura 67921, despawn after 1 s, and (new id 6) set data 1 on
--     Balboa. The row is "not repeatable" (event_flags 1): one charge runs it once, whatever reaches it afterwards;
--   Balboa id 1: data 1 -> cast 67964 (triggered, so that a Thundering Stomp in progress cannot swallow it).
-- What the player sees: Balboa comes within 10 yd of the charge, the charge goes off and is gone, and five chunks land
-- 10-15 yd around the giant. Two charges give ten; one charge five.
-- Sourced: five chunks (2026_12_14_76: Wowhead 2010-11-24, the wiki). Ours: this wiring; the triggered cast.
-- Not touched: the conditions of 67926 and 67915 (2026_12_17_93) and the script of 67926, so the trial's orb 36295
-- (14296) uses the pulse exactly as before; Balboa's Thundering Stomp row; the Besalt Bunny 35772.
-- The rows of both creatures are stated whole. Idempotent: DELETE + INSERT, absolute UPDATE.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (35759, 35762);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (35759, 35762) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35759, 0, 0, 0, 8, 0, 100, 0, 67926, 0, 0, 0, 0, 45, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Balboa - On Spellhit ''Arcane Detection Pulse'' - Set Data 1 0 on the Arcane Charge that pulsed'),
(35759, 0, 1, 0, 38, 0, 100, 0, 1, 0, 0, 0, 0, 11, 67964, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Balboa - On Data Set 1 0 (an Arcane Charge blasts) - Cast ''Besalt Bunny Spell Spawner'' (triggered)'),
(35759, 0, 2, 0, 0, 0, 100, 0, 4000, 6000, 15000, 18000, 0, 11, 80835, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Balboa - In Combat - Cast ''Thundering Stomp'''),
(35762, 0, 0, 1, 54, 0, 100, 0, 0, 0, 0, 0, 0, 11, 67921, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Arcane Charge - On Just Summoned - Cast ''Arcane Charge'' (pulse aura)'),
(35762, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 768, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Arcane Charge - Linked - Set Unit Flags Immune To PC, Immune To NPC'),
(35762, 0, 2, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 103, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Arcane Charge - Linked - Set Root On'),
(35762, 0, 3, 4, 38, 0, 100, 1, 1, 0, 0, 0, 0, 11, 67915, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Arcane Charge - On Data Set 1 0 (No Repeat) - Cast ''Arcane Charge'' (blast)'),
(35762, 0, 4, 5, 61, 0, 100, 0, 0, 0, 0, 0, 0, 28, 67921, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Arcane Charge - Linked - Remove Aura ''Arcane Charge'' (pulse aura)'),
(35762, 0, 5, 6, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Arcane Charge - Linked - Despawn In 1000 ms'),
(35762, 0, 6, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 0, 0, 0, 0, 0, 9, 35759, 0, 40, 0, 0, 0, 0, 0, 'Arcane Charge - Linked - Set Data 1 0 on Balboa within 40 yd (five Besalt chunks)');

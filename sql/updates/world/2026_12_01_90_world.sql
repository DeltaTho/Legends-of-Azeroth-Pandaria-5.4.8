-- Stonetalon Mountains (Horde), S4 fix round 1: demolisher level, the balloon's bomb, the Orbital Support Shredder.
-- Zone: stonetalon-mountains

-- 26082: the driven Krom'gar Demolisher was level 1 (126 hp: one Fireball and the player stood among level 27-30 mobs).
-- TDB 4.4.2 creature_template_difficulty: level 30 (the summon takes its template's level; TempSummon::InitStats sets none).
UPDATE `creature_template` SET `minlevel` = 30, `maxlevel` = 30 WHERE `entry` = 42055;   -- was 1 / 1

-- 26074 / 26077: the bomb accessory boards through Vehicle::InstallAccessory -> HandleSpellClick(accessory, seat), which
-- needs a spellclick row on the vehicle; without it the bomb was unsummoned at once. 46598 = the core's ride spell
-- (seat from the base points). The balloons are personal, so nobody else can click them (ours).
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (42030, 42037) AND `spell_id` = 46598;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`) VALUES
(42030, 46598, 1, 0),
(42037, 46598, 1, 0);

-- 26076: a revealed spy attacking a Goblin Pump Controller sets off its on-aggro 81505 "Rocket Launched Support Shredder"
-- (smart_scripts 41437), and the summoned Orbital Support Shredder 43569 (faction 14) went for the player. Sourced: it
-- "drops after a spy spawns and stands idle" (comment 2011-11-27 [+2]; dossier E 26076 claim 6). The summoned one is
-- passive; the static spawn 310936 at Mirkfallon Lake keeps its behaviour (SmartAI with only this row).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 43569;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 43569 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(43569, 0, 0, 0, 54, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Orbital Support Shredder - Just Summoned - Set Reactstate Passive (stands idle, comment 2011-11-27)');

-- Kezan KB-B5 (14125 447): the three sabotaged objects show sparks / gas / smoke.
-- Sourced (5.4.8 DBC + mop rows): goobers 201735/201733/201734 cast 70197/70238/70245 (force casts of 100 ms "Master" markers);
-- 70198/70241/70249 summon 37561 Overloaded Generator / 37590 Stove Leak / 37594 Smoldering Bed at the nearby goober (conditions
-- source 13 in mop); those three already have SmartAI (visual aura on summon, despawn after 60 s). Ours: spell_447_sabotage_visual
-- makes the force casts cast the summons. The three phase-1 static copies (random movement, neither TDB spawns them) are sniff
-- copies of the summons: deleted. Idempotent.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (70197,70238,70245);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(70197,'spell_447_sabotage_visual'),
(70238,'spell_447_sabotage_visual'),
(70245,'spell_447_sabotage_visual');
DELETE FROM `creature_addon` WHERE `guid` IN (371518,371506,371519);
DELETE FROM `creature` WHERE `guid`=371518 AND `id`=37561;
DELETE FROM `creature` WHERE `guid`=371506 AND `id`=37590;
DELETE FROM `creature` WHERE `guid`=371519 AND `id`=37594;

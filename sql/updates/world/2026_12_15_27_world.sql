-- Azshara, quest 14300 The Trial of Fire (and achievement 5448): the field of fire runes runs. Ships with
-- zone_azshara_b2.cpp (npc_azshara_fire_pillar_controller and the spell scripts below).
-- Sourced: runes burst every few seconds; each bursting rune sends a bolt to one or more runes near it, the next to burst;
--          some runes fizzle with black smoke "rather than burst flame" and do not fire in the following burst; "watch for
--          one of these to happen nearby then run to it, stand on it as the others burst"; 10 stacks of Fire Dancing
--          complete the trial (broadcast texts 50216-50221, Wowhead 14300 2010-07-08); the trial's own spells in the DBC
--          block 66187-66222: 66187 Constant Rune (the rune, template aura), 66189 Pre Strike (4 s glow), 66190 Flame
--          Strike (87-102 fire within 5 yd; achievement 5448 starts over on its hit), 66194 Activation Trigger (the bolt:
--          a missile to the runes within 12 yd), 66222 Fizzle (4 s smoke) -> 66212 Fire Dancing, whose dummy value is the
--          credit 68648; Darwin "always jumps and moves to the safe spot" and "isn't failproof" (2010-11-28), "the
--          dancing Night Elf" (2012-09-02); the trial runs without the quest.
-- Ours:    the rhythm (a burst every 4.5 s: the 4 s of the glow and the smoke plus the bolt's flight), how many runes glow
--          and fizzle, Darwin's one slip in six; Fire Dancing comes with the burst the smoking rune sits out (in the data
--          Fizzle gives it at once, before anybody could have run to the smoke); a rune goes on smoking until a bolt
--          jumps to it; a player struck in two consecutive bursts loses his stacks (50221 "multiple bursts in a row"); the six instruction lines are whispered
--          by the platform's Image to each player once, one every 6 s; the rune bunnies no longer wander (they were
--          spawned with a 3 yd random walk).
-- Not used: 69113-69115 / 88596 Flame Burst (a knockback and burning ground; the first build of this file used them).
--          They stand in another id block, beside Summon Malicion, and no source has the trial throw anybody.

-- 1. The runes (15), their controller and the four fire walls stand still.
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `id` IN (34773,34774,36338) AND `map` = 1 AND `areaId` = 4799;

-- 1b. The runes and fire walls are faction 14 with no AI name, so they got the aggressive default AI: a player standing
--     on a rune (which the trial asks for) was attacked by it and the rune walked off its spot. No AI.
UPDATE `creature_template` SET `AIName` = 'NullCreatureAI' WHERE `entry` IN (34773,36338) AND `ScriptName` = '';

-- 2. Darwin leaves his four-point patrol: the controller sends him to a safe rune after every burst. His own addon row
--    had replaced the template's dance (emote 10).
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `guid` = 300825 AND `id` = 36368;
UPDATE `creature_addon` SET `path_id` = 0, `emote` = 10 WHERE `guid` = 300825;
DELETE FROM `waypoint_data` WHERE `id` = 300825;

-- 3. Implicit targets. All four spells take "entries" in an area, which without a condition is every unit in reach
--    (Darwin, the controller, pets): the bolt reaches fire runes only (the script keeps the ones the controller picked);
--    the strike (damage and mark), its flames and Fire Dancing take players only.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (66194,66190,71233,66212);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,66194,0,0,31,0,3,34773,0,0,'Activation Trigger (fire rune bolt) - Fire Pillar Bunny'),
(13,3,66190,0,0,31,0,4,0,0,0,'Flame Strike (fire rune) - players'),
(13,1,71233,0,0,31,0,4,0,0,0,'Flame Strike flames (fire rune) - players'),
(13,1,66212,0,0,31,0,4,0,0,0,'Fire Dancing - players');

-- 4. Scripts.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (66194,66222,66190,71233,66212) AND `ScriptName` IN ('spell_azshara_activation_trigger','spell_azshara_fizzle','spell_azshara_flame_strike','spell_azshara_fire_rune_players','spell_azshara_trial_stack_credit');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(66194,'spell_azshara_activation_trigger'),
(66222,'spell_azshara_fizzle'),
(66190,'spell_azshara_flame_strike'),
(71233,'spell_azshara_fire_rune_players'),
(66212,'spell_azshara_fire_rune_players'),
(66212,'spell_azshara_trial_stack_credit');
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_fire_pillar_controller' WHERE `entry` = 34774;

-- 5. The fire platform's Image (36335): the six instruction lines as boss whispers.
DELETE FROM `creature_text` WHERE `CreatureID` = 36335 AND `GroupID` BETWEEN 0 AND 5;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 36335, `ID` - 50216, 0, `Text`, 42, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Image of Archmage Xylem - Trial of Fire instructions'
FROM `broadcast_text` WHERE `ID` BETWEEN 50216 AND 50221;

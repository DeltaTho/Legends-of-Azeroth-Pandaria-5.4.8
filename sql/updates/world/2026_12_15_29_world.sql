-- Azshara, quest 24479 The Trial of Shadow (and achievement 5547): the altar starts the shadows, Weeping Souls chase their
-- own player and die on the Shadow Runes. Ships with zone_azshara_b2.cpp (npc_azshara_weeping_soul and the spell scripts).
-- Sourced: touch the altar to begin; shadows break from under you and travel to a nearby portal, where a Weeping Soul
--          appears and chases you; lure them into the rune traps; a trapped soul gives a stack of Shadow Bait, a strike
--          takes one away, 20 complete the trial; runes take a few seconds to return (broadcast texts 50209-50214; Wowhead
--          24479 2010-07-08, 2010-09-28, 2010-11-27, 2010-12-05, 2011-01-05); spells 69872 -> 69863 -> 69881 -> 68233
--          (Weeping Soul 35913, 60 s, summon properties 66 "attack the summoner"), 68242, 69862 (dummy value = the credit
--          68651, which names 69863 to remove), 69884 -> 69883 in the DBC.
-- Ours:    at most twelve souls per player, the first five one every 4 s and then one every 2 s ("two or three up at
--          first", "before they start spawning faster", 14-20 gathered by a mounted 85: Wowhead 24479 2010-07-08,
--          2010-12-04, 2010-12-05); a soul lets go of a flying player and walks back to its portal (2011-01-05,
--          2012-09-15); the rune returns after 5 s; only a soul sets a rune off (a player's step no
--          longer does); the altar's five lines and the arrival line are whispered by the platform's Image, one every 6 s;
--          the portal bunnies no longer wander (they were spawned with a 3 yd random walk).

-- 1. Weeping Souls are summoned (68233) at the portals: the eight statics stood exactly on the eight Shadow Portal
--    Bunnies, hostile and without a script.
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 311498 AND 311505;
DELETE FROM `creature` WHERE `guid` BETWEEN 311498 AND 311505 AND `id` = 35913;

-- 2. The Shadow Portal Bunnies stand still.
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `id` = 36345 AND `map` = 1 AND `areaId` = 4800;

-- 3. Shadow Rune 195661: an unowned trap fires for players only, so no soul could ever spring one, and the player who
--    stepped on one was killed by its Soul Consumption (instant kill of the trap's "enemies" within 2 yd). Radius 0: the
--    rune no longer fires by itself (GameObject.cpp, trap branch); the Weeping Soul's script sets it off. Back after 5 s.
UPDATE `gameobject_template` SET `Data2` = 0 WHERE `entry` = 195661;
UPDATE `gameobject` SET `spawntimesecs` = 5 WHERE `id` = 195661 AND `map` = 1 AND `areaId` = 4800;

-- 4. Soul Consumption kills Weeping Souls only (the script picks them; this row keeps anything else out in any case).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 68242;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,1,68242,0,0,31,0,3,35913,0,0,'Soul Consumption (Shadow Rune) - only Weeping Soul');

-- 4b. Consume Shadow (69883, the proc of a soul's melee hit) is a script effect on any unit target, which the core takes
--     for a positive spell and so casts on the soul itself: no strike ever cost a stack. Marked as having a negative
--     effect, it goes to the soul's victim (Unit::HandleProcTriggerSpell). Under the Looming Shadow (69863) has no
--     duration and was saved: a relog on the platform resumed the trial without the altar. Not saved.
DELETE FROM `spell_custom_attribute` WHERE `spell` IN (69883,69863);
INSERT INTO `spell_custom_attribute` (`spell`,`attribute`,`comment`) VALUES
(69883,'SPELL_ATTR0_CU_HAS_NEGATIVE_EFFECT','Consume Shadow (Weeping Soul) - cast on the victim of the strike'),
(69863,'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB','Under the Looming Shadow - the altar starts the trial, not a login');

-- 5. Scripts.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (69863,69881,68242,69862,69883,68651) AND `ScriptName` IN ('spell_azshara_consume_shadow','spell_azshara_shadow_puzzle_credit','spell_azshara_soul_consumption','spell_azshara_summon_weeping_soul_missile','spell_azshara_trial_stack_credit','spell_azshara_under_the_looming_shadow');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(69863,'spell_azshara_under_the_looming_shadow'),
(69881,'spell_azshara_summon_weeping_soul_missile'),
(68242,'spell_azshara_soul_consumption'),
(69862,'spell_azshara_trial_stack_credit'),
(69883,'spell_azshara_consume_shadow'),
(68651,'spell_azshara_shadow_puzzle_credit');
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_weeping_soul' WHERE `entry` = 35913;

-- 6. The shadow platform's Image (36337): group 0 on arrival ("touch the altar"), groups 1-5 at the altar, boss whispers.
DELETE FROM `creature_text` WHERE `CreatureID` = 36337 AND `GroupID` BETWEEN 0 AND 5;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 36337, `ID` - 50209, 0, `Text`, 42, 0, 100, 0, 0, 0, 0, `ID`, 0, 'Image of Archmage Xylem - Trial of Shadow instructions'
FROM `broadcast_text` WHERE `ID` BETWEEN 50209 AND 50214;

-- Azshara, Still Beating Heart (14487) and Shore Leave (24449): the Heart of Arkkoroc is carried on the back, and the
-- carrying ends when the Heart is handed over. Needs the worldserver that has spell_azshara_heart_of_arkkoroc,
-- npc_azshara_heart_of_arkkoroc and player_azshara_heart_login (zone_azshara_c1.cpp).
-- Before: item 49642 casts 69437 "Heart of Arkkoroc" on the player when it is stored (item spell trigger 7: looted
-- from the object at the statue, or handed out as Shore Leave's start item). 69437 gives the player vehicle 557, whose
-- one seat nothing filled: no Heart was to be seen. The aura then stayed after the Heart was handed in, until the
-- player left Azshara: only auras of item spell trigger 5 are removed with their item.
-- Sourced: Wowhead 14487 2011-08-23 [+6] ("You can't carry it around on your back wherever you go ... It'll disappear
-- as soon as you leave the area"). Inferred: that the passenger is creature 36854 "Heart of Arkkoroc" (the Heart's
-- model, not selectable, summoned by no spell, spawned by neither TDB). Ours: ending the carry at the hand-in by SmartAI
-- (69440 "Carry Heart of Arkkoroc Cancel" exists for it but nothing in any source casts it).

-- 1. The AuraScript seats the Heart on the player; the Heart's own script keeps it only while it rides a player who
--    has the item.
DELETE FROM `spell_script_names` WHERE `spell_id` = 69437;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(69437, 'spell_azshara_heart_of_arkkoroc');
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_heart_of_arkkoroc' WHERE `entry` = 36854;

-- 2. Captain Tork 36745 ends the carry when Still Beating Heart is rewarded (Shore Leave's start item brings it back
--    at the accept), Uncle Bedlam 36959 when Shore Leave is rewarded. Neither had an AI or a script.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (36745, 36959);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (36745, 36959) AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
    `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`,
    `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`,
    `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(36745, 0, 0, 0, 20, 0, 100, 0, 14487, 0, 0, 0, 0, 28, 69437, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0,
    'Captain Tork - On Still Beating Heart rewarded - Remove the Heart of Arkkoroc carry aura from the invoker'),
(36959, 0, 0, 0, 20, 0, 100, 0, 24449, 0, 0, 0, 0, 28, 69437, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0,
    'Uncle Bedlam - On Shore Leave rewarded - Remove the Heart of Arkkoroc carry aura from the invoker');

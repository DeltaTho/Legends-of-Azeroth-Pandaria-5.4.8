-- Azshara, quest 14249 Shear Will: Will Robotronic can be seen, speaks at the turn-in and changes into his Ironfeather set.
--
-- 1. The two Wills stand on the same spot of the camp platform (area 4834 Ruins of Nordressa):
--      35648 (Generic Quest Invisibility 1 49414: type 7) gives and ends 14249;
--      37151 (model 30540, the Ironfeather look; Generic Quest Invisibility 2 49415: type 8) is Will afterwards.
--    Nothing gave either detection, so Will was invisible to everyone and the quest could not be taken.
--    DBC: 69949 See Quest Invis 1 (type 7, 1000) and 69948 See Quest Invis 2 (type 8, 1000) can be cast in area 4834
--    only; the quest's reward spell 69950 force-casts 69948 and names 69949 in a script effect.
--    Ours (no TDB has spell_area rows for them; built from that design): 69949 for every player who can be given the
--    errand, until 14249 is rewarded; 69948 from then on. quest_end_status 43 = none, complete, in progress, failed.
--    Will is the quest's giver, so the row cannot wait for the quest to be in the log; the quest has no prerequisite
--    (no quest_template_addon row), so what limits it is its races: racemask 33555378 = quest_template.AllowableRaces
--    (orc, undead, tauren, troll, goblin, blood elf, Horde pandaren). The Alliance sees no Will.
--    Section E writes neither row (gate\consistency.md ruling 7).
DELETE FROM `spell_area` WHERE `spell` IN (69949, 69948) AND `area` = 4834;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(69949, 4834, 0,     14249, 0, 33555378, 2, 1, 0,  43),
(69948, 4834, 14249, 0,     0, 0,        2, 1, 64, 0);

-- 37151 npcflag 2 as both TDBs (it starts and ends no quest; no marker shows).
UPDATE `creature_template` SET `npcflag` = 2 WHERE `entry` = 37151;

-- 2. "Ooooh... looking sexy!" at the turn-in (wiki notes "upon completion"; broadcast_text 36940). Ours: who says it and
--    to whom. By the time the reward event runs the player's detection has already changed (Player::RewardQuest:
--    reward spell, area auras, then the script hook), so the old Will 35648 is hidden from him. 35648's SmartAI therefore
--    lets the Will the player now sees, 37151 on the same spot, say it, to the rewarded player only (TextRange 5):
--    other players in the ruins see only one of the two Wills.
DELETE FROM `creature_text` WHERE `CreatureID` IN (35648, 37151);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(37151, 0, 0, 'Ooooh... looking sexy!', 12, 0, 100, 0, 0, 0, 0, 36940, 5, 'Will Robotronic (Ironfeather) - 14249 Shear Will rewarded');

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35648;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35648 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35648, 0, 0, 0, 20, 0, 100, 0, 14249, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 37151, 10, 0, 0, 0, 0, 0, 0, 'Will Robotronic - On Quest ''Shear Will'' Rewarded - Will Robotronic 37151 Says Line 0 (to the player)');

-- 3. Ironfeathers: "every hippogryph drops 5-12" (Wowhead 2010-11-28, after the beta's one per kill). The 81 % / 68 %
--    here are Wowhead rates and no TDB has rows; rule for uncertain rates: the less grindy value. The 5-12 stack stays.
UPDATE `creature_loot_template` SET `ChanceOrQuestChance` = -100 WHERE `entry` IN (6375, 6377) AND `item` = 49068;

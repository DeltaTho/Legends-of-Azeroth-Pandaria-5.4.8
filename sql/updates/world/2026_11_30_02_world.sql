-- Ashenvale, 13798 Rain of Destruction: the Imp Disguise is put on, and with it the player enters the attack state of
-- Splintertree (2026_11_30_00). Dossier A F-A1 / A_04 = dossier B B-5, and B's A-req-3 (plan.md S1).
-- The contract with S2 (2026_11_30_13 / _14): the reward's 64118 Cancel Imp Disguise removes 63704 through
-- spell_linked_spell, and Throw Accursed Ore 64074 needs the caster to wear 63704.
--
-- Sourced: "On receiving the quest Durak will turn you into an Imp" (comment 2010-07-09; quest text "I will transform you
--   into an imp"); "be sure to remain in imp disguise to turn in the quest to Durak" (wiki); the disguise ends on leaving
--   Splintertree (comments 2010-08, 2011-04-05; the DBC limits 63704 to AreaGroup 1403 = 4693 Splintertree Mine + 431
--   Splintertree Post); objective text "Speak with Durak to reapply Imp Disguise"; BT 33970 "Durak, I have lost my
--   disguise!".
-- Ours: delivering it by spell_area autocast and not by a cast of Durak's. One mechanism covers accept (aura on), leaving
--   Splintertree (off), coming back with the quest (on again, where retail made the player speak with Durak), resurrection
--   in the area (Player::ResurrectPlayer -> UpdateZone -> UpdateAreaDependentAuras), abandon and reward (off).
--   quest_start_status 10 = incomplete | complete. The gossip option stays as the sourced way back for any case the
--   autocast misses: it shows only with 13798 in the log and no disguise - which is also the only time a player with the
--   quest sees Durak 33760 (phaseMask 1) at all.

-- 1. The grant.
DELETE FROM `spell_area` WHERE `spell` = 63704 AND `area` IN (431, 4693);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(63704, 431,  13798, 0, 0, 0, 2, 1, 10, 0),
(63704, 4693, 13798, 0, 0, 0, 2, 1, 10, 0);

-- 2. Durak 33760 (menu 10396): "Durak, I have lost my disguise!" -> the player casts Imp Disguise on himself.
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 10396 AND `OptionID` = 1;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`, `OptionType`, `OptionNpcflag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(10396, 1, 0, 'Durak, I have lost my disguise!', 33970, 1, 1, 0, 0, 0, 0, '', 0, 0);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10396 AND `SourceEntry` = 1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 10396, 1, 0, 0, 47, 0, 13798, 10, 0, 0, 0, 0, '', 'Durak - lost disguise option while Rain of Destruction is incomplete or complete'),
(15, 10396, 1, 0, 0, 1,  0, 63704, 0,  0, 1, 0, 0, '', 'Durak - lost disguise option only without Imp Disguise');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 33760 AND `source_type` = 0 AND `id` IN (4, 5);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(33760, 0, 4, 5, 62, 0, 100, 0, 10396, 1, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Durak - On Gossip Option 1 Selected - Close Gossip'),
(33760, 0, 5, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 85, 63704, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Durak - Linked - Invoker Cast Imp Disguise');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 33760;

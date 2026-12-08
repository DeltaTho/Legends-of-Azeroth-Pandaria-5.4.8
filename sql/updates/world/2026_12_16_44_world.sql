-- Azshara, the Gob Squad of the Ruins of Eldarath (Extermination 14480, Head of the Snake 14484, Ticker Required 14485,
-- Handling the Goods 14486, Still Beating Heart 14487): the Gob Squad Flare 69310 calls Grit, Patch, Newt, Volt and
-- Ticker. C++ in zone_azshara_c2.cpp.
-- Sourced: the flare and the five summons (5.4.8 spell data), menu 12253 with its two options (both TDBs), the
-- broadcast texts and Patch's / Ticker's / Newt's lines (wiki, Wowhead quote list of 36780).
-- Ours: who says which of the unassigned lines 36681-36703, and that a squad member answers the hand gestures with one
-- of 36927-36935.
-- Ours: the fight lines (groups 0-2) reach the squad's owner alone (TextRange 5), so that several squads in the ruins
-- do not talk into everybody's chat; the landing, runestone and gesture lines are ordinary says. Ticker's group 7 is
-- ours (no broadcast text): an emote that tells the owner alone that Ticker is dead while Ticker Required is open.

-- 1. Scripts
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_azshara_gob_squad_member' WHERE `entry` IN (36750, 36780, 36781, 36782, 36783);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (69310, 69555);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(69310, 'spell_azshara_gob_squad_flare'),
(69555, 'spell_azshara_gob_squad_heartbeat');

-- 2. Patch 36780 opens menu 12253 ("$G Sir.:Ma'am.;" / "Dismissed!" / "<Make a series of complicated hand gestures.>").
-- The menu's options had OptionNpcflag 0, which Player::PrepareGossipMenu never shows. The menu is shared with the Patch
-- of Twilight Highlands (47374): each option gets a condition on the creature that is talked to (ConditionTarget 1 = the
-- gossip source, entry 36780), so 47374 shows exactly what it showed before: the text and no option.
UPDATE `creature_template` SET `gossip_menu_id` = 12253 WHERE `entry` = 36780;
UPDATE `gossip_menu_option` SET `OptionNpcflag` = 1 WHERE `MenuID` = 12253 AND `OptionID` IN (0, 1);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 12253 AND `SourceEntry` IN (0, 1);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorType`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 12253, 0, 0, 0, 31, 1, 3, 36780, 0, 0, 0, 0, '', 'Gossip option "Dismissed!" - only on Patch 36780 of the Gob Squad (not on 47374)'),
(15, 12253, 1, 0, 0, 31, 1, 3, 36780, 0, 0, 0, 0, '', 'Gossip option "<Make a series of complicated hand gestures.>" - only on Patch 36780 of the Gob Squad (not on 47374)');

-- 3. Lines. Groups 0 (enemy spotted), 1 (kill), 2 (hurt), all three to the owner only, and 3 (answer to the hand
-- gestures) exist for all five.
DELETE FROM `creature_text` WHERE `CreatureID` IN (36750, 36780, 36781, 36782, 36783);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
-- Patch
(36780, 0, 0, 'Target sighted.', 12, 0, 100, 0, 0, 0, 0, 36680, 5, 'Patch - enemy spotted'),
(36780, 1, 0, 'Hostile down.', 12, 0, 100, 0, 0, 0, 0, 36694, 5, 'Patch - kill'),
(36780, 1, 1, 'Enemy down.', 12, 0, 100, 0, 0, 0, 0, 36702, 5, 'Patch - kill'),
(36780, 2, 0, 'Medic!', 12, 0, 100, 0, 0, 0, 0, 36689, 5, 'Patch - hurt'),
(36780, 3, 0, 'What the heck was that?', 12, 0, 100, 6, 0, 0, 0, 36927, 0, 'Patch - hand gestures'),
(36780, 3, 1, '%s looks confused.', 16, 0, 100, 0, 0, 0, 0, 36930, 0, 'Patch - hand gestures'),
(36780, 3, 2, 'Now that''s just rude...', 12, 0, 100, 0, 0, 0, 0, 36932, 0, 'Patch - hand gestures'),
(36780, 3, 3, 'Sir, I think the explosions and gunfire gave us away. You don''t have to use hand signals.', 12, 0, 100, 0, 0, 0, 0, 36935, 0, 'Patch - hand gestures'),
(36780, 4, 0, 'Gob Squad reporting.', 12, 0, 100, 66, 0, 0, 0, 36690, 0, 'Patch - landed'),
(36780, 4, 1, 'We''ve got your back.', 12, 0, 100, 0, 0, 0, 0, 36691, 0, 'Patch - landed'),
(36780, 5, 0, 'Ticker, blow this thing.', 12, 0, 100, 0, 0, 0, 0, 36713, 0, 'Patch - runestone order'),
(36780, 6, 0, 'Lead the way.', 12, 0, 100, 0, 0, 0, 0, 36692, 0, 'Patch - runestone done'),
(36780, 6, 1, 'Awaiting your orders.', 12, 0, 100, 0, 0, 0, 0, 36693, 0, 'Patch - runestone done'),
-- Newt (the lines with a female text only)
(36782, 0, 0, 'Enemy here.', 12, 0, 100, 0, 0, 0, 0, 36684, 5, 'Newt - enemy spotted'),
(36782, 0, 1, 'Hostile ahead.', 12, 0, 100, 0, 0, 0, 0, 36683, 5, 'Newt - enemy spotted'),
(36782, 1, 0, 'Target down.', 12, 0, 100, 0, 0, 0, 0, 36698, 5, 'Newt - kill'),
(36782, 1, 1, 'By a girl. Ouch.', 12, 0, 100, 0, 0, 0, 0, 36699, 5, 'Newt - kill'),
(36782, 2, 0, 'Medic!', 12, 0, 100, 0, 0, 0, 0, 36689, 5, 'Newt - hurt'),
(36782, 3, 0, 'Was that... Yoga?', 12, 0, 100, 6, 0, 0, 0, 36928, 0, 'Newt - hand gestures'),
(36782, 3, 1, 'You want me to steal third?', 12, 0, 100, 6, 0, 0, 0, 36929, 0, 'Newt - hand gestures'),
-- Grit
(36783, 0, 0, '12 o''clock.', 12, 0, 100, 0, 0, 0, 0, 36681, 5, 'Grit - enemy spotted'),
(36783, 0, 1, 'Spotted.', 12, 0, 100, 0, 0, 0, 0, 36682, 5, 'Grit - enemy spotted'),
(36783, 1, 0, 'Headshot!', 12, 0, 100, 0, 0, 0, 0, 36703, 5, 'Grit - kill'),
(36783, 1, 1, 'That''s for looking at me funny.', 12, 0, 100, 0, 0, 0, 0, 36695, 5, 'Grit - kill'),
(36783, 2, 0, 'Medic!', 12, 0, 100, 0, 0, 0, 0, 36689, 5, 'Grit - hurt'),
(36783, 3, 0, 'What did you just call my mother?', 12, 0, 100, 6, 0, 0, 0, 36931, 0, 'Grit - hand gestures'),
(36783, 3, 1, '%s looks confused.', 16, 0, 100, 0, 0, 0, 0, 36930, 0, 'Grit - hand gestures'),
-- Volt
(36781, 0, 0, 'Anyone up for a barbeque?', 12, 0, 100, 0, 0, 0, 0, 36687, 5, 'Volt - enemy spotted'),
(36781, 0, 1, 'Turnin'' up the heat!', 12, 0, 100, 0, 0, 0, 0, 36688, 5, 'Volt - enemy spotted'),
(36781, 1, 0, 'Roasted.', 12, 0, 100, 0, 0, 0, 0, 36696, 5, 'Volt - kill'),
(36781, 1, 1, 'I''m melting... melting!', 12, 0, 100, 0, 0, 0, 0, 36697, 5, 'Volt - kill'),
(36781, 2, 0, 'Medic!', 12, 0, 100, 0, 0, 0, 0, 36689, 5, 'Volt - hurt'),
(36781, 3, 0, 'Leading under the influence...', 12, 0, 100, 0, 0, 0, 0, 36933, 0, 'Volt - hand gestures'),
(36781, 3, 1, '%s looks confused.', 16, 0, 100, 0, 0, 0, 0, 36930, 0, 'Volt - hand gestures'),
-- Ticker
(36750, 0, 0, 'Meatbag spotted.', 12, 0, 100, 0, 0, 0, 0, 36700, 5, 'Ticker - enemy spotted'),
(36750, 0, 1, 'Incoming.', 12, 0, 100, 0, 0, 0, 0, 36701, 5, 'Ticker - enemy spotted'),
(36750, 1, 0, 'Messy.', 12, 0, 100, 0, 0, 0, 0, 36685, 5, 'Ticker - kill'),
(36750, 1, 1, 'BOOM!', 12, 0, 100, 0, 0, 0, 0, 36686, 5, 'Ticker - kill'),
(36750, 2, 0, 'Medic!', 12, 0, 100, 0, 0, 0, 0, 36689, 5, 'Ticker - hurt'),
(36750, 3, 0, 'I don''t think that''s physically possible, sir.', 12, 0, 100, 0, 0, 0, 0, 36934, 0, 'Ticker - hand gestures'),
(36750, 3, 1, '%s looks confused.', 16, 0, 100, 0, 0, 0, 0, 36930, 0, 'Ticker - hand gestures'),
(36750, 4, 0, 'On it.', 12, 0, 100, 0, 0, 0, 0, 36710, 0, 'Ticker - runestone, starts'),
(36750, 5, 0, 'Almost done.', 12, 0, 100, 0, 0, 0, 0, 36711, 0, 'Ticker - runestone, half way'),
(36750, 6, 0, 'It''s set. Get clear!', 12, 0, 100, 0, 0, 0, 0, 36712, 0, 'Ticker - runestone, charge set'),
(36750, 7, 0, '%s is down. Signal the Gob Squad again to bring him back.', 16, 0, 100, 0, 0, 0, 0, 0, 5, 'Ticker - dead while Ticker Required is open (ours, owner only)');

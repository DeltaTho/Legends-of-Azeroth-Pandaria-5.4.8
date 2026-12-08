-- Azshara, The Blackmaw Doublecross (14435): Ungarl 36618's negotiation, his yell and his attack.
-- Before: menu 10828's text 15015 was "Missing npc_text" with BroadcastTextID 0, its one option "What's that smell?"
-- credited at once and closed; the sniffed reply menus 10829 (text 15016) and 10831 (text 15020) existed with the same
-- missing texts and no options; Ungarl said nothing and did not fight.
-- Sourced:
--   * the texts: broadcast_text 36560-36576 (5.4.8 client data), in the order of the talk;
--   * the shape: Wowhead quest 14435 2010-11-27 [+51] ("read the stuff you can say to Ungarl, read his responses too"),
--     2013-01-15 [+28] note 7 ("the last statement on the first page went directly to the last page which includes
--     <yank out his belly button>. Be ready to defend yourself"), 2011-03-20 (gnomish overlords), 2011-06-21 (the
--     piercing); the dossier's reading of warcraft.wiki.gg Ungarl#Quotes (greeting, three lines, one of two replies, two
--     lines, "Your tone enrages me", three closing lines, attack);
--   * the yell: broadcast_text 36576 "Warriors - the Alliance filth have betrayed us! Slay them!";
--   * who is credited: 69064 Cancel Friend Aura, the spell Ungarl carried for this (cancel 69059 + credit 36625 for units
--     around the caster), is an area spell, so every player within 15 yd is credited and loses the disguise. Its two
--     script effects have no handler in this core, so the script does both itself and 69064 stays unused. 69064 names
--     only 69059; that the look goes too is from Wowhead 2011-05-19 ("he immediately started attacking me, and I lost the
--     disguise").
-- Ours: menu 10830 / npc_text 15017 for the second reply
-- (ids free, between the sniffed 10829 and 10831); credit on any closing line; yell as type 14; Ungarl attacks the
-- speaker; the night elf look (69054) ending with the friendship; his spawn time 30 s instead of 300, i.e. back 60-90 s
-- after he dies with the corpse time (a waiting player's disguise lasts 5 min; no TDB spawns him at all).
-- The reply each first-page line gets is read from the broadcast ids, which run greeting 36560, line 36561, reply 36562,
-- line 36563, reply 36564, line 36565 (no reply follows it), and note 7 confirms the third.

-- 1. Page texts.
UPDATE `npc_text` n JOIN `broadcast_text` b ON b.`ID` = 36560
   SET n.`text0_0` = b.`Text`, n.`text0_1` = b.`Text1`, n.`BroadcastTextID0` = 36560, n.`lang0` = 0, n.`Probability0` = 1
 WHERE n.`ID` = 15015;   -- 10828 "Welcome, ally. We have much to discuss..."
UPDATE `npc_text` n JOIN `broadcast_text` b ON b.`ID` = 36562
   SET n.`text0_0` = b.`Text`, n.`text0_1` = b.`Text1`, n.`BroadcastTextID0` = 36562, n.`lang0` = 0, n.`Probability0` = 1
 WHERE n.`ID` = 15016;   -- 10829 "What tactic is this that you come into my home and start barking demands of my people?"
UPDATE `npc_text` n JOIN `broadcast_text` b ON b.`ID` = 36572
   SET n.`text0_0` = b.`Text`, n.`text0_1` = b.`Text1`, n.`BroadcastTextID0` = 36572, n.`lang0` = 0, n.`Probability0` = 1
 WHERE n.`ID` = 15020;   -- 10831 "Your tone enrages me, outsider..."
DELETE FROM `npc_text` WHERE `ID` = 15017;
INSERT INTO `npc_text` (`ID`,`text0_0`,`text0_1`,`BroadcastTextID0`,`lang0`,`Probability0`,`VerifiedBuild`)
SELECT 15017, b.`Text`, b.`Text1`, 36564, 0, 1, 0 FROM `broadcast_text` b WHERE b.`ID` = 36564;   -- 10830 "What? We negotiate in good faith and you come to me with insults?"
DELETE FROM `gossip_menu` WHERE `MenuID` = 10830;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`,`VerifiedBuild`) VALUES (10830, 15017, 0);

-- 2. Options. The closing lines have no ActionMenuID: the script ends the talk.
DELETE FROM `gossip_menu_option` WHERE `MenuID` IN (10828, 10829, 10830, 10831);
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,
  `OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`)
SELECT v.m, v.o, 0, b.`Text`, v.bt, 1, 1, v.nxt, 0, 0, 0, NULL, 0, 0
FROM (SELECT 10828 m, 0 o, 36561 bt, 10829 nxt UNION ALL   -- "Not so fast, bearface. First I need a foot-rub."
      SELECT 10828, 1, 36563, 10830 UNION ALL              -- "What's that smell? Is that you? Seriously."
      SELECT 10828, 2, 36565, 10831 UNION ALL              -- "The Alliance demands a delivery of fresh baby..." (straight to the last page)
      SELECT 10829, 0, 36570, 10831 UNION ALL              -- "You'd better get used to it, jerkyloins..."
      SELECT 10829, 1, 36571, 10831 UNION ALL              -- "Shut it, hair-vomit! ... your gnomish overlords!!"
      SELECT 10830, 0, 36570, 10831 UNION ALL
      SELECT 10830, 1, 36571, 10831 UNION ALL
      SELECT 10831, 0, 36573, 0 UNION ALL                  -- "...the jackbooted Alliance death squads!"
      SELECT 10831, 1, 36574, 0 UNION ALL                  -- "...Blah blah my people bathe in our own filth."
      SELECT 10831, 2, 36575, 0) v                         -- "<Yank out his belly piercing.>"
JOIN `broadcast_text` b ON b.`ID` = v.bt;

--    First-page lines only while disguised (the old option had the same rule).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` IN (10828, 10829, 10830, 10831);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10828,0,0,0,1,0,69059,0,0,0,0,0,'','Ungarl - line shown to a player with Friend of the Blackmaw'),
(15,10828,1,0,0,1,0,69059,0,0,0,0,0,'','Ungarl - line shown to a player with Friend of the Blackmaw'),
(15,10828,2,0,0,1,0,69059,0,0,0,0,0,'','Ungarl - line shown to a player with Friend of the Blackmaw');

-- 3. The yell.
DELETE FROM `creature_text` WHERE `CreatureID` = 36618;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,
  `SoundType`,`BroadcastTextId`,`TextRange`,`comment`)
SELECT 36618, 0, 0, b.`Text`, 14, 0, 100, 0, 0, 0, 0, 36576, 0, 'Ungarl - negotiations sabotaged' FROM `broadcast_text` b WHERE b.`ID` = 36576;

-- 4. Any closing line: close, credit 36625, drop Friend of the Blackmaw (the Blackmaw are hostile again) and the
--    Ambassador Disguise look, yell, attack.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36618;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36618 AND `source_type` = 0 AND `id` BETWEEN 0 AND 8;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
  `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,
  `action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,
  `target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36618,0,0,3,62,0,100,0,10831,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ungarl - On Gossip Select 10831/0 - Close Gossip'),
(36618,0,1,3,62,0,100,0,10831,1,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ungarl - On Gossip Select 10831/1 - Close Gossip'),
(36618,0,2,3,62,0,100,0,10831,2,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ungarl - On Gossip Select 10831/2 - Close Gossip'),
(36618,0,3,4,61,0,100,0,0,0,0,0,0,33,36625,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ungarl - Linked - Quest Credit Negotiations Sabotaged (speaker)'),
(36618,0,4,5,61,0,100,0,0,0,0,0,0,33,36625,0,0,0,0,0,17,0,15,0,0,0,0,0,0,'Ungarl - Linked - Quest Credit Negotiations Sabotaged (players within 15 yd, as 69064)'),
(36618,0,5,6,61,0,100,0,0,0,0,0,0,28,69059,0,0,0,0,0,17,0,15,0,0,0,0,0,0,'Ungarl - Linked - Remove Friend of the Blackmaw (players within 15 yd, as 69064)'),
(36618,0,6,7,61,0,100,0,0,0,0,0,0,28,69054,0,0,0,0,0,17,0,15,0,0,0,0,0,0,'Ungarl - Linked - Remove Ambassador Disguise (players within 15 yd)'),
(36618,0,7,8,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ungarl - Linked - Yell Line 0'),
(36618,0,8,0,61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ungarl - Linked - Attack the speaker');

-- 5. Spawn time (ours): back 60-90 s after he dies (corpse time included).
UPDATE `creature` SET `spawntimesecs` = 30 WHERE `id` = 36618;

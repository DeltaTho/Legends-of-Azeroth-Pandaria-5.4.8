-- Azshara, Secret Lab: the Fireliminator X-21 (item 49132, spell 68283 Extinguish; quests 14308 and 14310).
-- Section B4, dossier B05-secret-lab (14308 claims 6-7, 14310 claim 3).
-- Already right from the DBC, no rows: Azshara only, 1 s cast that moving cancels, must face, every unit within 10 yd
-- of a point 10 yd ahead.
--
-- 1. "Requires Opposable Thumbs" in animal forms. Sourced: Wowhead 2010-11-24 [+51], 2011-05-12 [+20], 2011-03-11
--    [+27] (cat, bear, travel, aquatic, flight, ghost wolf refuse it), 2010-11-25 reply (tree form works).
--    SPELL_FAILED_CUSTOM_ERROR 184 with SPELL_CUSTOM_ERROR_REQUIRE_OPPOSABLE_THUMBS 112 (Spell.cpp reads ErrorType and
--    ErrorTextId of the failed source-17 condition).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceGroup` = 0 AND `SourceEntry` = 68283;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,68283,0,0,1,0,768,0,0,1,184,112,'','Fireliminator: not in Cat Form (Requires Opposable Thumbs)'),
(17,0,68283,0,0,1,0,5487,0,0,1,184,112,'','Fireliminator: not in Bear Form'),
(17,0,68283,0,0,1,0,783,0,0,1,184,112,'','Fireliminator: not in Travel Form'),
(17,0,68283,0,0,1,0,1066,0,0,1,184,112,'','Fireliminator: not in Aquatic Form'),
(17,0,68283,0,0,1,0,33943,0,0,1,184,112,'','Fireliminator: not in Flight Form'),
(17,0,68283,0,0,1,0,40120,0,0,1,184,112,'','Fireliminator: not in Swift Flight Form'),
(17,0,68283,0,0,1,0,2645,0,0,1,184,112,'','Fireliminator: not in Ghost Wolf');

-- 2. The backpack. Sourced: players wear a Fireliminator backpack on these quests and lose it on logout or on leaving
--    Azshara (Wowhead 2012-03-04, 2012-02-07); the 12.1 TDB flags 14308 "player cast on accept" without naming the spell.
--    Inferred, not sourced by id: 69635 Fire Extinguisher Aura, the only extinguisher aura of 5.4.8, permanent and
--    limited to Azshara by its AreaGroup (the core takes it off outside); it does not outlast death either.
--    Ours: two spell_area autocast rows. The player wears it in Azshara (zone 16) while 14308 or 14310 is in his log,
--    in progress or complete (QUEST_STATUS mask 8 + 2 = 10): from the accept to the turn-in of each, and not after
--    14308 for a player who does not take 14310. The core casts it when the quest state changes
--    (Player::SendQuestUpdate, called by AddQuest and RewardQuest, runs UpdateZoneDependentAuras), on entering the
--    zone, at login and at resurrection, and takes it off once no row fits (SpellInfo::CheckLocation in
--    UpdateAreaDependentAuras) - so it also comes back after a death, a relog or a trip out of Azshara, which retail
--    did not do, and a quest taken before this change or shared by a party member has it too.
DELETE FROM `spell_area` WHERE `spell` = 69635;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(69635,16,14308,0,0,0,2,1,10,11),
(69635,16,14310,0,0,0,2,1,10,11);

-- 3. A lost Fireliminator. Both quests say "See Assistant Greely ... if you lose your Fireliminator", and the item is an
--    objective of both. Sourced: broadcast_text 50759 "So I uh, lost my Fireliminator X-21. Can I get a new one?", the
--    only gossip line of 5.4.8 that names it. Ours: it is option 1 of Greely's menu 10797 (option 0 is the shrink of
--    quest 14388, section B6's, not touched), shown to a player who has 14308 or 14310 in the log and no Fireliminator
--    in bags or bank, and she hands one over. Assistant Greely 36077: SmartAI ids 3-4 are this section's (B6 has 0-2).
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 10797 AND `OptionID` = 1;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(10797,1,0,'So I uh, lost my Fireliminator X-21. Can I get a new one?',50759,1,1,0,0,0,0,NULL,0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10797 AND `SourceEntry` = 1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10797,1,0,0,47,0,14308,10,0,0,0,0,'','Greely option new Fireliminator - When Science Attacks in the log'),
(15,10797,1,0,0,2,0,49132,1,1,1,0,0,'','Greely option new Fireliminator - none in bags or bank'),
(15,10797,1,0,1,47,0,14310,10,0,0,0,0,'','Greely option new Fireliminator - or Segmentation Fault in the log'),
(15,10797,1,0,1,2,0,49132,1,1,1,0,0,'','Greely option new Fireliminator - none in bags or bank');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36077;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36077 AND `source_type` = 0 AND `id` IN (3,4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36077,0,3,4,62,0,100,0,10797,1,0,0,0,56,49132,1,0,0,0,0,7,0,0,0,0,0,0,0,0,'Assistant Greely - On Gossip Select 10797/1 - Give a Fireliminator X-21'),
(36077,0,4,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Assistant Greely - Linked - Close Gossip');

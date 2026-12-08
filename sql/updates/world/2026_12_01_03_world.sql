-- Stonetalon Mountains (Horde), scope A: the Krom'gar ranks and the Krom'gar Quartermaster
-- Ranks: each rank is a dummy aura limited to zone 406 (AreaGroup 2606), cast once as the RewardDisplaySpell of its quest and
-- removed when the player leaves the zone; nothing put it back. Comments (2010-08, 2014-03-01): the rank aura shows again whenever
-- you enter Stonetalon, and the last rank (General) stays after the chain. One rank at a time: each ends when the next is rewarded.
-- quest_end_status 11 = allowed while quest_end is none / complete / incomplete (SpellArea::IsFitToRequirements).
-- Ranks 3-5 belong to quests of scopes C (26058), D (26073) and E (26101); the ladder is drafted here in one piece.
DELETE FROM `spell_area` WHERE `spell` IN (77851,78054,78306,78346,78529) AND `area`=406;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
-- Grunt, Sergeant, Legionnaire, Champion, General
(77851,406,25945,26004,0,0,2,1,64,11),
(78054,406,26004,26058,0,0,2,1,64,11),
(78306,406,26058,26073,0,0,2,1,64,11),
(78346,406,26073,26101,0,0,2,1,64,11),
(78529,406,26101,0,0,0,2,1,64,0);
-- Quartermaster 42028: his menu 12268 has no vendor option, so nothing can be bought (both TDBs have it; broadcast text 47622).
DELETE FROM `gossip_menu_option` WHERE `MenuID`=12268 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(12268,0,1,'Show me your wares, quartermaster.',47622,3,128,0,0,0,0,NULL,0,0);
-- His wares follow the rank (28084 text: 'The availability of what I sell depends upon your rank'; comment 2011-07-03 [+80]:
-- Sergeant boots, Legionnaire bracers, Champion shoulders, General helms) and need 28084 Might of the Krom'gar (comment 2011-04-09).
-- Gated on the quests, not on the auras: the rank is kept after the chain (comments 2010-12-02, 2014-04-19).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=23 AND `SourceGroup`=42028;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(23,42028,57472,0,0,8,0,28084,0,0,0,0,0,'','Krom''gar Quartermaster - item 57472 needs Might of the Krom''gar rewarded'),
(23,42028,57472,0,0,8,0,26004,0,0,0,0,0,'','Krom''gar Quartermaster - item 57472 needs rank Sergeant (quest 26004 rewarded)'),
(23,42028,57473,0,0,8,0,28084,0,0,0,0,0,'','Krom''gar Quartermaster - item 57473 needs Might of the Krom''gar rewarded'),
(23,42028,57473,0,0,8,0,26004,0,0,0,0,0,'','Krom''gar Quartermaster - item 57473 needs rank Sergeant (quest 26004 rewarded)'),
(23,42028,57474,0,0,8,0,28084,0,0,0,0,0,'','Krom''gar Quartermaster - item 57474 needs Might of the Krom''gar rewarded'),
(23,42028,57474,0,0,8,0,26004,0,0,0,0,0,'','Krom''gar Quartermaster - item 57474 needs rank Sergeant (quest 26004 rewarded)'),
(23,42028,57475,0,0,8,0,28084,0,0,0,0,0,'','Krom''gar Quartermaster - item 57475 needs Might of the Krom''gar rewarded'),
(23,42028,57475,0,0,8,0,26004,0,0,0,0,0,'','Krom''gar Quartermaster - item 57475 needs rank Sergeant (quest 26004 rewarded)'),
(23,42028,57476,0,0,8,0,28084,0,0,0,0,0,'','Krom''gar Quartermaster - item 57476 needs Might of the Krom''gar rewarded'),
(23,42028,57476,0,0,8,0,26004,0,0,0,0,0,'','Krom''gar Quartermaster - item 57476 needs rank Sergeant (quest 26004 rewarded)'),
(23,42028,57484,0,0,8,0,28084,0,0,0,0,0,'','Krom''gar Quartermaster - item 57484 needs Might of the Krom''gar rewarded'),
(23,42028,57484,0,0,8,0,26058,0,0,0,0,0,'','Krom''gar Quartermaster - item 57484 needs rank Legionnaire (quest 26058 rewarded)'),
(23,42028,57485,0,0,8,0,28084,0,0,0,0,0,'','Krom''gar Quartermaster - item 57485 needs Might of the Krom''gar rewarded'),
(23,42028,57485,0,0,8,0,26058,0,0,0,0,0,'','Krom''gar Quartermaster - item 57485 needs rank Legionnaire (quest 26058 rewarded)'),
(23,42028,57486,0,0,8,0,28084,0,0,0,0,0,'','Krom''gar Quartermaster - item 57486 needs Might of the Krom''gar rewarded'),
(23,42028,57486,0,0,8,0,26058,0,0,0,0,0,'','Krom''gar Quartermaster - item 57486 needs rank Legionnaire (quest 26058 rewarded)'),
(23,42028,57487,0,0,8,0,28084,0,0,0,0,0,'','Krom''gar Quartermaster - item 57487 needs Might of the Krom''gar rewarded'),
(23,42028,57487,0,0,8,0,26058,0,0,0,0,0,'','Krom''gar Quartermaster - item 57487 needs rank Legionnaire (quest 26058 rewarded)'),
(23,42028,57488,0,0,8,0,28084,0,0,0,0,0,'','Krom''gar Quartermaster - item 57488 needs Might of the Krom''gar rewarded'),
(23,42028,57488,0,0,8,0,26058,0,0,0,0,0,'','Krom''gar Quartermaster - item 57488 needs rank Legionnaire (quest 26058 rewarded)'),
(23,42028,57501,0,0,8,0,28084,0,0,0,0,0,'','Krom''gar Quartermaster - item 57501 needs Might of the Krom''gar rewarded'),
(23,42028,57501,0,0,8,0,26073,0,0,0,0,0,'','Krom''gar Quartermaster - item 57501 needs rank Champion (quest 26073 rewarded)'),
(23,42028,57502,0,0,8,0,28084,0,0,0,0,0,'','Krom''gar Quartermaster - item 57502 needs Might of the Krom''gar rewarded'),
(23,42028,57502,0,0,8,0,26073,0,0,0,0,0,'','Krom''gar Quartermaster - item 57502 needs rank Champion (quest 26073 rewarded)'),
(23,42028,57503,0,0,8,0,28084,0,0,0,0,0,'','Krom''gar Quartermaster - item 57503 needs Might of the Krom''gar rewarded'),
(23,42028,57503,0,0,8,0,26073,0,0,0,0,0,'','Krom''gar Quartermaster - item 57503 needs rank Champion (quest 26073 rewarded)'),
(23,42028,57504,0,0,8,0,28084,0,0,0,0,0,'','Krom''gar Quartermaster - item 57504 needs Might of the Krom''gar rewarded'),
(23,42028,57504,0,0,8,0,26073,0,0,0,0,0,'','Krom''gar Quartermaster - item 57504 needs rank Champion (quest 26073 rewarded)'),
(23,42028,57505,0,0,8,0,28084,0,0,0,0,0,'','Krom''gar Quartermaster - item 57505 needs Might of the Krom''gar rewarded'),
(23,42028,57505,0,0,8,0,26073,0,0,0,0,0,'','Krom''gar Quartermaster - item 57505 needs rank Champion (quest 26073 rewarded)'),
(23,42028,57513,0,0,8,0,28084,0,0,0,0,0,'','Krom''gar Quartermaster - item 57513 needs Might of the Krom''gar rewarded'),
(23,42028,57513,0,0,8,0,26101,0,0,0,0,0,'','Krom''gar Quartermaster - item 57513 needs rank General (quest 26101 rewarded)'),
(23,42028,57514,0,0,8,0,28084,0,0,0,0,0,'','Krom''gar Quartermaster - item 57514 needs Might of the Krom''gar rewarded'),
(23,42028,57514,0,0,8,0,26101,0,0,0,0,0,'','Krom''gar Quartermaster - item 57514 needs rank General (quest 26101 rewarded)'),
(23,42028,57515,0,0,8,0,28084,0,0,0,0,0,'','Krom''gar Quartermaster - item 57515 needs Might of the Krom''gar rewarded'),
(23,42028,57515,0,0,8,0,26101,0,0,0,0,0,'','Krom''gar Quartermaster - item 57515 needs rank General (quest 26101 rewarded)'),
(23,42028,57516,0,0,8,0,28084,0,0,0,0,0,'','Krom''gar Quartermaster - item 57516 needs Might of the Krom''gar rewarded'),
(23,42028,57516,0,0,8,0,26101,0,0,0,0,0,'','Krom''gar Quartermaster - item 57516 needs rank General (quest 26101 rewarded)'),
(23,42028,57517,0,0,8,0,28084,0,0,0,0,0,'','Krom''gar Quartermaster - item 57517 needs Might of the Krom''gar rewarded'),
(23,42028,57517,0,0,8,0,26101,0,0,0,0,0,'','Krom''gar Quartermaster - item 57517 needs rank General (quest 26101 rewarded)');

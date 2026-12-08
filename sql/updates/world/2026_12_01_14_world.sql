-- Stonetalon Mountains (Horde), scope B: 26028 Mr. D's Wild Ride - data half of the event (C++: zone_stonetalon_fortress.cpp).
-- What the player sees (sourced: wiki Notes; comments 2010-11-25 [+49], 2010-12-01 [+15], 2010-11-28 [+35], 2010-11-26 [+75]):
-- on accepting he drives Large Daddy (bar: Incinerate, Freezing Beam, Magnetic Pull, Magnetic Toss), Clarissa follows and
-- whispers; the beams hurt only the gnomes; leaving the robot sends it away, Clarissa's option puts him back in.
-- Accept: the player casts Summon Mr. D 78260 (FORCE_CAST -> Call Large Daddy 78256: summons vehicle 41954 with SummonProperties
-- 2947 (vehicle) and casts Control Large Daddy 78257 on it, which also summons the companion Clarissa 41984, SP 2946 personal
-- minipet). Quest flag 0x100000 (player casts SourceSpellID) is already set in mop and both TDBs; SourceSpellID was 0.
UPDATE `quest_template_addon` SET `SourceSpellID`=78260 WHERE `ID`=26028;
-- Call Large Daddy is TARGET_DEST_DB: no row in either TDB; ours = the broken Large Daddy 40909's sniffed spot (TDB both).
DELETE FROM `spell_target_position` WHERE `id`=78256 AND `effIndex`=0;
INSERT INTO `spell_target_position` (`id`,`effIndex`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(78256,0,1,876.604,4.12326,92.7581,3.47);
-- Large Daddy (vehicle 41954, VehicleId 847: seat 7937 driver, seats 7938-7942 the crusher arm): its four abilities
-- (Wowhead comment 2010-12-01 [+15]; quest page links spells 78176 78179 78180 78181), faction 29 as both TDBs.
-- Level 27 as both TDBs (mop had 1-1: a summoned vehicle keeps its template level, ~200 HP at Health_mod 5).
-- The faction is replaced by the driver's when summoned (Spell::EffectSummonType, SUMMON_CATEGORY_VEHICLE).
UPDATE `creature_template` SET `minlevel`=27, `maxlevel`=27, `faction`=29, `spell1`=78176, `spell2`=78179, `spell3`=78180, `spell4`=78181, `ScriptName`='npc_stonetalon_large_daddy' WHERE `entry`=41954;
-- Companion Clarissa 41984: a small script makes her follow her owner and whisper (she has no AI of her own).
UPDATE `creature_template` SET `ScriptName`='npc_stonetalon_clarissa_companion' WHERE `entry`=41984;
DELETE FROM `spell_script_names` WHERE `spell_id` IN (78257,78180,78181);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(78257,'spell_stonetalon_control_large_daddy'),
(78180,'spell_stonetalon_magnetic_pull'),
(78181,'spell_stonetalon_magnetic_toss');
-- Incinerate / Freezing Beam / Frozen Solid hit only the quest's gnomes ("do not damage normal mobs such as PvP guards",
-- comment 2010-12-01 [+15]; "useless on Cragjaw" 2011-11-13, 2012-07-24); Magnetic Pull grabs only Gnome Engineers
-- ("light metallic objects ... including Gnome Engineers"). Entries ours: the two objectives.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (78175,78178,78177,78180);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,78175,0,0,31,0,3,35334,0,0,0,0,'','Incinerate (Large Daddy) - Gnome Engineer'),
(13,1,78175,0,1,31,0,3,35203,0,0,0,0,'','Incinerate (Large Daddy) - Gnomebot Pounder'),
(13,7,78178,0,0,31,0,3,35334,0,0,0,0,'','Freezing Beam (Large Daddy) - Gnome Engineer'),
(13,7,78178,0,1,31,0,3,35203,0,0,0,0,'','Freezing Beam (Large Daddy) - Gnomebot Pounder'),
(13,1,78177,0,0,31,0,3,35334,0,0,0,0,'','Frozen Solid (Large Daddy) - Gnome Engineer'),
(13,1,78177,0,1,31,0,3,35203,0,0,0,0,'','Frozen Solid (Large Daddy) - Gnomebot Pounder'),
(13,3,78180,0,0,31,0,3,35334,0,0,0,0,'','Magnetic Pull (Large Daddy) - Gnome Engineer only');
-- Clarissa 40907: "Speak to Clarissa to return to the vehicle if you leave" (wiki); option text = broadcast 41778.
-- Shown while 26028 is in the log (incomplete or complete: the robot stays usable until turn-in, comments 2010-12-01, 2011-11-13).
DELETE FROM `gossip_menu_option` WHERE `MenuID`=11570 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(11570,0,0,'I''m ready to help with Mr. D, kid. Let me in.',41778,1,1,0,0,0,0,'',0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11570 AND `SourceEntry`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,11570,0,0,0,47,0,26028,10,0,0,0,0,'','Clarissa - Mr. D option while Mr. D''s Wild Ride is in the log'),
(15,11570,0,0,0,1,0,78257,1,0,1,0,0,'','Clarissa - Mr. D option only while not riding Large Daddy (78257 effect 1 is the dummy on the rider)');
-- Clarissa 40907: ambient lines (wiki quotes, comment 2010-11-27 [+58]; the 45-90 s interval is ours) and the option's action.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=40907;
DELETE FROM `creature_text` WHERE `CreatureID`=40907;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(40907,0,0,'Wake up, Mr. D!',12,0,100,0,0,0,0,41667,0,'Clarissa - ambient'),
(40907,0,1,'All good girls listen to their daddies!',12,0,100,0,0,0,0,41669,0,'Clarissa - ambient'),
(40907,0,2,'Are you there, Mr. D?',12,0,100,0,0,0,0,41670,0,'Clarissa - ambient'),
(40907,0,3,'Wake up, Mr. D! You''ve gotta save the spirits!',12,0,100,0,0,0,0,41671,0,'Clarissa - ambient');
DELETE FROM `smart_scripts` WHERE `entryorguid`=40907 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(40907,0,0,0,1,0,100,0,20000,40000,45000,90000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Clarissa - OOC - Say ambient line'),
(40907,0,1,2,62,0,100,0,11570,0,0,0,0,11,78260,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Clarissa - Gossip option 0 - Cast Summon Mr. D on player'),
(40907,0,2,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Clarissa - Linked - Close gossip');
-- Companion Clarissa 41984 (personal, whispers to her owner; said by npc_stonetalon_clarissa_companion). Texts: wiki "Notes" + comment 2010-11-28 [+35]; ids 41770-41777.
DELETE FROM `creature_text` WHERE `CreatureID`=41984;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(41984,0,0,'Hooray, Mr. D! You''re back! Do you remember how to shoot all your guns? Why don''t you take a minute to learn how to fight again! Just in case.',15,0,100,0,0,0,0,41770,0,'Clarissa (companion) - on summon'),
(41984,1,0,'Be really careful, Mr. D. If you see a big group of gnomes, use your magnetic pull! Once you''ve got ''em all sucked up, launch ''em to their death! YAY!',15,0,100,0,0,0,0,41771,0,'Clarissa (companion) - hint'),
(41984,2,0,'Get ''em, Mr D!',15,0,100,0,0,0,0,41772,0,'Clarissa (companion) - on kill'),
(41984,2,1,'Break their bones!',15,0,100,0,0,0,0,41773,0,'Clarissa (companion) - on kill'),
(41984,2,2,'Make ''em sorry for hurting you, Mr. D!',15,0,100,0,0,0,0,41774,0,'Clarissa (companion) - on kill'),
(41984,2,3,'YAY!',15,0,100,0,0,0,0,41775,0,'Clarissa (companion) - on kill'),
(41984,2,4,'Hurt ''em some more! MORE!',15,0,100,0,0,0,0,41776,0,'Clarissa (companion) - on kill'),
(41984,2,5,'BAD, BAD, ALLIANCE!',15,0,100,0,0,0,0,41777,0,'Clarissa (companion) - on kill');
-- The broken Large Daddy 40909 is posed dead (StandState 7): not attackable by players or NPCs (lesson SoS 2026-11-22).
UPDATE `creature_template` SET `unit_flags`=`unit_flags`|768 WHERE `entry`=40909;

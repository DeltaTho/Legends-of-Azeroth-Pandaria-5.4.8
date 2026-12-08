-- Stranglethorn Vale (Cape), 26649 Drive-By Piracy: the Bloodsail Oarsman's boat ride round the oil rigs (internal notes stranglethorn-vale
-- \dossiers\F1.md 26649 and brief E3; plan S7 F1-49a / F1-49b, ship-together groups G5 and G7: S2's F1-50a gates 26650 on this quest).
-- Today the Oarsman's menu has no options and the rigs cannot be reached on foot (no surface between the sea and the platforms), so
-- the quest cannot be done at its level.
-- Sourced: the two options and their texts (both TDBs, broadcast 43680 / 43681), the boat's spot (spell_target_position 81537, both
-- TDBs), the boat / oarsman / cannon (43588 vehicle 974 seat 0 oarsman, seat 1 cannon; 43587 with Holding an Oar 81534; 43595
-- vehicle 972), the cannon's spells (Ready 81513, Aim 81514, Fire! 81541 with knock-back, Return to Shore 81570 = button 5:
-- comment 2010-11-25 reply), the oarsman's lines (broadcast 43660-43677), the ride (comments 2010-11-25 [+189] and replies,
-- 2011-01-29 [+19], 2011-09-14 [+12], 2013-03-03 [+5], 2010-11-28 [+3]).
-- Ours (plan question Q7): the route, speed (21 yd/s, 8.4 into a stop), 15 s per stop, both options board, the text grouping, leaving the cannon ends the ride
-- where the boat is, abandoning on the water sends the boat home, home at 600 s at the latest. The C++ is zone_cape_of_stranglethorn.cpp.
-- The kills need S3's Oil Worker spawns (43 -> 108; 75 needed).

-- [F1-49b] the Oarsman's options, shown with Drive-By Piracy in progress; the boat's spot as both TDBs
DELETE FROM `gossip_menu_option` WHERE `MenuID`=11748;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,`OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(11748,0,0,'Ahoy matey!  Hoist anchor, trim the mainsail, batton down the hatches and set to sea!  Today we scuttle the Venture Company''s blasted contraptions and send ''em all to feed the fishes!  Now hop to, before I put the black spot on ye!',43680,1,1,0,0,0,0,'',0,0),
(11748,1,0,'I... I need a boat.',43681,1,1,0,0,0,0,'',0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=11748;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,11748,0,0,0,47,0,26649,8,0,0,0,0,'','Bloodsail Oarsman - option 0 with Drive-By Piracy incomplete'),
(15,11748,1,0,0,47,0,26649,8,0,0,0,0,'','Bloodsail Oarsman - option 1 with Drive-By Piracy incomplete');
DELETE FROM `spell_target_position` WHERE `id`=81537;
INSERT INTO `spell_target_position` (`id`,`effIndex`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(81537,0,0,-14865.4,296.362,0,0);

-- Either option: the player casts Bloodsail Attack Boat (its script summons the boat and seats him in the cannon), the menu closes.
-- The Oarsman's combat rows 0-1 stay.
DELETE FROM `smart_scripts` WHERE `entryorguid`=43605 AND `source_type`=0 AND `id` BETWEEN 2 AND 5;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43605,0,2,3,62,0,100,0,11748,0,0,0,0,86,81537,2,7,0,0,0,7,0,0,0,0,0,0,0,0,'Bloodsail Oarsman - On Gossip Option 0 Selected - Invoker Casts Bloodsail Attack Boat'),
(43605,0,3,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Bloodsail Oarsman - On Gossip Option 0 Selected - Close Gossip'),
(43605,0,4,5,62,0,100,0,11748,1,0,0,0,86,81537,2,7,0,0,0,7,0,0,0,0,0,0,0,0,'Bloodsail Oarsman - On Gossip Option 1 Selected - Invoker Casts Bloodsail Attack Boat'),
(43605,0,5,0,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Bloodsail Oarsman - On Gossip Option 1 Selected - Close Gossip');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=43605;

DELETE FROM `spell_script_names` WHERE `spell_id` IN (81537,81540,81570);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(81537,'spell_drive_by_piracy_attack_boat'),
(81540,'spell_drive_by_piracy_fire_effect'),
(81570,'spell_drive_by_piracy_return_to_shore');

-- The boat and its accessories: the oarsman in seat 0, the cannon in seat 1 (minions: they go with the boat). The accessories board
-- through the boat's spellclick row (Vehicle::InstallAccessory -> HandleSpellClick); the boat has no spellclick npcflag.
UPDATE `creature_template` SET `ScriptName`='npc_bloodsail_attack_boat', `AIName`='' WHERE `entry`=43588;
DELETE FROM `vehicle_template_accessory` WHERE `entry`=43588;
INSERT INTO `vehicle_template_accessory` (`entry`,`accessory_entry`,`seat_id`,`minion`,`description`,`summontype`,`summontimer`) VALUES
(43588,43587,0,1,'Bloodsail Attack Boat - Bloodsail Oarsman',8,0),
(43588,43595,1,1,'Bloodsail Attack Boat - Portable Ol'' Blasty',8,0);
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=43588;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES
(43588,46598,1,0);

-- The cannon's bar: 1 Ready, 2 Aim, 3 Fire! (the dossier's order, '1 load, 2 lock, 3 fire' as the static Ol' Blasty after S2's F1-47a;
-- the DBC aura chain enforces it), 5 Return to Shore (sourced). Fire! Effect 81540 credits a grouped rider beyond the 74 yd group
-- kill-credit distance (spell_drive_by_piracy_fire_effect)
UPDATE `creature_template` SET `ScriptName`='npc_portable_ol_blasty', `AIName`='', `spell1`=81513, `spell2`=81514, `spell3`=81541, `spell4`=0, `spell5`=81570 WHERE `entry`=43595;

-- The oarsman holds his oar
DELETE FROM `creature_template_addon` WHERE `entry`=43587;
INSERT INTO `creature_template_addon` (`entry`,`auras`) VALUES (43587,'81534');

DELETE FROM `creature_text` WHERE `CreatureID`=43587;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(43587,0,0,'Yarr, hold on tight, me hearty, fer thar be nary an oarsman so capable as I!',12,0,100,0,0,0,0,43660,0,'Bloodsail Oarsman (boat) - setting off'),
(43587,1,0,'We be headin'' up t'' where the goblins say they found black gold.  That gold belongs t'' the Bloodsail!',12,0,100,0,0,0,0,43662,0,'Bloodsail Oarsman (boat) - under way'),
(43587,2,0,'I''ll steer, you handle Ol'' Blasty.  An'' don''t tie yer skivvies in a knot... I''ll slow down when we get closer!',12,0,100,0,0,0,0,43664,0,'Bloodsail Oarsman (boat) - under way'),
(43587,3,0,'Here we are!  Fire at will!',12,0,100,0,0,0,0,43665,0,'Bloodsail Oarsman (boat) - at a rig'),
(43587,3,1,'Ready... open fire!',12,0,100,0,0,0,0,43666,0,'Bloodsail Oarsman (boat) - at a rig'),
(43587,3,2,'They be on either side of us!  Send ''em down to Neptulon''s Locker!',12,0,100,0,0,0,0,43667,0,'Bloodsail Oarsman (boat) - at a rig'),
(43587,3,3,'That gold is ours!  Open fire, says I!',12,0,100,0,0,0,0,43669,0,'Bloodsail Oarsman (boat) - at a rig'),
(43587,3,4,'Ahoy!  I see more o'' those goblins over there!',12,0,100,0,0,0,0,43675,0,'Bloodsail Oarsman (boat) - at a rig'),
(43587,4,0,'On t'' the next one!',12,0,100,0,0,0,0,43672,0,'Bloodsail Oarsman (boat) - moving on'),
(43587,4,1,'Belay your attacks!  We''re movin'' on!',12,0,100,0,0,0,0,43673,0,'Bloodsail Oarsman (boat) - moving on'),
(43587,5,0,'Retreat, says I!',12,0,100,0,0,0,0,43671,0,'Bloodsail Oarsman (boat) - 75 goblins down, heading home'),
(43587,6,0,'Aye-aye, sir.  Heavin'' to and returnin'' back t'' shore.',12,0,100,0,0,0,0,43677,0,'Bloodsail Oarsman (boat) - Return to Shore');

-- Azshara, Lightning Strike Assassination (14464): the data of Slinky Sharpshiv's run up and down the northern tower.
-- The run itself is npc_azshara_slinky_sharpshiv with npc_azshara_tower_seat (zone_azshara_c4.cpp); this file must
-- ship with them.
--
-- Sourced:
--  * lines and order (wiki Lightning_Strike_Assassination notes): "Follow my lead, $n!" on accept, the gossip option
--    "I'm ready, Slinky. Let's do this.", "Grab the Captain's head - I'm arming the explosives.", "Okay, this place is
--    set to blow. Let's get out of here!", "Hop on!"; broadcast_text 36641, 36643-36647 (one block, female text).
--  * the climb: the sniffed spawns Tower Scaling Vehicle Seat 01-03 (36716, 36718, 36720; vehicles 540, 540, 541) and
--    Tower Scaling Vehicle NPC Seat 01-03 (36753-36755) on the tower wall at z 148, 162 and 182, and the DBC spells
--    69224-69226 Force Player to Tower 01-03 -> 69213-69215 Rappel Up Building (CONTROL_VEHICLE seat 0 on
--    TARGET_UNIT_NEARBY_ENTRY, range 150): the player rides the three seats up in turn, Slinky the NPC seats.
--  * 69265 Arm Explosives (2 s cast, summons 36758 at a database destination, 180 s).
--  * 69272 Ready Parachute (2 s cast, dummy on TARGET_UNIT_PASSENGER_0): the parachute 36761 rides Slinky's seat 0;
--    69282 Geronimo! (CONTROL_VEHICLE BasePoints 2 = seat 1 on TARGET_UNIT_NEARBY_ENTRY) is the click that seats the
--    player under her (vehicle 543 seat 1, offset -0.5/0/-1). 36761 has IconName vehichleCursor. Wowhead 14464
--    2010-11-29 [+9] ("rightclick the vehicle that is Slinky's backpack/parachute").
-- Ours: her lines 4-6 (text only: the wait for Grunwald's respawn, one at a time, a run given up);
-- menu 10846 and npc_text 15018 (free ids; no gossip row for 36729 in either TDB) with 36643 as her greeting;
-- the option's conditions; which seat each Rappel spell takes (by the entries' numbers); the place of the explosives on
-- the roof (between the sniffed roof spawns, z 179.861); idle seat bunnies that do not fall (movement rows).
-- Not built: the grapple cord visuals 69185 / 69177 / 69249 / 69186 (their wiring to the GrappleBunnies 36707 / 36738
-- is in no source).

-- 1. Slinky's lines.
DELETE FROM `creature_text` WHERE `CreatureID` = 36729;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,
  `SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(36729,0,0,'Follow my lead, $n!',12,0,100,0,0,0,0,36641,0,'Slinky Sharpshiv - 14464 accepted'),
(36729,1,0,'Grab the Captain''s head - I''m arming the explosives.',12,0,100,0,0,0,0,36645,0,'Slinky Sharpshiv - Grunwald dead'),
(36729,2,0,'Okay, this place is set to blow. Let''s get out of here!',12,0,100,0,0,0,0,36646,0,'Slinky Sharpshiv - explosives placed'),
(36729,3,0,'Hop on!',12,0,100,0,0,0,0,36647,0,'Slinky Sharpshiv - parachute ready'),
(36729,4,0,'Not yet, $n. The Captain isn''t at his post. Stay close - we go up the moment he''s back.',12,0,100,0,0,0,0,0,0,'Slinky Sharpshiv - ours: Grunwald is dead, the run waits'),
(36729,5,0,'One at a time, $n. I''ll be right with you.',15,0,100,0,0,0,0,0,0,'Slinky Sharpshiv - ours: another runner is waiting'),
(36729,6,0,'That''s it for this run, $n. Come and see me at the bottom when you want another go.',12,0,100,0,0,0,0,0,0,'Slinky Sharpshiv - ours: the run is given up');

-- 2. Gossip: one text; the option only with 14464 incomplete and no head yet. OptionNpcflag 1 (her npcflag 3 has
--    GOSSIP); ActionMenuID 0 on purpose: the script closes the menu and starts the run.
DELETE FROM `npc_text` WHERE `ID` = 15018;
INSERT INTO `npc_text` (`ID`,`text0_0`,`text0_1`,`BroadcastTextID0`,`lang0`,`Probability0`,`VerifiedBuild`) VALUES
(15018,'','Don''t give away our position, $n! That tower is crawling with bodyguards.',36643,0,1,0);
DELETE FROM `gossip_menu` WHERE `MenuID` = 10846;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`,`VerifiedBuild`) VALUES (10846, 15018, 0);
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 10846;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionIcon`,`OptionText`,`OptionBroadcastTextID`,`OptionType`,
  `OptionNpcflag`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(10846,0,0,'I''m ready, Slinky. Let''s do this.',36644,1,1,0,0,0,0,'',0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10846 AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10846,0,0,0,9,0,14464,0,0,0,0,0,'','Slinky - "I''m ready" needs Lightning Strike Assassination incomplete'),
(15,10846,0,0,0,2,0,49540,1,0,1,0,0,'','Slinky - "I''m ready" hidden once Grunwald''s Head is in the bags');

UPDATE `creature_template` SET `gossip_menu_id` = 10846, `AIName` = '', `ScriptName` = 'npc_azshara_slinky_sharpshiv'
WHERE `entry` = 36729;

-- 3. The tower seats: idle (they wandered 3 yd, MovementType 1; both TDBs have them idle) and without gravity, or the
--    client drops them and their rider to the ground. The two GrappleBunnies at Slinky's feet: idle.
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0
WHERE `id` IN (36716,36718,36720,36753,36754,36755,36707,36738) AND `map` = 1;
DELETE FROM `creature_template_movement` WHERE `CreatureId` IN (36716,36718,36720,36753,36754,36755);
INSERT INTO `creature_template_movement` (`CreatureId`,`Ground`,`Swim`,`Flight`,`Rooted`) VALUES
(36716,0,0,1,0),(36718,0,0,1,0),(36720,0,0,1,0),(36753,0,0,1,0),(36754,0,0,1,0),(36755,0,0,1,0);
-- The player's seats (npc_azshara_tower_seat): the last one sets its rider down on the roof, not on the rim where the
-- bunny floats; a player who logs out on any of them is put at the foot of the tower.
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_azshara_tower_seat' WHERE `entry` IN (36716,36718,36720);
-- Captain Grunwald's head drops for the quest holder however much of the kill was Slinky's (ours): without the flag
-- loot needs half his health in player damage (Creature::IsDamageEnoughForLootingAndReward), and she fights beside
-- the player by design. CREATURE_FLAG_EXTRA_NO_PLAYER_DAMAGE_REQ 0x00400000.
UPDATE `creature_template` SET `flags_extra` = `flags_extra` | 4194304 WHERE `entry` = 36680;

-- 4. Rappel Up Building: each spell finds its own seat.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (69213,69214,69215,69282);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,69213,0,0,31,0,3,36716,0,0,0,0,'','Rappel Up Building (1) - Tower Scaling Vehicle Seat 01'),
(13,1,69214,0,0,31,0,3,36718,0,0,0,0,'','Rappel Up Building (2) - Tower Scaling Vehicle Seat 02'),
(13,1,69215,0,0,31,0,3,36720,0,0,0,0,'','Rappel Up Building (3) - Tower Scaling Vehicle Seat 03'),
(13,1,69282,0,0,31,0,3,36729,0,0,0,0,'','Geronimo! - seat the clicker on Slinky Sharpshiv');

-- 5. Arm Explosives: where the barrel goes (the roof of the northern tower).
DELETE FROM `spell_target_position` WHERE `id` = 69265;
INSERT INTO `spell_target_position` (`id`,`effIndex`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,
  `target_orientation`) VALUES (69265, 0, 1, 2868.7, -4022.0, 179.861, 0);

-- 6. Sharpshiv's Parachute: friendly (1801 -> 35; ours, no TDB value was checked), clicked with Geronimo!. The script gives it the
--    spellclick flag when the rider may leave, so no click condition (a condition is only re-read by the client when the
--    unit's fields are sent again, and the head is looted after the parachute appears).
UPDATE `creature_template` SET `faction` = 35, `npcflag` = 0 WHERE `entry` = 36761;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 36761;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES (36761, 69282, 1, 0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 36761;

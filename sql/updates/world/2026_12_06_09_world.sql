-- Zul'Gurub (outdoor, area 19), High Priestess Jeklik (26553 H / 26812 A) and High Priest Venoxis (26555 H / 26814 A): the two
-- encounters (Scripts/Stranglethorn Vale: zone_stranglethorn_zanzil.cpp). Ships only together with that script (plan G1):
-- without it the quests lose even the static bodies.
--
-- Sourced:
-- * Levels as TDB 4.4.2: Jeklik 43257 and Venoxis 43323 level 32 (mop 85 / 87: 774,900 hp hostile bodies with AggressorAI
--   that killed the level-30 questers), Shade of the Hexxer 43332 level 88. The rescue vehicles 43335 / 44156 50 (mop 1).
-- * The static actors are sniff copies of summons (neither TDB spawns them): Jeklik 317132, Zanzil 317133 / 317134, Venoxis
--   317135, Spirits of Venoxis 317136-317140 / 317142, the wandering Shade 317141, and four always-there Zanzil's Elixirs
--   184125-184128. The script summons all of them when a quester walks in.
-- * Texts: broadcast texts 43292-43305, 43315-43324, 43382-43390, 43409, 44446 / 44447 (wiki notes, Wowhead quotes of 43332).
-- * Rescue: the rope ladder is the vehicle's accessory in seat 2 (Vehicle.dbc m_seatID[2] = VehicleSeat 8191 / 8338:
--   CAN_ENTER_OR_EXIT only, hanging 19 / 14 yd below; no 5.4.8 spell summons 43334 / 44157). The vehicles need a ride spellclick of their own for the ladder to
--   board (Vehicle::InstallAccessory -> HandleSpellClick; 46598 as 279 other vehicles here); without it the ladder was
--   unsummoned at once. The ladders' spellclicks were jump spells of other quests (78856 / 70390); the DBC pair is 80949 (H) /
--   82609 (A): CONTROL_VEHICLE on the nearby vehicle (first free seat = seat 0, 8189 / 8336, below the vehicle, no leave button) and the
--   removal of Jin'do's Grasp. "Clicking it just ports you to the entrance of Hardwrench" (26555 2010-12-06 [+16]).
-- * Map: the Jeklik terrace area is objective 0 in TDB 12.1.0 (mop: -1, a turn-in marker for a log hand-in quest).
-- Ours: the Teleport Out spots (80955 beside Chabal, 82607 = Maywiki's Fetish spot); the balloon's summon spot = the plane's
-- (only 82606 has a row anywhere); Grasp, Rage and the rescue reach players on the quest only (conditions below; on retail
-- they hit everyone, "what should be a phased event"; Rage and rescue only once the quest is complete, i.e. for those the
-- Grasp credited; a player on the ladder is no Rage target); 80856's own HoT is suppressed by script; 81011 / 80949 / 82609 auras not saved at logout (a relog would keep a
-- 45 s stun or a ride on a vehicle that is gone).
UPDATE `creature_template` SET `minlevel` = 32, `maxlevel` = 32, `exp` = 0 WHERE `entry` IN (43257,43323);
UPDATE `creature_template` SET `minlevel` = 88, `maxlevel` = 88, `exp` = 3 WHERE `entry` = 43332;
UPDATE `creature_template` SET `minlevel` = 50, `maxlevel` = 50 WHERE `entry` IN (43335,44156);

DELETE FROM `creature_addon` WHERE `guid` BETWEEN 317132 AND 317142;
DELETE FROM `creature` WHERE `guid` BETWEEN 317132 AND 317142;
DELETE FROM `gameobject_addon` WHERE `guid` IN (184125,184126,184127,184128);
DELETE FROM `gameobject` WHERE `guid` IN (184125,184126,184127,184128);

UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_zg_jeklik_body' WHERE `entry` = 43257;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_zg_zanzil_jeklik' WHERE `entry` = 43255;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_zg_venoxis_body' WHERE `entry` = 43323;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_zg_zanzil_venoxis' WHERE `entry` = 43322;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_zg_spirit_of_venoxis' WHERE `entry` = 43839;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_zg_shade_of_the_hexxer_venoxis' WHERE `entry` = 43332;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_zg_rescue_vehicle' WHERE `entry` IN (43335,44156);

DELETE FROM `areatrigger_scripts` WHERE `entry` IN (6066,6069);
INSERT INTO `areatrigger_scripts` (`entry`,`ScriptName`) VALUES
(6066,'at_zg_jeklik_ramp'),
(6069,'at_zg_venoxis_arch');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (80856,80924,80956,80949,82609);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(80856,'spell_zg_zanzils_elixir_jeklik'),
(80924,'spell_zg_zanzils_elixir_venoxis'),
(80956,'spell_zg_summon_rescue_vehicle'),
(80949,'spell_zg_rope_ladder'),
(82609,'spell_zg_rope_ladder');

DELETE FROM `spell_target_position` WHERE `id` IN (80955,82607,82605) AND `effIndex` = 0;
INSERT INTO `spell_target_position` (`id`,`effIndex`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(80955,0,0,-13249.5,742.0,3.4,2.40),                 -- Teleport Out H: beside Chabal at Hardwrench Hideaway. OURS
(82607,0,0,-13628.9,-89.3186,35.6305,1.12312),       -- Teleport Out A: Maywiki's Fetish 82540 spot. OURS
(82605,0,0,-12030.2,-1626.01,86.795,5.13511);        -- Summon Balloon (H): same spot as Summon Plane (A) 82606

DELETE FROM `spell_custom_attribute` WHERE `spell` IN (81011,80949,82609) AND `attribute` = 'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB';
INSERT INTO `spell_custom_attribute` (`spell`,`attribute`,`comment`) VALUES
(81011,'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB','Jin''do''s Grasp - 45 s stun not kept over a relog'),
(80949,'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB','Hardwrench Tour Balloon (rope ladder) - ride not kept over a relog'),
(82609,'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB','Explorers'' League Biplane (rope ladder) - ride not kept over a relog');

-- Spell targets. 80856 / 80888 (Zanzil's heal on Jeklik and its facing aura) and 80949 / 82609 (the ladders) pick an entry;
-- 81011 Jin'do's Grasp reaches players with the Venoxis quest in the log (incomplete or complete: status mask 10); 81002
-- Jin'do's Rage and 80960 the rescue forcecast those with it complete (mask 2: a late arrival the Grasp missed is not killed
-- without credit), and the Rage no player on a rope ladder (aura 80949 / 82609 effect 1 is on the rider); 80841 only players.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (80856,80888,80841,81011,81002,80960,80949,82609);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,80856,0,0,31,0,3,43257,0,0,0,0,'','Zanzil''s Elixir (Jeklik) - heals High Priestess Jeklik'),
(13,1,80888,0,0,31,0,3,43257,0,0,0,0,'','Force Face Jeklik - High Priestess Jeklik'),
(13,1,80841,0,0,32,0,16,0,0,0,0,0,'','Jeklik AOE Credit - players'),
(13,3,81011,0,0,47,0,26555,10,0,0,0,0,'','Jin''do''s Grasp - players with High Priest Venoxis (H) in the log'),
(13,3,81011,0,1,47,0,26814,10,0,0,0,0,'','Jin''do''s Grasp - players with High Priest Venoxis (A) in the log'),
(13,1,81002,0,0,47,0,26555,2,0,0,0,0,'','Jin''do''s Rage - players with High Priest Venoxis (H) complete'),
(13,1,81002,0,0,1,0,80949,1,0,1,0,0,'','Jin''do''s Rage - not on the Horde rope ladder'),
(13,1,81002,0,0,1,0,82609,1,0,1,0,0,'','Jin''do''s Rage - not on the Alliance rope ladder'),
(13,1,81002,0,1,47,0,26814,2,0,0,0,0,'','Jin''do''s Rage - players with High Priest Venoxis (A) complete'),
(13,1,81002,0,1,1,0,80949,1,0,1,0,0,'','Jin''do''s Rage - not on the Horde rope ladder'),
(13,1,81002,0,1,1,0,82609,1,0,1,0,0,'','Jin''do''s Rage - not on the Alliance rope ladder'),
(13,1,80960,0,0,47,0,26555,2,0,0,0,0,'','Forcecast Summon Rescue Vehicle - players with High Priest Venoxis (H) complete'),
(13,1,80960,0,1,47,0,26814,2,0,0,0,0,'','Forcecast Summon Rescue Vehicle - players with High Priest Venoxis (A) complete'),
(13,1,80949,0,0,31,0,3,43335,0,0,0,0,'','Rope Ladder (H) - control the Hardwrench Tour Balloon'),
(13,1,82609,0,0,31,0,3,44156,0,0,0,0,'','Rope Ladder (A) - control the Explorers'' League Biplane');

-- The vehicles' own 46598 spellclick is for the ladder accessory only (a player boarding the vehicle itself would skip the
-- ladder spell that lifts the stun and keeps him out of the Rage).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` IN (43335,44156) AND `SourceEntry` = 46598;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,43335,46598,0,0,32,0,16,0,0,1,0,0,'','Hardwrench Tour Balloon - ride spellclick not for players (ladder accessory only)'),
(18,44156,46598,0,0,32,0,16,0,0,1,0,0,'','Explorers'' League Biplane - ride spellclick not for players (ladder accessory only)');
DELETE FROM `vehicle_template_accessory` WHERE `entry` IN (43335,44156);
INSERT INTO `vehicle_template_accessory` (`entry`,`accessory_entry`,`seat_id`,`minion`,`description`,`summontype`,`summontimer`) VALUES
(43335,43334,2,1,'Hardwrench Tour Balloon - Rope Ladder (seat 2 = VehicleSeat 8191, hanging 19 yd below)',8,0),
(44156,44157,2,1,'Explorers'' League Biplane - Rope Ladder (seat 2 = VehicleSeat 8338, hanging 14 yd below)',8,0);
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (43334,44157,43335,44156);
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`) VALUES
(43334,80949,1,0),     -- Rope Ladder (H): the clicker rides the balloon
(44157,82609,1,0),     -- Rope Ladder (A): the clicker rides the biplane
(43335,46598,1,0),     -- the ladder boards its balloon (accessory install)
(44156,46598,1,0);     -- the ladder boards its biplane
DELETE FROM `creature_template_movement` WHERE `CreatureId` IN (43335,44156);
INSERT INTO `creature_template_movement` (`CreatureId`,`Ground`,`Swim`,`Flight`,`Rooted`) VALUES
(43335,0,0,1,0),
(44156,0,0,1,0);

DELETE FROM `creature_text` WHERE `CreatureID` IN (43255,43257,43322,43323,43332,43335,44156);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(43255,0,0,'What''re you doin'' here?  Don'' matter, I''m gonna resurrect Jeklik before you get a chance to interfere!',12,0,100,0,0,0,0,43300,0,'Zanzil (Jeklik) - engaged'),
(43255,1,0,'I can''t take much more of this...',12,0,50,0,0,0,0,43321,0,'Zanzil (Jeklik) - low health'),
(43255,1,1,'I''ve had enough of this!  Time to take a break...',12,0,50,0,0,0,0,43292,0,'Zanzil (Jeklik) - low health'),
(43255,2,0,'Zanzil teleports to another location!',41,0,100,0,0,0,0,43409,0,'Zanzil (Jeklik) - teleports'),
(43255,3,0,'Uh oh... Jin''do''s not gonna be happy about this...',12,0,100,0,0,0,0,43304,0,'Zanzil (Jeklik) - Jeklik destroyed'),
(43255,4,0,'Time to get out of here!',12,0,100,0,0,0,0,43305,0,'Zanzil (Jeklik) - escapes'),
(43257,0,0,'High Priestess Jeklik is nearly healed!',42,0,100,0,0,0,0,43297,0,'High Priestess Jeklik - nearly healed (to each quester)'),
(43257,1,0,'I LIVE!',14,0,100,0,0,0,0,43303,0,'High Priestess Jeklik - fully healed'),
(43322,0,0,'You''re back for more, huh?  Too bad, because I''ve got a stronger potion mixed up this time!  Venoxis will live!',12,0,100,0,0,0,0,43320,0,'Zanzil (Venoxis) - arrives'),
(43322,1,0,'Here comes Zanzil!',41,0,100,0,0,0,0,43322,0,'Zanzil (Venoxis) - arrives (emote)'),
(43322,2,0,'Nooo!  Zanzil is a failure...',12,0,100,0,0,0,0,43324,0,'Zanzil (Venoxis) - Venoxis at 1 hp'),
(43322,3,0,'Ahahaha!  Zanzil is the winner this time!  And look who came to celebrate!',12,0,100,0,0,0,0,43323,0,'Zanzil (Venoxis) - Venoxis healed'),
(43322,4,0,'I can''t take much more of this...',12,0,50,0,0,0,0,43321,0,'Zanzil (Venoxis) - low health'),
(43322,4,1,'I''ve had enough of this!  Time to take a break...',12,0,50,0,0,0,0,43292,0,'Zanzil (Venoxis) - low health'),
(43322,5,0,'Zanzil teleports to another location!',41,0,100,0,0,0,0,43409,0,'Zanzil (Venoxis) - teleports'),
(43322,6,0,'Yes, Jin''do.',12,0,100,0,0,0,0,43384,0,'Zanzil (Venoxis) - answers the Shade'),
(43323,0,0,'High Priest Venoxis is nearly healed!',42,0,100,0,0,0,0,43315,0,'High Priest Venoxis - nearly healed (to each quester)'),
(43332,0,0,'What''s goin'' on in here?',14,0,100,0,0,0,0,43382,0,'Shade of the Hexxer (Venoxis) - arrives'),
(43332,1,0,'Zanzil!  Finish with Venoxis, then we''ll talk about your failures.',14,0,100,0,0,0,0,43383,0,'Shade of the Hexxer (Venoxis) - to Zanzil'),
(43332,2,0,'And you.  You''ve interfered with my plans for the last time.',12,0,100,0,0,0,0,43385,0,'Shade of the Hexxer (Venoxis) - to the player'),
(43332,3,0,'Hakkar grows impatient.  And so do I.',12,0,100,0,0,0,0,43386,0,'Shade of the Hexxer (Venoxis)'),
(43332,4,0,'You may have slain Jeklik, but you will not leave Zul''Gurub alive.',12,0,100,0,0,0,0,43387,0,'Shade of the Hexxer (Venoxis)'),
(43332,5,0,'Prepare to die!',14,0,100,0,0,0,0,43388,0,'Shade of the Hexxer (Venoxis) - Jin''do''s Rage'),
(43335,0,0,'And if you''ll look to your right, you''ll see... my friend, about to get killed!',12,0,100,0,0,0,0,43389,5,'Hardwrench Tour Balloon (Sassy) - arrives'),
(43335,1,0,'Quick!  Grab onto the ladder!',12,0,100,0,0,0,0,43390,5,'Hardwrench Tour Balloon (Sassy) - the ladder'),
(44156,0,0,'Hey!  What are you doing down there?',12,0,100,0,0,0,0,44446,5,'Explorers'' League Biplane - arrives'),
(44156,1,0,'Quick, grab onto the ladder!  That troll doesn''t look too friendly!',12,0,100,0,0,0,0,44447,5,'Explorers'' League Biplane - the ladder');

UPDATE `quest_poi` SET `ObjectiveIndex` = 0, `QuestObjectiveId` = 264953 WHERE `QuestID` = 26553 AND `Idx1` = 0;
UPDATE `quest_poi` SET `ObjectiveIndex` = 0, `QuestObjectiveId` = 267606 WHERE `QuestID` = 26812 AND `Idx1` = 0;

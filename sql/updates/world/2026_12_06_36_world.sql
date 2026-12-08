-- DB/Stranglethorn Vale: Bloodsail's End 26703 - Firallon on the relocated Crimson Veil, credit on his death, the cannon barrage (plan S8: F2-H, EB2, G4; Zone: stranglethorn-vale)
--
-- Sourced: Firallon on the Crimson Veil by Janeiro's Point during the attack (comments 2011-12-10 [+3] "36,66, inside the boat",
--   2012-05-19 [+17]; Wowhead pins; mop POI of 26703); credit when he dies, not when he is pulled (mop's row was event 4 AGGRO,
--   credit to the whole party anywhere on the map and a teleport for them all); his yell "Traitor!  I'll die before I surrender
--   me ship to you!" (Wowhead npc 2546 quote, BT 43953); Grog-soaked Blade 83930 (Wowhead abilities); on his death the cannons,
--   the knock-out and the wake-up in a bed beside the rogue trainer (2011-04-05 [+28]; DBC 82026 / 81909-81926 / 81963 / 81981
--   / 81986 / 81991 / 82054; the bed = mop's old teleport spot); the cannoneer's "All cannons!  Open fire on the Crimson Veil!"
--   (BT 43951, beside 43953 in the block; 82026 "Bloodsail's End: Summon Yell" summons the Booty Bay Cannoneer 43846);
--   Revilgaz's "Be careful out there, $n ... a few more cannonballs and she'll be sunk." (Wowhead npc 2496 quotes, BT 44120).
-- Ours: Firallon's spot in the stern cabin (pending Q10, mapped from the Damsel's Luck), the yell and the barrage only for the
--   phase-2 copy (guid 3157200: also the only one that credits), who is ported (his loot group on the ship with the quest complete:
--   C++ 81986), the aggro yell to the closest player (a pet's pull has no player invoker), the explosion
--   spots, Revilgaz's line on accepting 26703 (the quote is sourced, the moment inferred), the Brave Wind Rider's route (C++).
-- Ships with S3's F2-E / F2-F / Q1 fleet (G4): with the Wild Shore fleet hidden in the attack (Q1 A), this Firallon is the only
--   one a player in the attack sees; he also starts and ends 4621 / 9272 / 1036 as the fleet one does. S2's F2-G (2546 id 3,
--   actionlist 254600) is not touched here.

-- The phase-2 Firallon (attack layer, phaseMask 2): copy of the fleet spawn 184034 (model, health, respawn 60 s)
DELETE FROM `creature` WHERE `guid`=3157200;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawntimesecs_max`,`wander_distance`,`currentwaypoint`,`curhealth`,`curmana`,`MovementType`,`npcflag`,`npcflag2`,`unit_flags`,`unit_flags2`,`dynamicflags`,`ScriptName`,`walk_mode`,`VerifiedBuild`) VALUES
(3157200,2546,0,5287,35,1,2,0,0,797,0,-14271.21,700.29,7.67,5.349,60,0,0,0,2440,0,0,0,0,0,0,0,'',0,0);

-- Texts
DELETE FROM `creature_text` WHERE `CreatureID`=2546 AND `GroupID`=2;
DELETE FROM `creature_text` WHERE `CreatureID` IN (43846,2496) AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(2546,2,0,'Traitor!  I''ll die before I surrender me ship to you!',14,0,100,0,0,0,0,43953,5,'Fleet Master Firallon - aggro on the Crimson Veil (to his attacker)'),
(43846,0,0,'All cannons!  Open fire on the Crimson Veil!',14,0,100,0,0,0,0,43951,5,'Booty Bay Cannoneer - Bloodsail''s End barrage (to its summoner)'),
(2496,0,0,'Be careful out there, $n.  You don''t want to be on that ship too long... a few more cannonballs and she''ll be sunk.',12,0,100,0,0,0,0,44120,0,'Baron Revilgaz - Bloodsail''s End accepted');

-- Firallon 2546 (S8 owns ids 1-2 and 4-9; id 0 Battle Shout and S2's id 3 stay). Id 1 (Crimson Veil copy only, so every credit
-- comes with the barrage and the port; with Q1 = A the fleet Firallon is hidden from anyone in the attack, and with Q1 = B a kill of
-- the fleet one gives no credit, ours): credit on DEATH to the loot recipient's group (Player::RewardPlayerAndGroupAtEvent: distance-checked, only those with the quest count; a pet's killing blow still
-- credits its owner). Id 2: the phase-2 copy only - every player of that group casts the Spacer Aura 81986, which takes only for one
-- on the ship (within 50 yd of the ship GO 204567) with the quest complete (spell_booty_bay_bloodsails_end_spacer) and runs the barrage and the port. Loot recipients,
-- not players in range: the credit has already moved the killer out of the attack phase, out of a range search's sight.
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=2546;
DELETE FROM `smart_scripts` WHERE `entryorguid`=2546 AND `source_type`=0 AND `id` IN (1,2,4,5,6,7,8,9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2546,0,1,2,6,0,100,0,0,0,0,0,0,33,43794,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Fleet Master Firallon - On Death - Quest Credit ''Bloodsail''s End'' (loot recipient group)'),
(2546,0,2,0,61,0,100,0,0,0,0,0,0,86,81986,2,27,0,0,0,1,0,0,0,0,0,0,0,0,'Fleet Master Firallon - Linked - Loot Recipients Cast ''Bloodsail''s End: Spacer Aura'' (Crimson Veil copy)'),
(2546,0,4,0,4,0,100,0,0,0,0,0,0,1,2,0,0,0,0,0,21,30,0,0,0,0,0,0,0,'Fleet Master Firallon - On Aggro - Say Line 2 to the closest player (Crimson Veil copy)'),
(2546,0,5,0,0,0,100,0,3000,6000,12000,16000,0,11,83930,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Fleet Master Firallon - In Combat - Cast ''Grog-soaked Blade''');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=2546 AND `SourceId`=0 AND `SourceGroup` IN (2,3,5,6,7,8,9,10);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,2546,0,0,31,1,3,2546,3157200,0,0,0,'','Fleet Master Firallon - Bloodsail''s End credit only from the Crimson Veil copy (guid 3157200)'),
(22,3,2546,0,0,31,1,3,2546,3157200,0,0,0,'','Fleet Master Firallon - barrage only from the Crimson Veil copy (guid 3157200)'),
(22,5,2546,0,0,31,1,3,2546,3157200,0,0,0,'','Fleet Master Firallon - aggro yell only from the Crimson Veil copy (guid 3157200)');

-- The cannoneer yells to its summoner; the explosion bunnies burst (81912 Huge Explosion); both private summons of 81986's caster
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry` IN (43846,43798);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (43846,43798) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43846,0,0,0,54,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,23,0,0,0,0,0,0,0,0,'Booty Bay Cannoneer - Just Summoned - Say Line 0 (to summoner)'),
(43798,0,0,0,54,0,100,0,0,0,0,0,0,11,81912,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bloodsail''s End: Explosion Bunny - Just Summoned - Cast ''Huge Explosion''');

-- Revilgaz 2496: the warning as he gives Bloodsail's End (id 0, his data-set row, stays)
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=2496;
DELETE FROM `smart_scripts` WHERE `entryorguid`=2496 AND `source_type`=0 AND `id`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2496,0,1,0,19,0,100,0,26703,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Baron Revilgaz - On Quest ''Bloodsail''s End'' Accepted - Say Line 0');

-- Brave Wind Rider 43855: the C++ flight to the Crimson Veil
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_booty_bay_brave_wind_rider' WHERE `entry`=43855;
DELETE FROM `smart_scripts` WHERE `entryorguid`=43855 AND `source_type`=0;

-- Destinations: the Brave Wind Rider beside Kebok (as 81883, ours); the bed beside Ian Strom (mop's spot); the ten explosions on
-- and around the relocated Crimson Veil (ours: its decks and hull, mapped from the ship GO 204567)
DELETE FROM `spell_target_position` WHERE `id` IN (82051,81991,81909,81916,81918,81920,81921,81922,81923,81924,81925,81926);
INSERT INTO `spell_target_position` (`id`,`effIndex`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(82051,0,0,-14438.6,522.559,26.579,0.58),
(81991,0,0,-14451.7,508.069,21.7682,0),
(81909,0,0,-14270.16,692.99,13.37,0),
(81916,0,0,-14256.98,690.30,13.07,0),
(81918,0,0,-14259.07,676.31,13.07,0),
(81920,0,0,-14245.88,673.63,13.07,0),
(81921,0,0,-14247.17,660.24,13.07,0),
(81922,0,0,-14234.79,656.96,13.07,0),
(81923,0,0,-14268.10,701.97,19.87,0),
(81924,0,0,-14263.97,691.35,7.67,0),
(81925,0,0,-14231.26,647.13,13.87,0),
(81926,0,0,-14253.20,686.88,13.07,0);

-- 81986 Spacer Aura: who it takes (SpellScript) and what it does (AuraScript)
DELETE FROM `spell_script_names` WHERE `spell_id`=81986;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(81986,'spell_booty_bay_bloodsails_end_spacer'),
(81986,'spell_booty_bay_bloodsails_end_spacer_aura');

-- The knock-out auras are not saved: a relog in those seconds is handled by player_booty_bay_brashtide_login (the inn bed)
DELETE FROM `spell_custom_attribute` WHERE `spell` IN (81986,81981,82054) AND `attribute`='SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB';
INSERT INTO `spell_custom_attribute` (`spell`,`attribute`,`comment`) VALUES
(81986,'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB','Bloodsail''s End: Spacer Aura (the barrage and port, C++)'),
(81981,'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB','Bloodsail''s End: Stun Self'),
(82054,'SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB','Bloodsail''s End: Sleeping');

-- Azshara: the Reprogrammed Shredder kit of 14129 Runaway Shredder! (also used by 14134, 14135, 14146, 14155).
-- Section A1, dossier A2 (14129 claims 3, 4, 7).
--
-- What the player sees: a Runaway Shredder 35111 shows no gear cursor while it fights. Beaten to 1 health it turns
-- friendly, says its "Syntax Error" line and can be clicked: a 2 s "Reprogramming" cast, then a Reprogrammed Shredder
-- 35129 appears in front of the player, the runaway vanishes, the player is seated in the new shredder at once and
-- "Runaway Shredder Captured" is credited on boarding. Leaving the shredder (dismount, death, logout) makes it vanish
-- a second later; a lost shredder is replaced by beating another runaway (or by a Backup Shredder at the gate).
--
-- Sourced: quest text ("hop inside once it's been significantly damaged"), Wowhead 2011-04-02 [+4]; DBC 66778
-- Reprogramming (2 s cast, summons 35129 two yards in front of the caster, dummy on the units around), 66787 Pilot a
-- Shredder (control vehicle); both TDBs for 35129 (faction 35, unit_flags 32768, npcflag 0, no spellclick row, no static
-- spawn) and 35111 (npcflag 0).
-- Ours: the SmartAI shape and timers (0.2 s to board, 5 s for an unboarded shredder, 1 s after leaving), the dummy's
-- target conditions, showing the gear only on a beaten runaway.
--
-- Why each change:
--  * The old script made the player board "the closest 35129 within 5 yd of the clicked shredder" two seconds after
--    the click, which is when the 2 s cast only just ends: the summon was often not there yet, or another player's or
--    the static one was taken, and the credit was given either way. Now the summoned shredder seats its own summoner.
--  * 35129 carried UNIT_FLAG_IMMUNE_TO_NPC (0x200, mop only). Unit::IsValidAttackTarget refuses every attack between
--    a unit with that flag and a creature no player controls, both ways: a piloted shredder could not hit a sniper, a
--    raider or a scout with Fling Blade, the grenades or Buzzsaw's own cone damage, and they could not hit it.
--  * A spellclick condition on the runaway's health cannot be used: the client is told about the gear per viewer only
--    when the npcflag field is sent (Player::CanSeeSpellClickOn), so the flag itself is added at 1 health instead
--    (a respawn restores the template's npcflag, now 0 as in both TDBs).
--  * 66778's dummy effect hits every unit within 10 yd (TARGET_UNIT_SRC_AREA_ENTRY without conditions). It is now
--    limited to a beaten runaway or a Backup Shredder, and that hit is what removes the used-up one.
--  * An empty shredder never went away and anyone could click into another player's (mop-only spellclick row).
-- Idempotent: absolute UPDATEs; DELETE + INSERT.

-- 35129 Reprogrammed Shredder: template as both TDBs (keeps mop's VehicleId 460).
UPDATE `creature_template` SET `faction` = 35, `npcflag` = 0, `unit_flags` = 32768, `AIName` = 'SmartAI' WHERE `entry` = 35129;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 35129 AND `spell_id` = 66787;
-- The static one (neither TDB spawns 35129: it only exists as the summon of 66778).
DELETE FROM `creature_addon` WHERE `guid` = 242364;
DELETE FROM `creature` WHERE `guid` = 242364 AND `id` = 35129;

DELETE FROM `smart_scripts` WHERE `entryorguid` = 35129 AND `source_type` = 0 AND `id` BETWEEN 2 AND 10;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35129,0,2,3,54,0,100,0,0,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Reprogrammed Shredder - On Summoned - Store Summoner'),
(35129,0,3,4,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Reprogrammed Shredder - Linked - Set React Passive (empty shredder starts no fight)'),
(35129,0,4,5,61,0,100,0,0,0,0,0,0,67,1,200,200,0,0,100,1,0,0,0,0,0,0,0,0,'Reprogrammed Shredder - Linked - Timed Event 1 in 0.2 s'),
(35129,0,5,0,61,0,100,0,0,0,0,0,0,67,2,5000,5000,0,0,100,1,0,0,0,0,0,0,0,0,'Reprogrammed Shredder - Linked - Timed Event 2 in 5 s'),
(35129,0,6,0,59,0,100,0,1,0,0,0,0,86,66787,2,12,1,0,0,1,0,0,0,0,0,0,0,0,'Reprogrammed Shredder - On Timed Event 1 - Summoner casts Pilot a Shredder on self'),
(35129,0,7,0,59,0,100,0,2,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Reprogrammed Shredder - On Timed Event 2 - Despawn if nobody boarded'),
(35129,0,8,0,27,0,100,0,0,0,0,0,0,33,35111,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Reprogrammed Shredder - On Passenger Boarded - Credit Runaway Shredder Captured'),
(35129,0,9,10,28,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Reprogrammed Shredder - On Passenger Removed - Despawn in 1 s');
-- Row 10: Vehicle::RemovePassenger gives every vehicle with a free seat the spellclick flag again; this one has no
-- spellclick row, so the gear would do nothing during its last second.
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35129,0,10,0,61,0,100,0,0,0,0,0,0,83,16777216,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Reprogrammed Shredder - Linked To Id 9 - Remove Npc Flag Spellclick (no dead gear cursor)');
-- Event conditions: SourceGroup = event id + 1. Group 2 (id 1, On Evade - Despawn) is the existing row.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` IN (7, 8) AND `SourceEntry` = 35129 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(22,8,35129,0,0,1,1,66787,0,0,1,'Reprogrammed Shredder - unboarded timeout only while nobody pilots it');

-- 35111 Runaway Shredder: the gear appears when it gives up; the Reprogramming hit removes it.
UPDATE `creature_template` SET `npcflag` = 0, `AIName` = 'SmartAI' WHERE `entry` = 35111;
-- The health gate of an earlier draft of this fix, should a test database hold it.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 35111 AND `SourceEntry` = 66778 AND `ConditionTypeOrReference` = 38;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35111 AND `source_type` = 0 AND `id` BETWEEN 3 AND 9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35111,0,3,4,61,0,100,0,0,0,0,0,0,203,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Runaway Shredder - Linked To Id 2 - Combat Stop'),
(35111,0,4,5,61,0,100,0,0,0,0,0,0,82,16777216,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Runaway Shredder - Linked To Id 3 - Add Npc Flag Spellclick (can be reprogrammed now)'),
(35111,0,5,7,61,0,100,0,0,0,0,0,0,41,60000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Runaway Shredder - Linked To Id 4 - Despawn after 60 sec'),
(35111,0,6,0,8,0,100,1,66778,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Runaway Shredder - On Spellhit Reprogramming - Despawn (replaced by the summoned Reprogrammed Shredder)'),
-- A beaten runaway stays beaten: out of combat a creature regains a third of its health every 2 s
-- (Creature::Regenerate), which would lift it over the 1 % that 66778's dummy asks for before the 2 s cast ends; the
-- runaway would then stay, clickable, for a second free shredder. The flag is not reset by a respawn (it is read from
-- the template only when the creature is created), so the respawn row sets it back.
(35111,0,7,0,61,0,100,0,0,0,0,0,0,102,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Runaway Shredder - Linked To Id 5 - Stop Health Regeneration (stays beaten)'),
(35111,0,8,0,11,0,100,0,0,0,0,0,0,102,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Runaway Shredder - On Respawn - Health Regeneration On');

-- The action bar: Gather Lumber 66795 belongs to 14134 The Captain's Logs only. The mop-only row that also showed it
-- during 14129 goes (no source has a button in the first quest; 14134's text hands the ability out).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 21 AND `SourceGroup` = 35129 AND `SourceEntry` = 66795 AND `ConditionTypeOrReference` = 9 AND `ConditionValue1` = 14129;

-- Bar and gear ask for the quest "in the log", which the old rows spelled CONDITION_QUESTTAKEN (9): true while the
-- quest is INCOMPLETE only. A pilot who lost his shredder with Up a Tree or Defend the Gates! complete and not yet
-- handed in saw no gear on runaways or Backup Shredders, and a fresh shredder boarded in that state had an empty bar.
-- Same rows with CONDITION_QUESTSTATE (47), mask 10 = incomplete or complete.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 21 AND `SourceGroup` = 35129 AND `SourceEntry` IN (66795, 66811, 66868, 66893, 66937);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` IN (35111, 35196) AND `SourceEntry` = 66778;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(21,35129,66795,0,0,47,0,14134,10,0,0,'Reprogrammed Shredder - Gather Lumber while The Captain''s Logs is in the log'),
(21,35129,66811,0,0,47,0,14135,10,0,0,'Reprogrammed Shredder - Buzzsaw while Up a Tree is in the log'),
(21,35129,66811,0,1,47,0,14146,10,0,0,'Reprogrammed Shredder - Buzzsaw while Defend the Gates! is in the log'),
(21,35129,66811,0,2,47,0,14155,10,0,0,'Reprogrammed Shredder - Buzzsaw while Arborcide is in the log'),
(21,35129,66868,0,0,47,0,14135,10,0,0,'Reprogrammed Shredder - Fling Blade while Up a Tree is in the log'),
(21,35129,66868,0,1,47,0,14146,10,0,0,'Reprogrammed Shredder - Fling Blade while Defend the Gates! is in the log'),
(21,35129,66868,0,2,47,0,14155,10,0,0,'Reprogrammed Shredder - Fling Blade while Arborcide is in the log'),
(21,35129,66893,0,0,47,0,14146,10,0,0,'Reprogrammed Shredder - Grenade Launcher while Defend the Gates! is in the log'),
(21,35129,66893,0,1,47,0,14155,10,0,0,'Reprogrammed Shredder - Grenade Launcher while Arborcide is in the log'),
(21,35129,66937,0,0,47,0,14155,10,0,0,'Reprogrammed Shredder - Recharge while Arborcide is in the log'),
(18,35111,66778,0,0,47,0,14129,10,0,0,'Runaway Shredder - gear while Runaway Shredder! is in the log'),
(18,35111,66778,0,1,47,0,14134,10,0,0,'Runaway Shredder - gear while The Captain''s Logs is in the log'),
(18,35111,66778,0,2,47,0,14135,10,0,0,'Runaway Shredder - gear while Up a Tree is in the log'),
(18,35111,66778,0,3,47,0,14146,10,0,0,'Runaway Shredder - gear while Defend the Gates! is in the log'),
(18,35111,66778,0,4,47,0,14155,10,0,0,'Runaway Shredder - gear while Arborcide is in the log'),
(18,35196,66778,0,0,47,0,14134,10,0,0,'Backup Shredder - gear while The Captain''s Logs is in the log'),
(18,35196,66778,0,1,47,0,14135,10,0,0,'Backup Shredder - gear while Up a Tree is in the log'),
(18,35196,66778,0,2,47,0,14146,10,0,0,'Backup Shredder - gear while Defend the Gates! is in the log'),
(18,35196,66778,0,3,47,0,14155,10,0,0,'Backup Shredder - gear while Arborcide is in the log');

-- 35196 Backup Shredder: the same, without the fight.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35196;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35196 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35196,0,0,0,8,0,100,1,66778,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Backup Shredder - On Spellhit Reprogramming - Despawn (replaced by the summoned Reprogrammed Shredder)');

-- 66778 Reprogramming, effect 1 (dummy on the units within 10 yd): a beaten runaway or a Backup Shredder only.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 66778;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,2,66778,0,0,31,0,3,35111,0,0,'Reprogramming - dummy on a Runaway Shredder'),
(13,2,66778,0,0,38,0,1,4,0,0,'Reprogramming - that is beaten (health <= 1 %)'),
(13,2,66778,0,1,31,0,3,35196,0,0,'Reprogramming - dummy on a Backup Shredder');

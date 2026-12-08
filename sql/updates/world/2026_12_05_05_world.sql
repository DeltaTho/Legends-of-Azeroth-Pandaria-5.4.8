-- Northern Stranglethorn: Bloodscalp, Murkgill and Mosh'Ogg abilities and shouts as both TDBs.
--
-- Sourced (TDB 4.4.2 and 12.1.0 smart_scripts / creature_text; ledger ABILITY-UNUSED leads):
-- - Bloodscalp Mystic 701 (Population Con-Troll 26338 / 26751): casts Lightning Bolt 9532, not Throw (row 0).
-- - Bloodscalp Beastmaster 699: shoots (6660 Shoot, ranged, combat-move) instead of one Throw on aggro (row 0).
-- - Murkgill Oracle 4459: heals a hurt friend with Healing Wave 11986 (template spell2; both TDBs at 40 %). New row 4 only:
--   rows 0-3 belong to the hatchling-chain file. Ours: SMART_EVENT_FRIENDLY_HEALTH (deficit 400 hp of a ~900 hp level-25 murloc,
--   40 yd), as the Mystic's heal row in this DB; the TDB form (event 74 with an invoker target) is refused by this core's
--   SmartAIMgr (event 74 accepts only creature / player range targets).
-- - Mosh'Ogg Brute 1142 and Witch Doctor 1144: 15 % aggro line (say), the two lines both TDBs have (broadcast 1927, 1926).
--   1142 had no AI at all.
-- - Bloodscalp Scout 588: the frenzy emote (broadcast 1191) with its Enrage.
-- The Beastmaster's tiger (3612 summons 698 as a guardian on reset in the TDBs) is not added: Unit::SetMinion keeps the old
-- guardian of the same entry, so a reset cast would stack one tiger per evade.
UPDATE `smart_scripts` SET `event_param1`=0,`event_param2`=0,`event_param3`=3400,`event_param4`=4800,`action_param1`=9532,`comment`='Bloodscalp Mystic - In Combat CMC - Cast ''Lightning Bolt'''
 WHERE `entryorguid`=701 AND `source_type`=0 AND `id`=0;
UPDATE `smart_scripts` SET `event_type`=0,`event_param1`=500,`event_param2`=1000,`event_param3`=2000,`event_param4`=2000,`action_param1`=6660,`action_param2`=64,`target_type`=2,`comment`='Bloodscalp Beastmaster - In Combat CMC - Cast ''Shoot'''
 WHERE `entryorguid`=699 AND `source_type`=0 AND `id`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4459 AND `source_type`=0 AND `id`=4;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(4459,0,4,0,14,0,100,0,400,40,25000,35000,0,11,11986,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Murkgill Oracle - Friendly Missing 400 HP - Cast ''Healing Wave''');

DELETE FROM `creature_text` WHERE `CreatureID` IN (1142,1144,588) AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(1142,0,0,'Raaar!!! Me smash $r!',12,0,100,0,0,0,0,1927,0,'Mosh''Ogg Brute - aggro'),
(1142,0,1,'Me smash! You die!',12,0,100,0,0,0,0,1926,0,'Mosh''Ogg Brute - aggro'),
(1144,0,0,'Raaar!!! Me smash $r!',12,0,100,0,0,0,0,1927,0,'Mosh''Ogg Witch Doctor - aggro'),
(1144,0,1,'Me smash! You die!',12,0,100,0,0,0,0,1926,0,'Mosh''Ogg Witch Doctor - aggro'),
(588,0,0,'%s goes into a frenzy!',16,0,100,0,0,0,0,1191,0,'Bloodscalp Scout - enrage');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=1142 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=1142 AND `id`=0) OR (`entryorguid`=1144 AND `id`=2) OR (`entryorguid`=588 AND `id`=1));
UPDATE `smart_scripts` SET `link`=1 WHERE `entryorguid`=588 AND `source_type`=0 AND `id`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(1142,0,0,0,4,0,15,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Mosh''Ogg Brute - On Aggro - Say Line 0'),
(1144,0,2,0,4,0,15,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Mosh''Ogg Witch Doctor - On Aggro - Say Line 0'),
(588,0,1,0,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bloodscalp Scout - Linked - Say Line 0 (frenzy)');

-- Ashenvale (Horde) S3: Mission Improbable 13808 / Krokk 33889 (dossier C 13808, R3).
-- Sourced: the 5.4.8 spell chain and texts; Krokk faction 85 (both TDBs). OURS: the two focus objects at the brazier and
-- Krokk's 120 s stay before he leaves (no source gives a time).
-- Mission Improbable 13808 / Krokk 33889: Krokk appears only at the Smoldering Brazier when the player uses Secret Signal
-- Powder 45710 (wiki Krokk; comments 2010-11-27 [+25], 2013-08-26 [+13]); he is in neither TDB as a spawn.
-- Chain in the 5.4.8 data: 63829 Throw Signal Powder (focus 1604, dummy on nearby entry) -> Smoldering Brazier Bunny 33859
-- -> 63936 Brazier Bunny Flare (the "large explosion") + 63946 Force Cast Summon Krokk on the player -> 63942 Summon Krokk
-- (SummonProperties 1681: ally, personal spawn) at spell_target_position 63942 (2583.25,-3063.91,151.109; both TDBs, in mop).
-- OURS: the focus objects. Neither TDB spawns the brazier or a focus. 63942 also requires focus 1598 ("Gorat's Corpse")
-- near the player (checked for triggered casts too, Spell.cpp CheckCast); 301003 (focus 1598, 20 yd, already spawned at
-- Mor'shan) is placed at the brazier for it.
-- 1) the static Krokk in Splintertree and his extra starter row (scope A hand-off)
DELETE FROM `creature_addon` WHERE `guid`=373657;
DELETE FROM `creature` WHERE `guid`=373657 AND `id`=33889;
DELETE FROM `creature_queststarter` WHERE `id`=33889 AND `quest`=13808;
-- 2) focus objects at the brazier 194613 (2610.64,-3061.02,156.34)
DELETE FROM `gameobject` WHERE `guid` IN (3146500,3146501);
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(3146500,194621,1,331,430,1,1,0,0,2610.64,-3061.02,156.34,0,0,0,0,1,300,100,1),
(3146501,301003,1,331,430,1,1,0,0,2610.64,-3061.02,156.34,0,0,0,0,1,300,100,1);
-- 3) the powder targets the brazier bunny
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=63829;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,63829,0,0,31,0,3,33859,0,0,0,0,'','Throw Signal Powder - Smoldering Brazier Bunny');
-- 4) brazier bunny: idle as both TDBs; flare + force cast on the thrower
UPDATE `creature` SET `MovementType`=0,`wander_distance`=0 WHERE `guid`=237162 AND `id`=33859;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=33859;
DELETE FROM `smart_scripts` WHERE `entryorguid`=33859 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33859,0,0,1,8,0,100,0,63829,0,0,0,0,11,63936,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Smoldering Brazier Bunny - On Spellhit Throw Signal Powder - Cast Brazier Bunny Flare'),
(33859,0,1,0,61,0,100,0,0,0,0,0,0,11,63946,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Smoldering Brazier Bunny - Linked - Cast Force Cast Summon Krokk on invoker');
-- 5) Krokk: faction 85 as both TDBs; lines on arrival and leaving (broadcast 33892 34396 34398 / 33893, wiki Krokk), personal
UPDATE `creature_template` SET `faction`=85,`AIName`='SmartAI' WHERE `entry`=33889;
DELETE FROM `creature_text` WHERE `CreatureID`=33889;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(33889,0,0,'Well, $c, that was... subtle.',12,0,100,0,0,0,0,33892,5,'Krokk - summoned'),
(33889,0,1,'You may wish to put some more signal powder on the brazier next time. I''m not sure they could see that from Orgrimmar....',12,0,100,0,0,0,0,34396,5,'Krokk - summoned'),
(33889,0,2,'When this is over, you may want to brush up on your secrecy skills....',12,0,100,0,0,0,0,34398,5,'Krokk - summoned'),
(33889,1,0,'I must resume my duties, $c.',12,0,100,0,0,0,0,33893,5,'Krokk - leaving');
DELETE FROM `smart_scripts` WHERE `entryorguid`=33889 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33889,0,0,0,54,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,23,0,0,0,0,0,0,0,0,'Krokk - Just Summoned - Say Line 0 to summoner'),
(33889,0,1,2,1,0,100,1,120000,120000,0,0,0,1,1,0,0,0,0,0,23,0,0,0,0,0,0,0,0,'Krokk - OOC 120 s - Say Line 1 to summoner'),
(33889,0,2,0,61,0,100,0,0,0,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Krokk - Linked - Despawn in 3 s');

-- Azshara, A Hello to Arms (24458): Friz Groundspin's airlift is the quest's, with its dialogue, and works for a mounted
-- player.
--
-- Sourced: wiki A_Hello_to_Arms notes (Friz: "Grapplehammer wants me to do WHAT? ... I'll be in my shelter.", option
-- "Just give me the 'copter, Friz.", the autopilot tour of the harbor) and the quest objectives ("Speak with Friz
-- Groundspin for a free airlift"). broadcast_text 36889 is that line; no npc_text carries it in mop or in either TDB.
-- Both TDBs list only the taxi option on menu 10861: what a player without the quest sees.
-- The DBC holds the designed caller, 69793 Force Cast Ride Gyrocopter (FORCE_CAST 69794): the player then casts Summon
-- Gyrocopter triggered (Spell::EffectForceCast), summons 37020 and boards it (SUMMON_CATEGORY_VEHICLE). Until now the
-- SmartAI made the player cast 69794 untriggered, which Spell::CheckCast refuses for a mounted player.
-- Ours: npc_text id 15084 (free, between 15083 of menu 10861 and 15085 of menu 10862); showing the quest text and the
-- copter option only while 24458 is in the log. The quest is complete on accept (its only objective is its own start
-- item), so "in the log" is quest state mask 10 (complete 2 | in progress 8).

DELETE FROM `npc_text` WHERE `ID` = 15084;
INSERT INTO `npc_text` (`ID`,`text0_0`,`text0_1`,`BroadcastTextID0`,`lang0`,`Probability0`,`VerifiedBuild`)
SELECT 15084, b.`Text`, b.`Text1`, 36889, 0, 1, 0 FROM `broadcast_text` b WHERE b.`ID` = 36889;
DELETE FROM `gossip_menu` WHERE `MenuID` = 10861 AND `TextID` = 15084;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`,`VerifiedBuild`) VALUES (10861,15084,0);

DELETE FROM `conditions` WHERE (`SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 10861 AND `SourceEntry` IN (15083,15084))
  OR (`SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10861 AND `SourceEntry` = 0);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,10861,15083,0,0,47,0,24458,10,0,1,0,0,'','Friz Groundspin - default text unless A Hello to Arms is in the log'),
(14,10861,15084,0,0,47,0,24458,10,0,0,0,0,'','Friz Groundspin - airlift text while A Hello to Arms is in the log'),
(15,10861,0,0,0,47,0,24458,10,0,0,0,0,'','Friz Groundspin - copter option only while A Hello to Arms is in the log');

-- Friz force-casts the summon on the player instead of the player's own untriggered cast.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 37005;
UPDATE `smart_scripts` SET `action_param1` = 69793, `action_param2` = 2,
  `comment` = 'Friz Groundspin - On Gossip Select - Cast Force Cast Ride Gyrocopter on Invoker'
WHERE `entryorguid` = 37005 AND `source_type` = 0 AND `id` = 0 AND `action_type` = 11 AND `action_param1` IN (69794, 69793);

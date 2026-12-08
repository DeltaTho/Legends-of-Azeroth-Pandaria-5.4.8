-- Azshara, Secret Lab: Segmentation Fault: Core Dumped (14310). The escort credits whoever is on the quest, and the
-- Azsharite Core says what it is doing.
-- Section B4, dossier B05-secret-lab (14310 claims 1, 2, 4, 5, 6).
-- Unchanged: lever 195683 -> event 22314 -> 69661 -> 68374 summons the Hulking Labgoblin 36136, who summons the
-- Automated Lab Transport 36098 and the Azsharite Core 36105 and pushes; 68389 heats the core, a Fireliminator hit
-- strips the heat, the core's death melts down (68392: 200 fire damage, no credit, the lever works again).
--
-- 1. Credit. Transport id 4 (waypoint 44) cast 68379 Core Delivery Quest Credit (KILL_CREDIT2 36096 to players within
--    60 yd of the caster) at "players within 15 yd": with nobody that close - a player who ran ahead to pre-cool - there
--    was no cast. It now casts on itself.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (36098, 36105, 36136);
UPDATE `smart_scripts` SET `target_type` = 1, `target_param1` = 0, `target_param2` = 0 WHERE `entryorguid` = 36098 AND `source_type` = 0 AND `id` = 4;

-- 2. Core texts. Sourced: broadcast_text 36156 "WARNING: Reactor Core Flushed!", 36170 overheating, 36167 cools off,
--    36171 "at 60 percent integrity...", 36172 dangerously close, 36173 about to go critical, 36176 "%s goes critical!"
--    (Wowhead 2010-11-24, 2010-12-10, 2010-10-09); the 60 % is in the text.
--    Ours: centre-screen emotes (type 41) for the warnings, plain emotes (16, as the wiki has them) for "cools off"
--    and "goes critical"; 40 % and 20 % for 36172 / 36173; 36156 as the core appears; "cools off" only when the spray
--    took heat off (the core has 68380) and at most every 6 s.
--    The integrity lines hang on a 1 s update with a health condition: the core only ever burns itself and is never in
--    combat, SMART_EVENT_HEALTH_PCT is checked in combat only, and "On Damaged" runs before the damage is taken off
--    (Unit::DealDamage), which made each line one 3 s tick late.
--    The spray's rows are in this order on purpose: id 6 (the line, needs the heat aura) runs before id 8 (takes it off).
UPDATE `smart_scripts` SET `link` = 13 WHERE `entryorguid` = 36105 AND `source_type` = 0 AND `id` = 1;
UPDATE `smart_scripts` SET `link` = 7 WHERE `entryorguid` = 36105 AND `source_type` = 0 AND `id` = 3;
UPDATE `smart_scripts` SET `link` = 12 WHERE `entryorguid` = 36105 AND `source_type` = 0 AND `id` = 5;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36105 AND `source_type` = 0 AND `id` BETWEEN 6 AND 13;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36105,0,6,0,8,0,100,0,68283,0,6000,6000,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'q14310 - Azsharite Core - On Spellhit Extinguish while hot - Cools off emote'),
(36105,0,7,0,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'q14310 - Azsharite Core - Linked - Overheating emote'),
(36105,0,8,0,8,0,100,0,68283,0,0,0,0,28,68380,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'q14310 - Hose down the fires'),
(36105,0,9,0,60,0,100,1,1000,1000,1000,1000,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'q14310 - Azsharite Core - On Update at 60 % - Integrity emote'),
(36105,0,10,0,60,0,100,1,1000,1000,1000,1000,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'q14310 - Azsharite Core - On Update at 40 % - Dangerously close emote'),
(36105,0,11,0,60,0,100,1,1000,1000,1000,1000,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'q14310 - Azsharite Core - On Update at 20 % - About to go critical emote'),
(36105,0,12,0,61,0,100,0,0,0,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'q14310 - Azsharite Core - Linked - Goes critical emote'),
(36105,0,13,0,61,0,100,0,0,0,0,0,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'q14310 - Azsharite Core - Linked - Reactor Core Flushed emote');
-- SourceGroup = event id + 1, ConditionTarget 1 = the core; CONDITION_HP_PCT 38 with comparison 4 (lower or equal).
-- A failed condition does not use up a not-repeatable event (ProcessTimedAction only resets the timer).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` IN (7,10,11,12) AND `SourceEntry` = 36105 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,7,36105,0,0,1,1,68380,0,0,0,0,0,'','Azsharite Core - cools off only when there is heat to take off'),
(22,10,36105,0,0,38,1,60,4,0,0,0,0,'','Azsharite Core - integrity line at 60 % health or less'),
(22,11,36105,0,0,38,1,40,4,0,0,0,0,'','Azsharite Core - dangerously close at 40 % health or less'),
(22,12,36105,0,0,38,1,20,4,0,0,0,0,'','Azsharite Core - about to go critical at 20 % health or less');
DELETE FROM `creature_text` WHERE `CreatureID` = 36105;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(36105,0,0,'The Azsharite Core is Overheating - use the Fireliminator to cool it!',41,0,100,0,0,0,0,36170,0,'Azsharite Core'),
(36105,1,0,'The Azsharite Core momentarily cools off.',16,0,100,0,0,0,0,36167,0,'Azsharite Core'),
(36105,2,0,'Azsharite Core at 60 percent integrity...',41,0,100,0,0,0,0,36171,0,'Azsharite Core'),
(36105,3,0,'The Azsharite Core is dangerously close to overheating.',41,0,100,0,0,0,0,36172,0,'Azsharite Core'),
(36105,4,0,'The Azsharite Core is about to go critical!',41,0,100,0,0,0,0,36173,0,'Azsharite Core'),
(36105,5,0,'%s goes critical!',16,0,100,0,0,0,0,36176,0,'Azsharite Core'),
(36105,6,0,'WARNING: Reactor Core Flushed!',41,0,100,0,0,0,0,36156,0,'Azsharite Core');

-- 3. Hulking Labgoblin 36136. Its texts exist already (group 0 "We must push little cart!", group 1 four lines about
--    being hosed); the research draft took them for missing and is not followed. The hosed lines were said on a
--    5-15 s timer whether or not anyone sprayed him. Sourced (Wowhead 2010-12-10 [+10]: "the goblin will comment about
--    getting wet" when the Fireliminator is channelled to the end): he says one when the Fireliminator hits him on the
--    cart (68283 reaches every unit in its circle). Ours: at most every 8 s; 36813 "Chilly tickles!" from the same block joins
--    the group. 36812 "My, that's quite a load you have there." leaves it: the wiki gives that line to Gormungan 36297
--    as the cart passes him (not built here: Gormungan is section B6's).
UPDATE `smart_scripts` SET `event_type` = 8, `event_param1` = 68283, `event_param2` = 0, `event_param3` = 8000, `event_param4` = 8000,
  `comment` = 'q14310 - Hulking Labgoblin - On Spellhit Extinguish - Hosed line'
WHERE `entryorguid` = 36136 AND `source_type` = 0 AND `id` = 8;
DELETE FROM `creature_text` WHERE `CreatureID` = 36136 AND `GroupID` = 1 AND `ID` IN (3,4);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(36136,1,3,'Chilly tickles!',12,0,100,0,0,0,0,36813,0,'Hulking Labgoblin - hosed');

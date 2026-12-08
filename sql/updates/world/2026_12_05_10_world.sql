-- Northern Stranglethorn (Alliance): Spared from Madness (26736) - each opening of the Kurzen cage plays its own rescue.
--
-- Before: the three prisoners were static spawns in the cage (373653-373655, respawn 60 s), shared by everybody. Opening the cage
-- credited the opener and sent SetData to the statics, which walked out, talked and despawned. Anyone could open it (the door's
-- condition is never read for doors), and for 60 s afterwards the cage stood empty: a second player got full credit from an empty
-- cage and saw nothing. Emerine's linked despawn also turned her invisible 1 ms after she began her 3 s teleport cast.
--
-- Sourced (5.4.8 DBCs, the retail design): 82212 / 82213 / 82214 "Spared From Madness: Summon Berrin / Junis / Osborn" summon
-- 43921 / 43920 / 43919 at the cage (spell_target_position already in mop) and remove 82210 "See Quest Invis 1" from the caster;
-- 82210 detects quest invisibility type 7 and is castable only in area 101 (Kurzen's Compound). So in retail the caged three were
-- seen through 82210 while the rescue was in the log, and each opening summoned walking copies.
-- Built:
-- - the cage: credits as before, then the opener casts the three summons (triggered);
-- - the summoned actors: on summon event phase 1, walk out on their existing short paths, lines,
--   Berrin dances, Emerine casts Teleport to Rebel Camp; despawn on its hit as before, now only in phase 1 so the statics stay;
--   a 60 s despawn backstop (ours);
-- - Emerine stays visible through her 3 s cast (despawn 3.5 s instead of 0, C-G);
-- - the statics get Generic Quest Invisibility 1 (49414, type 7, value 1) and 82210 (detection 1000) is given by spell_area in
--   area 101 while 26736 is incomplete. The opener loses 82210 with the summons (and the quest is complete by then), so his statics
--   vanish as his copies step out; other players on the quest still see the three in the cage.
-- Who opens it without the quest gets no credit and no 82210 (as retail). SummonProperties 3011 carries flag 0x10000 =
-- SUMMON_PROP_FLAG_PERSONAL_GROUP_SPAWN, which this core honours (Spell::EffectSummonType: private owner = the opener's group,
-- else the opener): only the opener and his group see the walk-out; everybody else sees an empty cage (or the statics). Being
-- private, the copies cannot be seen or attacked by the Kurzen, so they need no immunity flags (they take the opener's faction).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 204828 AND `source_type` = 1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(204828,1,0,1,70,0,100,0,2,0,0,0,0,33,43919,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kurzen Cage - On GO State Change - Quest Credit Osborn'),
(204828,1,1,2,61,0,100,0,0,0,0,0,0,33,43920,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kurzen Cage - Linked - Quest Credit Emerine'),
(204828,1,2,3,61,0,100,0,0,0,0,0,0,33,43921,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kurzen Cage - Linked - Quest Credit Berrin'),
(204828,1,3,4,61,0,100,0,0,0,0,0,0,85,82214,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kurzen Cage - Linked - Opener casts Spared From Madness: Summon Osborn'),
(204828,1,4,5,61,0,100,0,0,0,0,0,0,85,82213,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kurzen Cage - Linked - Opener casts Spared From Madness: Summon Junis'),
(204828,1,5,0,61,0,100,0,0,0,0,0,0,85,82212,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kurzen Cage - Linked - Opener casts Spared From Madness: Summon Berrin');

DELETE FROM `smart_scripts` WHERE `entryorguid` IN (43919,43920,43921) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43919,0,0,4,54,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Osborn Obnoticus - On Just Summoned - Set Phase 1'),
(43919,0,4,5,61,0,100,0,0,0,0,0,0,53,0,43919,0,0,0,0,1,0,0,0,0,0,0,0,0,'Osborn Obnoticus - Linked - Waypoint Start'),
(43919,0,5,0,61,0,100,0,0,0,0,0,0,41,60000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Osborn Obnoticus - Linked - Despawn after 60 sec (backstop)'),
(43919,0,1,0,58,0,100,0,3,43919,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Osborn Obnoticus - On Waypoint Ended - Say Line 0'),
(43919,0,2,0,8,1,100,0,82223,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Osborn Obnoticus - On SpellHit Teleport to Rebel Camp (summoned) - Despawn'),
(43920,0,0,8,54,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Emerine Junis - On Just Summoned - Set Phase 1'),
(43920,0,8,9,61,0,100,0,0,0,0,0,0,53,0,43920,0,0,0,0,1,0,0,0,0,0,0,0,0,'Emerine Junis - Linked - Waypoint Start'),
(43920,0,9,0,61,0,100,0,0,0,0,0,0,41,60000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Emerine Junis - Linked - Despawn after 60 sec (backstop)'),
(43920,0,1,2,58,0,100,0,2,43920,0,0,0,1,0,5000,0,0,0,0,1,0,0,0,0,0,0,0,0,'Emerine Junis - On Waypoint Ended - Say Line 0'),
(43920,0,2,0,61,0,100,0,0,0,0,0,0,66,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Emerine Junis - Linked - Set Orientation'),
(43920,0,3,0,52,0,100,0,0,43920,0,0,0,1,1,3000,0,0,0,0,1,0,0,0,0,0,0,0,0,'Emerine Junis - On Text Over 0 - Say Line 1'),
(43920,0,4,0,52,0,100,0,1,43920,0,0,0,1,2,2000,0,0,0,0,1,0,0,0,0,0,0,0,0,'Emerine Junis - On Text Over 1 - Say Line 2'),
(43920,0,5,6,52,0,100,0,2,43920,0,0,0,11,82223,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Emerine Junis - On Text Over 2 - Cast Teleport to Rebel Camp'),
(43920,0,6,0,61,0,100,0,0,0,0,0,0,41,3500,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Emerine Junis - Linked - Despawn after the 3 s cast'),
(43921,0,0,7,54,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Berrin Burnquill - On Just Summoned - Set Phase 1'),
(43921,0,7,8,61,0,100,0,0,0,0,0,0,53,0,43921,0,0,0,0,1,0,0,0,0,0,0,0,0,'Berrin Burnquill - Linked - Waypoint Start'),
(43921,0,8,0,61,0,100,0,0,0,0,0,0,41,60000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Berrin Burnquill - Linked - Despawn after 60 sec (backstop)'),
(43921,0,1,2,58,0,100,0,1,43921,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Berrin Burnquill - On Waypoint Ended - Say Line 0'),
(43921,0,2,3,61,0,100,0,0,0,0,0,0,66,0,0,0,0,0,0,19,43920,5,0,0,0,0,0,0,'Berrin Burnquill - Linked - Face Emerine'),
(43921,0,3,0,61,0,100,0,0,0,0,0,0,17,10,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Berrin Burnquill - Linked - Set Emote State 10 (dance)'),
(43921,0,4,5,8,1,100,0,82223,0,0,0,0,17,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Berrin Burnquill - On SpellHit Teleport to Rebel Camp (summoned) - Set Emote State 0'),
(43921,0,5,0,61,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Berrin Burnquill - Linked - Despawn');

-- The caged statics: seen only by players with the rescue in the log, inside the compound.
DELETE FROM `creature_addon` WHERE `guid` IN (373653,373654,373655);
INSERT INTO `creature_addon` (`guid`,`auras`) VALUES (373653,'49414'),(373654,'49414'),(373655,'49414');
DELETE FROM `spell_area` WHERE `spell` = 82210 AND `area` = 101;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(82210,101,26736,0,0,0,2,1,8,11);
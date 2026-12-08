-- Northern Stranglethorn: the Lashtail hatchling eats, digs and finds the Favored Skull (both factions).
--
-- The hatchling 42736 is a private guardian (79648, SummonProperties 2882 flag PERSONAL_SPAWN). Its SmartAI is LoA's own (neither
-- TDB scripts it).
-- F2 I Think She's Hungry 26321 / 26739 (blocked: 0/40 bites for ever). Each Murkgill 4457-4461 and Crystal Spine Basilisk 689 on
--   death summons Generic Trigger LAB 40350 at the corpse; 40350's "On Summoned - Set Data on the closest hatchling" could never
--   find it (NearestCreatureEntryWithLiveStateInObjectRangeCheck skips another player's private object). Now the hatchling looks
--   for the public trigger itself (SMART_EVENT_DISTANCE_CREATURE, 35 yd, every 2 s while idle), charges it (79660, the first bite)
--   and takes three more bites (79661 Kill Credit 42742 to its summoner), then tells the trigger (data 1 1), which tells its
--   corpse, which despawns. The corpses no longer all vanish 7 s after death for everybody (skinning, Control Sample 26733).
--   Sourced: 4 bites per kill, 10 kills, she dashes to each corpse, an eaten corpse vanishes with its loot (2011-05-08 [+45],
--   2010-11-23 [+7], 2010-11-28 [+11], 2010-12-09). Ours: the mechanism, trigger lifetime 10 -> 20 s, data id 1 (the Uldum
--   Tahet 46496 sends data 0 1 / 0 2 to the static triggers there).
-- F3 Favored Skull 26323 / 26745 was offered the moment the hatchling appeared (template npcflag 2). Sourced: at the Bal'lal skull
--   pile she runs to it, grabs a skull and only then offers the quest, skull in mouth (2011-04-28 [+13], 2010-11-24 [+17],
--   2010-12-12 [+12], 2013-02-21). Now npcflag 0; within 15 yd of the pile bunny 42762 (once per summon) she digs, takes the
--   skull (79678, infinite) and becomes a quest giver. A relog loses the skull with the hatchling: back to Bal'lal (as retail).
-- F4 A Nose for This Sort of Thing 26325 / 26746: the dig events were NOT_REPEATABLE and an immune follower never resets, so one
--   fetish per summon (8 egg uses). Sourced: she keeps digging fetishes up along the beach / ruins and tosses them to you
--   (2011-01-21 [+25], 2010-11-24 [+16]). Now repeatable; every activity runs only in the idle phase (1) and sets a busy phase (2),
--   so a running list is never restarted; the two "remove aura" rows were FOLLOW actions on herself: now REMOVE_AURA.
-- Idle phases per faction (walk round 1, ours): a Horde player's hatchling idles in phase 1, an Alliance player's in phase 3 (set
--   on summon from the summoner's team); the Zuuldaian (H) dig spots are watched only in phase 1, the Tkashi (A) ones only in phase 3,
--   meat and the skull pile in both. Every activity raises the phase by one in the same tick it fires (busy: 2 / 4), so a second
--   check in that tick cannot start another list, and its list lowers it again at the end.
-- The leave-with-Mandokir lists (data 0 3 / 0 5 from the runners, 0 4 = despawn) are in the Mandokir file's design: the
-- hatchling follows the runner and despawns at the end of the run, with a 240 s backstop (ours).
-- The meat trigger appears only when the killer's own hatchling is within 50 yd (the search runs from the killer, so only his
-- private hatchling counts): the condition 689 already had (22/1/689), now on the five murlocs too, so a hatchling does not eat
-- other players' corpses and their loot (ours; a pet's killing blow makes no meat).
-- Rows 0 / 1 of 689 and 4457-4461 are rewritten here (the Oracle's heal row 4 is in the Bloodscalp / Murkgill abilities file).
UPDATE `smart_scripts` SET `link`=0, `action_param3`=20000 WHERE `entryorguid` IN (689,4457,4458,4459,4460,4461) AND `source_type`=0 AND `id`=0 AND `action_type`=12;
UPDATE `smart_scripts` SET `event_type`=38, `event_param1`=1, `event_param2`=1, `event_param3`=0, `event_param4`=0, `action_param1`=0,
  `comment`='On Data Set 1 1 (eaten by a Lashtail Hatchling) - Despawn'
  WHERE `entryorguid` IN (689,4457,4458,4459,4460,4461) AND `source_type`=0 AND `id`=1 AND `action_type`=41;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry` IN (4457,4458,4459,4460,4461) AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,4457,0,0,29,0,42736,50,0,0,0,0,'','Murkgill Forager - meat only near the killer''s Lashtail Hatchling'),
(22,1,4458,0,0,29,0,42736,50,0,0,0,0,'','Murkgill Hunter - meat only near the killer''s Lashtail Hatchling'),
(22,1,4459,0,0,29,0,42736,50,0,0,0,0,'','Murkgill Oracle - meat only near the killer''s Lashtail Hatchling'),
(22,1,4460,0,0,29,0,42736,50,0,0,0,0,'','Murkgill Coldbringer - meat only near the killer''s Lashtail Hatchling'),
(22,1,4461,0,0,29,0,42736,50,0,0,0,0,'','Murkgill Warrior - meat only near the killer''s Lashtail Hatchling');
DELETE FROM `smart_scripts` WHERE `entryorguid`=40350 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(40350,0,0,1,38,0,100,0,1,1,0,0,0,45,1,1,0,0,0,0,23,0,0,0,0,0,0,0,0,'Generic Trigger LAB - On Data Set 1 1 (meat eaten) - Set Data 1 1 on summoner'),
(40350,0,1,0,61,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Generic Trigger LAB - Linked - Despawn');

UPDATE `creature_template` SET `npcflag`=0 WHERE `entry`=42736;
DELETE FROM `smart_scripts` WHERE `entryorguid`=42736 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (4273600,4273601,4273602,4273603,4273604,4273605) AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42736,0,0,1,54,0,100,0,0,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Lashtail Hatchling - On Summoned - Store summoner'),
(42736,0,1,2,61,0,100,0,0,0,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Linked - Set Unit Flags Immune to PC/NPC'),
(42736,0,2,3,61,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Linked - Set Run'),
(42736,0,3,4,61,0,100,0,0,0,0,0,0,29,0,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Lashtail Hatchling - Linked - Follow summoner'),
(42736,0,4,0,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Linked - Set Phase 1 (idle, Horde)'),
(42736,0,16,0,54,0,100,0,0,0,0,0,0,22,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - On Summoned by an Alliance player - Set Phase 3 (idle, Alliance)'),
(42736,0,5,6,75,5,100,0,0,40350,35,2000,0,11,79660,0,0,0,0,0,19,40350,35,0,0,0,0,0,0,'Lashtail Hatchling - Meat in 35 yd (idle) - Cast Charge Murloc'),
(42736,0,6,17,61,0,100,0,0,0,0,0,0,23,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Linked - Phase +1 (busy)'),
(42736,0,17,0,61,0,100,0,0,0,0,0,0,80,4273600,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Linked - Run Eat script'),
(42736,0,7,8,75,4,100,0,0,43977,10,2000,0,29,0,0,0,0,0,0,19,43977,10,0,0,0,0,0,0,'Lashtail Hatchling - Tkashi Fetish in 10 yd (idle, Alliance) - Go to it'),
(42736,0,8,18,61,0,100,0,0,0,0,0,0,23,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Linked - Phase +1 (busy)'),
(42736,0,18,0,61,0,100,0,0,0,0,0,0,80,4273601,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Linked - Run Dig (A) script'),
(42736,0,9,10,75,1,100,0,0,42772,10,2000,0,29,0,0,0,0,0,0,19,42772,10,0,0,0,0,0,0,'Lashtail Hatchling - Zuuldaian Fetish in 10 yd (idle, Horde) - Go to it'),
(42736,0,10,19,61,0,100,0,0,0,0,0,0,23,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Linked - Phase +1 (busy)'),
(42736,0,19,0,61,0,100,0,0,0,0,0,0,80,4273602,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Linked - Run Dig (H) script'),
(42736,0,11,12,75,5,100,1,0,42762,15,2000,0,29,0,0,0,0,0,0,19,42762,15,0,0,0,0,0,0,'Lashtail Hatchling - Skull pile in 15 yd (idle, once per summon) - Go to it'),
(42736,0,12,20,61,0,100,0,0,0,0,0,0,23,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Linked - Phase +1 (busy)'),
(42736,0,20,0,61,0,100,0,0,0,0,0,0,80,4273603,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Linked - Run Skull script'),
(42736,0,13,0,38,0,100,0,0,3,0,0,0,80,4273604,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - On Data Set 0 3 (Mandokir H runs) - Run Leave script (H)'),
(42736,0,14,0,38,0,100,0,0,4,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - On Data Set 0 4 (end of the run) - Despawn'),
(42736,0,15,0,38,0,100,0,0,5,0,0,0,80,4273605,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - On Data Set 0 5 (Mandokir A runs) - Run Leave script (A)'),
(4273600,9,0,0,0,0,100,0,0,0,0,0,0,29,0,0,0,0,0,0,19,40350,35,0,0,0,0,0,0,'Lashtail Hatchling - Eat - Stay at the meat'),
(4273600,9,1,0,0,0,100,0,2000,2000,0,0,0,11,79661,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Eat - Cast Eat Murloc Kill Credit'),
(4273600,9,2,0,0,0,100,0,2000,2000,0,0,0,11,79661,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Eat - Cast Eat Murloc Kill Credit'),
(4273600,9,3,0,0,0,100,0,2000,2000,0,0,0,11,79661,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Eat - Cast Eat Murloc Kill Credit'),
(4273600,9,4,0,0,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,40350,10,0,0,0,0,0,0,'Lashtail Hatchling - Eat - Set Data 1 1 on the meat (corpse gone)'),
(4273600,9,5,0,0,0,100,0,0,0,0,0,0,23,0,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Eat - Phase -1 (idle)'),
(4273600,9,6,0,0,0,100,0,0,0,0,0,0,29,0,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Lashtail Hatchling - Eat - Follow summoner'),
(4273601,9,0,0,0,0,100,0,4000,4000,0,0,0,11,79706,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Dig A - Cast Dig Visual'),
(4273601,9,1,0,0,0,100,0,0,0,0,0,0,75,82328,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Dig A - Add Fetish in Mouth Visual (A)'),
(4273601,9,2,0,0,0,100,0,2000,2000,0,0,0,11,79706,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Dig A - Cast Dig Visual'),
(4273601,9,3,0,0,0,100,0,2000,2000,0,0,0,11,79706,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Dig A - Cast Dig Visual'),
(4273601,9,4,0,0,0,100,0,2000,2000,0,0,0,45,0,1,0,0,0,0,19,43977,5,0,0,0,0,0,0,'Lashtail Hatchling - Dig A - Set Data 0 1 on Tkashi Fetish (despawn)'),
(4273601,9,5,0,0,0,100,0,0,0,0,0,0,11,82324,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Dig A - Cast Create Fetish (A)'),
(4273601,9,6,0,0,0,100,0,0,0,0,0,0,28,82328,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Dig A - Remove Fetish in Mouth Visual (A)'),
(4273601,9,7,0,0,0,100,0,0,0,0,0,0,23,0,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Dig A - Phase -1 (idle)'),
(4273601,9,8,0,0,0,100,0,1000,1000,0,0,0,29,0,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Lashtail Hatchling - Dig A - Follow summoner'),
(4273602,9,0,0,0,0,100,0,4000,4000,0,0,0,11,79706,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Dig H - Cast Dig Visual'),
(4273602,9,1,0,0,0,100,0,0,0,0,0,0,75,79702,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Dig H - Add Fetish in Mouth Visual (H)'),
(4273602,9,2,0,0,0,100,0,2000,2000,0,0,0,11,79706,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Dig H - Cast Dig Visual'),
(4273602,9,3,0,0,0,100,0,2000,2000,0,0,0,11,79706,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Dig H - Cast Dig Visual'),
(4273602,9,4,0,0,0,100,0,2000,2000,0,0,0,45,0,1,0,0,0,0,19,42772,5,0,0,0,0,0,0,'Lashtail Hatchling - Dig H - Set Data 0 1 on Zuuldaian Fetish (despawn)'),
(4273602,9,5,0,0,0,100,0,0,0,0,0,0,11,79714,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Dig H - Cast Create Fetish (H)'),
(4273602,9,6,0,0,0,100,0,0,0,0,0,0,28,79702,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Dig H - Remove Fetish in Mouth Visual (H)'),
(4273602,9,7,0,0,0,100,0,0,0,0,0,0,23,0,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Dig H - Phase -1 (idle)'),
(4273602,9,8,0,0,0,100,0,1000,1000,0,0,0,29,0,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Lashtail Hatchling - Dig H - Follow summoner'),
(4273603,9,0,0,0,0,100,0,3000,3000,0,0,0,11,79706,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Skull - Cast Dig Visual'),
(4273603,9,1,0,0,0,100,0,1000,1000,0,0,0,75,79678,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Skull - Add Troll Skull in Mouth Visual'),
(4273603,9,2,0,0,0,100,0,0,0,0,0,0,81,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Skull - Set NpcFlag Questgiver'),
(4273603,9,3,0,0,0,100,0,0,0,0,0,0,23,0,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Skull - Phase -1 (idle)'),
(4273603,9,4,0,0,0,100,0,1000,1000,0,0,0,29,0,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Lashtail Hatchling - Skull - Follow summoner'),
(4273604,9,0,0,0,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Leave H - Set Phase 2 (no more digging/eating)'),
(4273604,9,1,0,0,0,100,0,0,0,0,0,0,29,0,0,0,0,0,0,19,42799,1000,0,0,0,0,0,0,'Lashtail Hatchling - Leave H - Follow Mandokir (H)'),
(4273604,9,2,0,0,0,100,0,240000,240000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Leave H - Despawn (backstop)'),
(4273605,9,0,0,0,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Leave A - Set Phase 2'),
(4273605,9,1,0,0,0,100,0,0,0,0,0,0,29,0,0,0,0,0,0,19,43989,1000,0,0,0,0,0,0,'Lashtail Hatchling - Leave A - Follow Mandokir (A)'),
(4273605,9,2,0,0,0,100,0,240000,240000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lashtail Hatchling - Leave A - Despawn (backstop)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=17 AND `SourceEntry`=42736 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,17,42736,0,0,6,0,469,0,0,0,0,0,'','Lashtail Hatchling - Alliance idle phase only for an Alliance summoner');

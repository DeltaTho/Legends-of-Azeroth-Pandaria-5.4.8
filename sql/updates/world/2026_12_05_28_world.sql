-- Stranglethorn Vale (Cape), Princess Poobah's quests: her things drop at the TDBs' rates, the Skymane Gorillas fight, five bottles of
-- Message in a Bottle, her thanks at the end (internal notes G.md 26603, 26605, 26606, G-G, G-H, G-I, G-K; plan S2).
-- Sourced: 26605 items from Skymane Bonobos 43417 at 75 / 75 / 75 / 50 % (both TDBs; mop ~12 % each); Skymane Gorillas drop them too
-- ("3 gorillas dropped all four", 2011-04-12 [+3]), the gorilla rate is ours (the bonobo rate, less grindy). Skymane Gorilla 2521's
-- template is 537133056 = STUNNED (0x40000) | PREVENT_EMOTES (0x20000000), and Spell::CheckCast fails every cast while STUNNED:
-- both TDBs 0x8000 only. Five
-- Half-Buried Bottles 204406 (both TDBs; mop 2): the three missing spots of TDB 4.4.2 (one "southern-most", reply to 2010-11-28 [+16]).
-- On the 26606 turn-in Poobah says "Thank you again for your aid. May the wind always be at your back..." (2013-07-26 reply on 26606;
-- broadcast 765, her text group 0; the TDBs key the same line on 26603 - the comment's quest is used).
-- Not built (G unknowns): Mukla's barrel throw, Poobah running off for a few minutes.

UPDATE `creature_loot_template` SET `ChanceOrQuestChance`=-75 WHERE `item` IN (59057,59058,59059) AND `entry` IN (43417,2521);
UPDATE `creature_loot_template` SET `ChanceOrQuestChance`=-50 WHERE `item`=59060 AND `entry` IN (43417,2521);

UPDATE `creature_template` SET `unit_flags`=32768 WHERE `entry`=2521;

DELETE FROM `gameobject` WHERE `guid` IN (3158700,3158701,3158702);
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`phaseId`,`phaseGroup`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`,`ScriptName`,`VerifiedBuild`) VALUES
(3158700,204406,0,5287,43,1,1,0,0,-14647.9,194.451,-1.00246,0,0,0,0,1,300,255,1,'',0),
(3158701,204406,0,5287,43,1,1,0,0,-14517,126.283,0.163271,0,0,0,0,1,300,255,1,'',0),
(3158702,204406,0,5287,311,1,1,0,0,-13747.6,-353.359,0.138918,0,0,0,0,1,300,255,1,'',0);

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=2634 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=2634 AND `source_type`=0 AND `id`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2634,0,0,0,20,0,100,0,26606,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Princess Poobah - On Quest ''Mukla''s Demise'' Rewarded - Say Line 0');

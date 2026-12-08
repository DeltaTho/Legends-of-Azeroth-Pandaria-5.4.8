-- Stranglethorn Vale (S5, A2 data): Surkhan, Braddok, and the reward / progress texts of the Zul'Gurub vision quests.
-- Sourced as marked; [ours] where no source settles it (dossier internal notes A2.md).

-- F-9 Surkhan 42811 offers his own quest in mop; Wowhead: Hu'rala is the only starter of 26386.
DELETE FROM `creature_queststarter` WHERE `id`=42811 AND `quest`=26386;

-- F-10 Braddok's Big Brain: Wowhead 698/939 (74 %, counts kills by players off the quest); mop -84.16. Not certain -> the less grindy
-- value (every kill). Respawn: comments 2012-03-12 [+8] "approx 90 sec", reply "changed to 2 min"; mop 300.
UPDATE `creature_loot_template` SET `ChanceOrQuestChance`=-100 WHERE `entry`=42858 AND `item`=58225;
UPDATE `creature` SET `spawntimesecs`=120 WHERE `guid`=183855 AND `id`=42858;

-- F-11 Braddok's aggro / death lines: players quote 42756 on aggro (2010-11-25 [+24], 2011-10-06); 42757 is the next id [inferred
-- attribution]. SmartAI ids 4-5 after the existing 0-3 (AIName is SmartAI already).
DELETE FROM `creature_text` WHERE `CreatureID`=42858;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(42858,0,0,'I have deduced that you must die!',12,0,100,0,0,0,0,42756,0,'Braddok - aggro'),
(42858,1,0,'I should have... predicted... this...',12,0,100,0,0,0,0,42757,0,'Braddok - death');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=42858;
DELETE FROM `smart_scripts` WHERE `entryorguid`=42858 AND `source_type`=0 AND `id` IN (4,5);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42858,0,4,0,4,0,100,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Braddok - On Aggro - Say Line 0'),
(42858,0,5,0,6,0,100,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Braddok - On Death - Say Line 1');
-- F-12 [pass 2] Completion / progress texts. mop has NO quest_offer_reward for 26360/26774 (Mind Control) and 26362/26775 (Be
-- Raptor), no quest_request_items for 26359/26360/26362/26773/26775, and Surkhan's / Ghaliri's reward text lost its leading
-- "<You explain to ... what has happened up to this point.>". Texts from TDB 12.1.0 (26773 / 26775 request texts from TDB 4.4.2,
-- which 12.1.0 lacks); helper R\tmp\A2\offer_texts.py.
-- quest_offer_reward (TDB 12.1.0: ID, Emote1-4, EmoteDelay1-4, RewardText, VerifiedBuild)
DELETE FROM `quest_offer_reward` WHERE `ID` IN (26360,26362,26386,26774,26775,26776);
INSERT INTO `quest_offer_reward` (`ID`,`Emote1`,`Emote2`,`Emote3`,`Emote4`,`EmoteDelay1`,`EmoteDelay2`,`EmoteDelay3`,`EmoteDelay4`,`RewardText`,`VerifiedBuild`) VALUES
(26360,94,273,0,0,0,0,0,0,'Hold on, next part is tough, yes.$b$bLots of chances to fail, yes.$b$bBut $n and $n\'aka going to be reunited... yes they will.',0),
(26362,94,273,0,0,0,0,0,0,'What a shame, yes.$b$bThis is what the spirits wanted, yes.$b$bMaybe when you are stronger, you will go into Zul\'Gurub and take back your $n\'aka from Mandokir, yes.$b$bFor now, Priestess give you this.',0),
(26386,396,396,0,0,0,0,0,0,'<You explain to Surkhan what has happened up to this point.>$b$bIt would seem that Jin\'do has survived, and he is rallying his brothers to once again summon Hakkar into this world.  It was good of you to come to speak with me.$b$bThere is not much we can do now but to wait, and watch.  Jin\'do is weak, and prime for striking, but I must wait for word from Rastakhan before issuing orders.  Until then, you and your raptor will have to wait.',0),
(26774,94,273,0,0,0,0,0,0,'Hold on, next part is tough, yes.$b$bLots of chances to fail, yes.$b$bBut $n and $n\'aka going to be reunited... yes they will.',0),
(26775,94,273,0,0,0,0,0,0,'What a shame, yes.$b$bThis is what the spirits wanted, yes.$b$bMaybe when you are stronger, you will go into Zul\'Gurub and take back your $n\'aka from Mandokir, yes.$b$bFor now, Priestess give you this.',0),
(26776,1,1,0,0,0,0,0,0,'<You explain to Ghaliri what has happened up to this point.>$b$bIt would seem that Jin\'do has survived, and he is rallying his brothers to once again summon Hakkar into this world.  It was good of you to come to speak with me.$b$bThere is not much we can do now but to wait, and watch.  Jin\'do is weak, and prime for striking, but I must wait for word from Rastakhan before issuing orders.  Until then, you and your raptor will have to wait.',0);
-- quest_request_items (TDB 12.1.0: ID, EmoteOnComplete, EmoteOnIncomplete, delays, CompletionText)
DELETE FROM `quest_request_items` WHERE `ID` IN (26359,26360,26362,26773,26775);
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`CompletionText`,`VerifiedBuild`) VALUES
(26359,0,0,'Your vision not Ohgan\'aka\'s, no.$b$bYou are not ready.',0),
(26360,0,0,'Extra-big spells need extra-big brains, yes.',0),
(26362,0,0,'Where is $n\'aka?',0),
(26773,0,0,'Your vision not Ohgan\'aka\'s, no.$b$bYou are not ready.',0),
(26775,0,0,'Where is $n\'aka?',0);

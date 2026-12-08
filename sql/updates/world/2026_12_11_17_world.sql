-- Kezan: Life of the Party (14113 / 14153) - a partygoer is entertained only by what it asks for, and the 35186 guests ask for
-- what they want (dossier KB, KB-2).
--
-- Mop: each spellhit row of 35175 / 35186 (66909 Bubbly ... 66913 Hors d'oeuvres) removes the need aura, makes the guest happy
-- and gives the credit whether or not the guest had that need. 35186's SmartAI was copied from 35175 (needs said from groups
-- 0/2/4/6/8, replies from 1/3/5/7/9), but its creature_text has the TDB layout (needs 0 dance, 1 bucket, 2 refill, 3
-- fireworks, 4 food; replies 5-9), so a 35186 guest that wants a refill says "If only I had someone to dance with" and so on.
-- Some need groups also hold a stray reply line (35186 groups 0-3 ID 1; 35175 groups 0, 2, 8 ID 1).
-- Sourced: Wowhead 2011-01-08 [+4] (a wrong action does nothing), quest text; TDB 12.1.0 creature_text 35186 (layout above,
-- one line per need group).
-- Ours: the conditions (need aura on the guest, ConditionTarget 1); 35175's stray replies are moved into the matching reply
-- group (35419 / 35420 -> bubbly replies 1, 35436 -> food replies 9) rather than dropped.
-- Walk K3-W1: the need lines (ids 17-21, on the need aura) targeted the invoker; a has-aura event has none on a fresh guest, so
-- SMART_ACTION_TALK found no talker and the guests never said what they wanted. They now target the guest itself (target 1).
-- The needs: id 22's random actionlist picks among all five (3517501-3517505: bubbly, bucket, dance, fireworks, food).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry` IN (35175,35186) AND `SourceGroup` IN (1,4,7,10,13) AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,35175,0,0,1,1,75042,0,0,0,0,0,'','Kezan Partygoer: Bubbly only for a guest that wants a refill'),
(22,4,35175,0,0,1,1,75044,0,0,0,0,0,'','Kezan Partygoer: Bucket only for a guest that needs a bucket'),
(22,7,35175,0,0,1,1,75046,0,0,0,0,0,'','Kezan Partygoer: Dance only for a guest that wants to dance'),
(22,10,35175,0,0,1,1,75048,0,0,0,0,0,'','Kezan Partygoer: Fireworks only for a guest that wants fireworks'),
(22,13,35175,0,0,1,1,75050,0,0,0,0,0,'','Kezan Partygoer: Hors d''oeuvres only for a hungry guest'),
(22,1,35186,0,0,1,1,75042,0,0,0,0,0,'','Kezan Partygoer: Bubbly only for a guest that wants a refill'),
(22,4,35186,0,0,1,1,75044,0,0,0,0,0,'','Kezan Partygoer: Bucket only for a guest that needs a bucket'),
(22,7,35186,0,0,1,1,75046,0,0,0,0,0,'','Kezan Partygoer: Dance only for a guest that wants to dance'),
(22,10,35186,0,0,1,1,75048,0,0,0,0,0,'','Kezan Partygoer: Fireworks only for a guest that wants fireworks'),
(22,13,35186,0,0,1,1,75050,0,0,0,0,0,'','Kezan Partygoer: Hors d''oeuvres only for a hungry guest');

-- 35186: need lines (on the need aura) and replies (on the right action) from its own groups
UPDATE `smart_scripts` SET `target_type`=1 WHERE `entryorguid` IN (35175,35186) AND `source_type`=0 AND `id` IN (17,18,19,20,21) AND `event_type`=23;
UPDATE `smart_scripts` SET `action_param1`=2 WHERE `entryorguid`=35186 AND `source_type`=0 AND `id`=17;
UPDATE `smart_scripts` SET `action_param1`=1 WHERE `entryorguid`=35186 AND `source_type`=0 AND `id`=18;
UPDATE `smart_scripts` SET `action_param1`=0 WHERE `entryorguid`=35186 AND `source_type`=0 AND `id`=19;
UPDATE `smart_scripts` SET `action_param1`=3 WHERE `entryorguid`=35186 AND `source_type`=0 AND `id`=20;
UPDATE `smart_scripts` SET `action_param1`=4 WHERE `entryorguid`=35186 AND `source_type`=0 AND `id`=21;
UPDATE `smart_scripts` SET `action_param1`=5 WHERE `entryorguid`=35186 AND `source_type`=0 AND `id`=2;
UPDATE `smart_scripts` SET `action_param1`=6 WHERE `entryorguid`=35186 AND `source_type`=0 AND `id`=5;
UPDATE `smart_scripts` SET `action_param1`=7 WHERE `entryorguid`=35186 AND `source_type`=0 AND `id`=8;
UPDATE `smart_scripts` SET `action_param1`=8 WHERE `entryorguid`=35186 AND `source_type`=0 AND `id`=11;
UPDATE `smart_scripts` SET `action_param1`=9 WHERE `entryorguid`=35186 AND `source_type`=0 AND `id`=14;
DELETE FROM `creature_text` WHERE `CreatureID`=35186 AND `GroupID` IN (0,1,2,3) AND `ID`=1;

-- 35175: stray replies out of the need groups
DELETE FROM `creature_text` WHERE `CreatureID`=35175 AND ((`GroupID` IN (0,2,8) AND `ID`=1) OR (`GroupID`=1 AND `ID` IN (2,3)) OR (`GroupID`=9 AND `ID`=2));
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(35175,1,2,'This sparkling white wine is delicious! Wherever did you get it?',12,0,100,0,0,0,0,35419,0,'Kezan Partygoer - bubbly reply'),
(35175,1,3,'I think this one will have to be my last. I''m driving home after the party.',12,0,100,0,0,0,0,35420,0,'Kezan Partygoer - bubbly reply'),
(35175,9,2,'Nom, nom, nom!',12,0,100,0,0,0,0,35436,0,'Kezan Partygoer - food reply');

-- Stonetalon Mountains (Horde), S4 / E-5: 26099 Is This Justice? - Cliffwalker calls Grebo out; Grebo and his guards attack.
-- Zone: stonetalon-mountains
-- Sourced: the objective "Defend yourself." = General Grebo x1 (TDB 12.1.0 quest_objectives 334767; mop and TDB 4.4.2 have
-- none, so the quest completed on accept); every line, speaker and the order (comment 2011-09-29 [+28], broadcast
-- 41959-41979); Cliffwalker's spells (his SmartAI rows, moved into npc_stonetalon_cliffwalker unchanged in effect).
-- Ours: the script (summoned Grebo and guards, factions, timings, credit radius, restart), the sparring limit on the tauren.

-- The objective (ships with the event, never alone: without it nothing could give the credit)
DELETE FROM `quest_objective` WHERE `questId` = 26099;
INSERT INTO `quest_objective` (`questId`, `id`, `index`, `type`, `objectId`, `amount`, `flags`, `description`) VALUES
(26099, 334767, 0, 0, 42050, 1, 0, '');

-- High Chieftain Cliffwalker: the event controller (C++ in place of his three SmartAI rows: Wrath, Rejuvenation below 40 %,
-- Moonfire, same spells and timers)
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_stonetalon_cliffwalker' WHERE `entry` = 42039;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 42039 AND `source_type` = 0;

-- Grebo's copies and the guards hit the tauren, but NPC damage never kills them (they are quest givers / enders)
DELETE FROM `creature_sparring_template` WHERE `creature_id` IN (42039, 42047);
INSERT INTO `creature_sparring_template` (`creature_id`, `health_limit_pct`, `comment`) VALUES
(42039, 25, 'High Chieftain Cliffwalker - 26099 Is This Justice?: fights Grebo, never killed by NPCs (quest giver / ender)'),
(42047, 25, 'Masha Cliffwalker - 26099 Is This Justice?: fights Grebo, never killed by NPCs (quest giver / ender)');

DELETE FROM `creature_text` WHERE `CreatureID` = 42039 AND `GroupID` BETWEEN 0 AND 7;
DELETE FROM `creature_text` WHERE `CreatureID` = 42050 AND `GroupID` BETWEEN 0 AND 6;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(42039, 0, 0, '%s sighs.', 16, 0, 100, 0, 0, 0, 0, 41959, 0, 'High Chieftain Cliffwalker - 26099 start'),
(42039, 1, 0, 'Oh Masha...', 12, 0, 100, 1, 0, 0, 0, 41960, 0, 'High Chieftain Cliffwalker - 26099'),
(42039, 2, 0, 'GENERAL! Come out from your tent and face me!', 14, 0, 100, 0, 0, 0, 0, 41963, 0, 'High Chieftain Cliffwalker - 26099'),
(42039, 3, 0, 'Did you lose this, General?', 12, 0, 100, 1, 0, 0, 0, 41970, 0, 'High Chieftain Cliffwalker - 26099'),
(42039, 4, 0, '$n found it.', 12, 0, 100, 1, 0, 0, 0, 41972, 0, 'High Chieftain Cliffwalker - 26099'),
(42039, 5, 0, 'On the corpse of my only child, you miserable son of a pig.', 12, 0, 100, 1, 0, 0, 0, 41973, 0, 'High Chieftain Cliffwalker - 26099'),
(42039, 6, 0, 'That was for my son!', 12, 0, 100, 0, 0, 0, 0, 41978, 0, 'High Chieftain Cliffwalker - 26099 Grebo dead'),
(42039, 7, 0, 'Masha, we have to run. We must get far away from here. They will come for us.', 12, 0, 100, 1, 0, 0, 0, 41979, 0, 'High Chieftain Cliffwalker - 26099 end'),
(42050, 0, 0, 'Foolish old tauren, you dare display such disrespect?!', 12, 0, 100, 0, 0, 0, 0, 41968, 0, 'General Grebo - 26099, out of his tent'),
(42050, 1, 0, 'What is the meaning of this interruption?', 12, 0, 100, 6, 0, 0, 0, 41969, 0, 'General Grebo - 26099'),
(42050, 2, 0, 'My insignia! Yes. I did lose it. Where did you find it, tauren?', 12, 0, 100, 1, 0, 0, 0, 41971, 0, 'General Grebo - 26099'),
(42050, 3, 0, '%s laughs.', 16, 0, 100, 11, 0, 0, 0, 41974, 0, 'General Grebo - 26099'),
(42050, 4, 0, 'Your boy was weak. Spineless. Just like his father.', 12, 0, 100, 1, 0, 0, 0, 41975, 0, 'General Grebo - 26099'),
(42050, 5, 0, 'And as for you, $n, disappointing. You are a disgrace to the Horde!', 12, 0, 100, 25, 0, 0, 0, 41976, 0, 'General Grebo - 26099'),
(42050, 6, 0, 'The punishment for you all is DEATH!', 12, 0, 100, 15, 0, 0, 0, 41977, 0, 'General Grebo - 26099, attacks');

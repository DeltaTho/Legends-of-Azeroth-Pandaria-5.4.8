-- Stonetalon Mountains (Horde), S4 fix round 1: Cliffwalker Post lines that need no phase, and 26134's order.
-- Zone: stonetalon-mountains
-- Sourced: the argument when the 26077 balloon arrives (comments 2010-11-24 [+12/+17], 2010-12-06 [+10]; BT 41940-41946,
-- order from the [+17] comment); Masha's grief at the 26098 turn-in (wiki Betrayal at the Grove notes: "As you turn in the
-- quest, Masha Cliffwalker cries"; BT 41956-41958); 26134 Nothing Left for You Here follows 26115 (wiki questbox
-- "previous=To Be Horde...", quest text "I must lay Masha's body to rest"). Ours: who says 41956 as a yell with a cry, the
-- timings (npc_stonetalon_cliffwalker).

-- 26134: offered only after 26115 (it was offered from the moment a player reached the post)
INSERT INTO `quest_template_addon` (`ID`, `PrevQuestID`) VALUES (26134, 26115)
ON DUPLICATE KEY UPDATE `PrevQuestID` = 26115;

DELETE FROM `creature_text` WHERE `CreatureID` = 42039 AND `GroupID` IN (8, 13, 14, 15);
DELETE FROM `creature_text` WHERE `CreatureID` = 42050 AND `GroupID` BETWEEN 10 AND 12;
DELETE FROM `creature_text` WHERE `CreatureID` = 42047 AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(42039, 13, 0, 'Your claims are outrageous, General.', 12, 0, 100, 1, 0, 0, 0, 41940, 0, 'High Chieftain Cliffwalker - 26077 arrival argument'),
(42039, 14, 0, 'The only thing you will find at Thal''darah Grove are terrified young druids. They have no weapon of mass destruction.', 12, 0, 100, 1, 0, 0, 0, 41941, 0, 'High Chieftain Cliffwalker - 26077 arrival argument'),
(42050, 10, 0, 'Careful, tauren, your words could be construed as treason.', 12, 0, 100, 1, 0, 0, 0, 41942, 0, 'General Grebo - 26077 arrival argument'),
(42050, 11, 0, 'My scouts have informed me that the grove holds a powerful weapon. A weapon that the Alliance will use against us if they are not stopped.', 12, 0, 100, 1, 0, 0, 0, 41944, 0, 'General Grebo - 26077 arrival argument'),
(42050, 12, 0, 'Furthermore, I am here by the authority of Overlord Krom''gar, who was himself appointed by our Warchief, Garrosh Hellscream. You will do his bidding or suffer the consequences.', 12, 0, 100, 1, 0, 0, 0, 41945, 0, 'General Grebo - 26077 arrival argument'),
(42039, 15, 0, 'I have sent my boy to Thal''darah Grove to fetch you proof. You will soon see that they pose no threat to us.', 12, 0, 100, 1, 0, 0, 0, 41946, 0, 'High Chieftain Cliffwalker - 26077 arrival argument'),
(42047, 0, 0, 'My baby boy... NO!!!!! WHY!???', 14, 0, 100, 18, 0, 0, 0, 41956, 0, 'Masha Cliffwalker - 26098 turn-in, cries'),
(42039, 8, 0, 'Masha, go to our tent and hide yourself away.', 12, 0, 100, 1, 0, 0, 0, 41957, 0, 'High Chieftain Cliffwalker - 26098 turn-in'),
(42047, 1, 0, 'I will not leave you! Do not forget that I am the huntress in this family!', 12, 0, 100, 5, 0, 0, 0, 41958, 0, 'Masha Cliffwalker - 26098 turn-in');

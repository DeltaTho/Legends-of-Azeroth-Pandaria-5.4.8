-- Stonetalon Mountains (Horde), S4 / E-6: 26115 To Be Horde... - the finale at Cliffwalker Post as a summoned scene.
-- Zone: stonetalon-mountains
-- Sourced: every line, speaker and sound (broadcast 42029-42077; order and actions from comments 2011-05-01 [+89] and
-- 2011-05-18 [+26]); the credit spell 78671 (KILL_CREDIT2 42124, friendly players within 20 yd of the caster).
-- Ours: the script npc_stonetalon_kromgar_finale (the static Krom'gar directs, every actor is a summoned copy; positions,
-- routes, timings, the explosion visual, the restart). The Cliffwalker Post phase design (plan Q1) is not touched.

UPDATE `creature_template` SET `ScriptName` = 'npc_stonetalon_kromgar_finale' WHERE `entry` = 42106;

DELETE FROM `creature_text` WHERE `CreatureID` = 42106 AND `GroupID` BETWEEN 0 AND 4;
DELETE FROM `creature_text` WHERE `CreatureID` = 42039 AND `GroupID` BETWEEN 10 AND 12;
DELETE FROM `creature_text` WHERE `CreatureID` = 42124 AND `GroupID` BETWEEN 0 AND 19;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(42106, 0, 0, 'Watch now, Cliffwalker, as this battle comes to its glorious conclusion.', 12, 0, 100, 0, 0, 20788, 0, 42029, 0, 'Overlord Krom''gar - 26115 start'),
(42106, 1, 0, 'Look upon the world, Cliffwalker, and see the might of the Horde!', 12, 0, 100, 0, 0, 20789, 0, 42045, 0, 'Overlord Krom''gar - 26115 after the bomb'),
(42106, 2, 0, 'Warchief! I... I was carrying out your command!', 12, 0, 100, 0, 0, 20790, 0, 42049, 0, 'Overlord Krom''gar - 26115'),
(42106, 3, 0, 'Warchief... Sir... I...', 12, 0, 100, 0, 0, 20791, 0, 42053, 0, 'Overlord Krom''gar - 26115'),
(42106, 4, 0, 'No, Warchief!', 12, 0, 100, 0, 0, 20792, 0, 42055, 0, 'Overlord Krom''gar - 26115'),
(42039, 10, 0, 'You are about to cross a terrible threshold, Krom''gar. May the Earth Mother have mercy on your soul.', 12, 0, 100, 0, 0, 21554, 0, 42030, 0, 'High Chieftain Cliffwalker - 26115'),
(42039, 11, 0, 'Wait, Warchief! Please! $n was the hero responsible for uncovering this corruption. $g He:She; tried to stop Krom''gar!', 12, 0, 100, 0, 0, 21555, 0, 42067, 0, 'High Chieftain Cliffwalker - 26115'),
(42039, 12, 0, 'Have mercy, Warchief.', 12, 0, 100, 0, 0, 21556, 0, 42068, 0, 'High Chieftain Cliffwalker - 26115'),
(42124, 0, 0, 'What have you done, Krom''gar?', 12, 0, 100, 0, 0, 20520, 0, 42047, 0, 'Garrosh Hellscream - 26115'),
(42124, 1, 0, 'My command?', 12, 0, 100, 0, 0, 20521, 0, 42050, 0, 'Garrosh Hellscream - 26115'),
(42124, 2, 0, 'Was my command to murder innocents, Krom''gar?', 12, 0, 100, 0, 0, 20522, 0, 42051, 0, 'Garrosh Hellscream - 26115'),
(42124, 3, 0, 'Am I a murderer, Krom''gar?', 12, 0, 100, 0, 0, 20523, 0, 42054, 0, 'Garrosh Hellscream - 26115'),
(42124, 4, 0, 'Then I ask you again: WHAT HAVE YOU DONE!', 12, 0, 100, 0, 0, 20524, 0, 42056, 0, 'Garrosh Hellscream - 26115'),
(42124, 5, 0, 'I sent you into Stonetalon Mountains with an army.  Your orders were to secure this land for the Horde.', 12, 0, 100, 0, 0, 20525, 0, 42057, 0, 'Garrosh Hellscream - 26115'),
(42124, 6, 0, 'Instead, you laid waste to the land. Murdered innocents. Children even...', 12, 0, 100, 0, 0, 20526, 0, 42058, 0, 'Garrosh Hellscream - 26115'),
(42124, 7, 0, 'I spent a very long time in Northrend, Krom''gar. I learned much about the Horde in that time.', 12, 0, 100, 0, 0, 20527, 0, 42059, 0, 'Garrosh Hellscream - 26115'),
(42124, 8, 0, 'While there, a wise old war hero told me something that I would carry with me forever...', 12, 0, 100, 0, 0, 20528, 0, 42060, 0, 'Garrosh Hellscream - 26115'),
(42124, 9, 0, '"Honor," Krom''gar, "No matter how dire the battle... never forsake it."', 12, 0, 100, 0, 0, 20529, 0, 42061, 0, 'Garrosh Hellscream - 26115'),
(42124, 10, 0, 'Overlord Krom''gar, you have disgraced the Horde.', 12, 0, 100, 0, 0, 20530, 0, 42062, 0, 'Garrosh Hellscream - 26115'),
(42124, 11, 0, 'You have brought shame to us as a people.', 12, 0, 100, 0, 0, 20531, 0, 42063, 0, 'Garrosh Hellscream - 26115'),
(42124, 12, 0, 'By my right as Warchief, I hereby relieve you of duty.', 12, 0, 100, 0, 0, 20532, 0, 42064, 0, 'Garrosh Hellscream - 26115'),
(42124, 13, 0, 'YOU ARE DISMISSED.', 12, 0, 100, 0, 0, 20533, 0, 42065, 0, 'Garrosh Hellscream - 26115'),
(42124, 14, 0, 'And you, $r!', 12, 0, 100, 0, 0, 20536, 0, 42066, 0, 'Garrosh Hellscream - 26115'),
(42124, 15, 0, 'Mercy... Your wife and child were murdered. Your kin wiped out. Your home burned to the ground.', 12, 0, 100, 0, 0, 20537, 0, 42069, 0, 'Garrosh Hellscream - 26115'),
(42124, 16, 0, 'Mercy... Chieftain, on this day I learn from you.', 12, 0, 100, 0, 0, 20538, 0, 42070, 0, 'Garrosh Hellscream - 26115'),
(42124, 17, 0, '$n, Krom''gar''s army is no more. Your rank no longer has meaning. If you wish to truly help the Horde, your considerable power could be used in Desolace or in the Southern Barrens.', 12, 0, 100, 0, 0, 20539, 0, 42075, 0, 'Garrosh Hellscream - 26115'),
(42124, 18, 0, 'The choice is yours to make.', 12, 0, 100, 0, 0, 20540, 0, 42076, 0, 'Garrosh Hellscream - 26115'),
(42124, 19, 0, 'Let honor guide you, $n. Do not forget that Hellscream''s eyes are always upon you.', 12, 0, 100, 0, 0, 20541, 0, 42077, 0, 'Garrosh Hellscream - 26115');

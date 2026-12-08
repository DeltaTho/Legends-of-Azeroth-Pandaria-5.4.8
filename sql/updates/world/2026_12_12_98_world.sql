-- Lost Isles, 25251 Final Confrontation: the Ultimate Footbomb Uniform warns a rider who strays and is lost after ~15 s
-- (dossier L6 E6a; plan LI-C3).
--
-- Sourced: comment 2013-12-25 [+6] ("you also get a message that you need to return to the Slave Pits if you stray too far,
-- and you get about 15-20 seconds before you lose the suit"); DBC 69513 "Final Confrontation: Out of Bounds Exit
-- Controller" (orphan). Ours: the wording of the warning (no sniffed text), the areas (Slave Pits 4956 + Gallywix Docks
-- 4954) and the plain exit; the C++ is npc_lovolc_ultimate_footbomb_uniform.
UPDATE `creature_template` SET `ScriptName` = 'npc_lovolc_ultimate_footbomb_uniform' WHERE `entry` = 39598;
DELETE FROM `creature_text` WHERE `CreatureID` = 39598 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `SoundType`, `BroadcastTextId`, `TextRange`, `comment`) VALUES
(39598, 0, 0, 'You are straying too far! Return to the Slave Pits or the Gallywix Docks, or you will lose the Ultimate Footbomb Uniform!', 42, 0, 100, 0, 0, 0, 0, 0, 0, 'Ultimate Footbomb Uniform - out of bounds warning to the rider (ours, LI-C3)');

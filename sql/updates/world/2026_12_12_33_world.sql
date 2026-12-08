-- Lost Isles: Thrall's other storm yells and the cyclone's "Heading to the Wild Overlook." (dossier L2 F14, 14243 Warchief's Revenge).
--
-- Texts only, for LI-C1's scripts (npc_li_thrall_warchief / npc_tornade_gob), which say them:
--   Thrall 36161 group 2: four yells, one at random (wiki Warchief's Revenge notes; BroadcastText 36199, 36201, 36202, 36203;
--   groups 0/1 = TDB 36198 / 36200 are said on accept and stay). Sound 0: the TDB holds sounds only for 36198 / 36200.
--   Cyclone of the Elements 36178 group 0: boss whisper "Heading to the Wild Overlook." (BroadcastText 40144; comment 2011-01-22,
--   wiki) to the rider when the ride ends at 50 kills.
-- Ours: one random group for the four yells, the whisper type for 40144.
DELETE FROM `creature_text` WHERE `CreatureID` = 36161 AND `GroupID` = 2;
DELETE FROM `creature_text` WHERE `CreatureID` = 36178 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(36161,2,0,'Power of the ocean, heed my call!',14,0,100,0,0,0,0,36199,0,'Thrall - Warchief''s Revenge storm'),
(36161,2,1,'Speed of the storm, heed my call!',14,0,100,0,0,0,0,36201,0,'Thrall - Warchief''s Revenge storm'),
(36161,2,2,'Winds of boundless fury, unleash your tempest upon the Alliance!',14,0,100,0,0,0,0,36202,0,'Thrall - Warchief''s Revenge storm'),
(36161,2,3,'Sons of Stormwall, descend and destroy those who would prevent me from protecting this world!',14,0,100,0,0,0,0,36203,0,'Thrall - Warchief''s Revenge storm'),
(36178,0,0,'Heading to the Wild Overlook.',42,0,100,0,0,0,0,40144,0,'Cyclone of the Elements - Warchief''s Revenge done (to the rider)');

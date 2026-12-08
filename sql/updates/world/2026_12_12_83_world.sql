-- Lost Isles 14243 Warchief's Revenge: voice and range of Thrall's storm yells (LI-C1, dossier L2 F14).
--
-- The texts themselves are LI-Q1's (2026_12_12_33: Thrall 36161 group 2 = broadcast 36199 36201 36202 36203, one at random;
-- Cyclone of the Elements 36178 group 0 = boss whisper 40144 "Heading to the Wild Overlook."). The script (zone_lost_isles.cpp,
-- loi_npc_cyclone) says group 2 every 15 s to the rider and group 0 when the ride turns for the Overlook.
-- Inferred: the sounds 20142 20144 20145 20146 (SoundEntries VO_QE_DT_Thrall_LIEvent03/05/06/07; the TDB pairs 36198->20141
-- and 36200->20143 put the broadcast ids and the LIEvent sounds in the same order).
-- Ours: personal range (TextRange 5) for group 2: Thrall is a shared NPC and each rider has his own 15 s timer, so other
-- riders would hear every rider's yells.
UPDATE `creature_text` SET `Sound`=20142, `TextRange`=5 WHERE `CreatureID`=36161 AND `GroupID`=2 AND `BroadcastTextId`=36199;
UPDATE `creature_text` SET `Sound`=20144, `TextRange`=5 WHERE `CreatureID`=36161 AND `GroupID`=2 AND `BroadcastTextId`=36201;
UPDATE `creature_text` SET `Sound`=20145, `TextRange`=5 WHERE `CreatureID`=36161 AND `GroupID`=2 AND `BroadcastTextId`=36202;
UPDATE `creature_text` SET `Sound`=20146, `TextRange`=5 WHERE `CreatureID`=36161 AND `GroupID`=2 AND `BroadcastTextId`=36203;

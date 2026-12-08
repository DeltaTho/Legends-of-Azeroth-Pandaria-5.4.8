-- Lost Isles (LI-C2): 24817 A Goblin in Shark's Clothing - the Dire Strait boundary (dossier L3 B4; C++ loi_npc_mechashark).
-- What the player sees: steering the Mechashark out of the Dire Strait gives the 15 s "Leaving Dire Strait Warning";
-- still outside when it ends, he is thrown out and lands on the beach by the controllers, the shark gone. A destroyed
-- shark throws him onto the same beach.
-- Sourced: comments 2012-11-15 (leave the strait -> warned, the shark falls apart) and 2012-09-01 (shark dies -> ejected
-- back to land); spells 71749 Leaving Dire Strait Warning, 71690 / 71685 Involuntary Exit (jump to a DB point).
-- Ours: the point - no spell_target_position for 71685 in mop or either TDB; the beach at the middle Mechashark X-Steam
-- Controller (gameobject 168991, 915.6 2414.6) where the player took the shark.
UPDATE `creature_template` SET `ScriptName` = 'npc_li_mechashark', `AIName` = '' WHERE `entry` = 38318;
DELETE FROM `spell_target_position` WHERE `id` = 71685 AND `effIndex` = 0;
INSERT INTO `spell_target_position` (`id`,`effIndex`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(71685, 0, 648, 915.6, 2410.0, 1.0, 4.7);

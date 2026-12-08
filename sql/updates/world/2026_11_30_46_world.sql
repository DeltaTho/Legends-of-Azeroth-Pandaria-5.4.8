-- Ashenvale: Thunder Peak's two turn-in NPCs (dossier F, F-10). Stikwad 34512 (Horde, ender of 13879 / 13888) and Sabina
-- Pilgrim 34283 (Alliance) stand on one spot, each hostile to the other faction (Stikwad, with no AIName and not civilian,
-- attacked Alliance players doing the neutral quests there). The 5.4.8 DBC has a pair of faction invisibilities for this:
-- 65175 "Thunder Peak: Invisibility - Horde" (type 8) / 65176 "See Invisibility - Horde", 65097 / 65098 the Alliance pair
-- (type 7). Sourced: 65097 on Sabina, as both TDBs (creature_template_addon). Ours: 65175 on Stikwad (he is in neither TDB box,
-- consistent with a Horde-only invisibility the sniffing client could not see) and the two spell_area detections by faction
-- in area 4690 (no other type-7/8 invisible creature there). The invisibility only hides Stikwad; it does not stop him
-- seeing and attacking an Alliance player (the core's aggro checks only the creature's own sight), so he is also
-- IMMUNE_TO_PC | IMMUNE_TO_NPC (768, as Sabina; ours, both TDBs keep 512): he starts no fight, gossip and turn-in still work
-- (fix round 1, review W1 / M1).
UPDATE `creature_template_addon` SET `auras`='65175' WHERE `entry`=34512;
UPDATE `creature_template_addon` SET `auras`='65097' WHERE `entry`=34283;
DELETE FROM `spell_area` WHERE `spell` IN (65176,65098) AND `area`=4690;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(65176,4690,0,0,0,33555378,2,1,0,0),
(65098,4690,0,0,0,18875469,2,1,0,0);
UPDATE `creature_template` SET `unit_flags`=`unit_flags`|256 WHERE `entry`=34512;

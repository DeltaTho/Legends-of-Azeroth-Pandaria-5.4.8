-- Lost Isles 14236 Weed Whacker: killing a Strangle Vine frees its Orc Scout (LI-C1, dossier L2 F5).
--
-- Sourced: comment 2010-12-10 [+18] ("about half live and thank you while the other half die"); the five thank-you lines are
-- 36042's creature_text groups 0-4 already (wiki Weed Whacker notes). Each vine 35995 carries a 36042 as
-- vehicle_template_accessory (minion 0, corpse-timed 30 s, unchanged). The vine had no AI row (default VehicleAI); the new
-- script keeps that AI and handles the scout when the vine dies.
-- Ours: the even split, the freed scout running ~12 yd off and leaving after 8 s.
-- Not here: the 20 static 36042 spawns floating above the vines (sniff copies of the accessory, H4) - LS/LP's rows.
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_loi_strangle_vine' WHERE `entry`=35995;

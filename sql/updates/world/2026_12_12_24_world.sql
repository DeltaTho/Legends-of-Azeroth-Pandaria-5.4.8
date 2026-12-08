-- Lost Isles: Doc Zapnozzle's revival scene talks only to the goblin it revives (dossier L1 F5, 14239 Don't Go Into the Light!).
--
-- The Doc of the scene is a private copy summoned for each landing player (zone_lost_isles.cpp loi_npc_zapnozzle), but his seven
-- lines and Geargrinder Gizmo's "That's $n?! Sorry, Doc..." went to everyone within say range, with the other player's name.
-- The script passes the player to every Talk (Talk(n, player), gizmo->AI()->Talk(1, player)); TextRange 5 (TEXT_RANGE_PERSONAL,
-- CreatureTextMgr.h) sends each line to that player only. Gizmo's group 0 (14001 / 14474 accept, SAI) stays as it was.
-- Ours: the range (no source says who else heard the scene; the copy itself is private).
UPDATE `creature_text` SET `TextRange` = 5 WHERE `CreatureID` = 36608 AND `GroupID` BETWEEN 0 AND 6;
UPDATE `creature_text` SET `TextRange` = 5 WHERE `CreatureID` = 36600 AND `GroupID` = 1;

-- The Lost Isles: "Rockin' Powder - Inert" 202353 (inserted in 2026_12_13_74) cannot be clicked. Delta review M7.
-- It is a type-10 goober with empty data: here it took the hand cursor, could be used and did nothing. The name says it is
-- the spent pile. Both TDBs carry a gameobject_template_addon row for it with flags 0 (checked: 12.1.0 and 4.4.2), so the
-- flag is OURS: GO_FLAG_NOT_SELECTABLE (16). The lootable pile 202351 "Rockin' Powder" is a different entry and is not touched.
-- Idempotent: DELETE + INSERT.
DELETE FROM `gameobject_template_addon` WHERE `entry` = 202353;
INSERT INTO `gameobject_template_addon` (`entry`, `faction`, `flags`, `mingold`, `maxgold`, `maxDuplicates`) VALUES (202353, 0, 16, 0, 0, 0);

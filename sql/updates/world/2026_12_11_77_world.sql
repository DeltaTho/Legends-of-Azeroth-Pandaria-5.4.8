-- Kezan KB-B3 review round 1 (14122 The Great Bank Heist): the vault's "Timed out!" has a broadcast text after all,
-- BroadcastText 35773 "Timed Out!" (sourced; world 2026_12_11_72 had it without). Idempotent.
UPDATE `creature_text` SET `Text`='Timed Out!', `BroadcastTextId`=35773 WHERE `CreatureID`=35486 AND `GroupID`=12 AND `ID`=0;

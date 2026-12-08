-- Kezan: static copies of summoned NPCs and loose Kaja'mite Chunks removed (dossier KA, F-10b, KA-10; dossier KB, KB-11; plan
-- R3: KP-9 withdrawn, these deletes live here only).
--
-- Mop spawns, all phase 1 unless noted, none in either TDB (stale-creatures.txt): the homie summon entries 34959 Izzy (372270,
-- on Izzy 228969), 34958 Gobber (372271, on Gobber 228968), 34957 Ace (372272, 8 yd from Ace 228967) and a third Gobber 36613
-- (371766, banker npcflag, on the same spot); 37179 Bilgewater Buccaneer (371543, the Necessary Roughness shredder summoned by
-- 70015, standing on the parked 48526); 35486 the bank-vault vehicle x3 (371520 371526 371529; summoned per player by
-- spell_great_bank_heist_vault_interact); 37748 Fiery Boulder caster (371514, no AI); 37598 Gasbot (371504, summoned by 70252
-- from the control panel); 37676 Hot Rod and 37680 Sassy (371544 on the yacht, 371541 in HQ - the Life Savings ride actors,
-- 70321 + vehicle accessory); and 15 Kaja'mite Chunks 195492 in phase 32 (216093-216107) - the TDBs spawn none, the Kablooey
-- Bombs script summons three per deposit.
-- Sourced: the summoners named above (code and spell rows read); both TDBs spawn none of these. Checked: no creature_addon,
-- per-guid SmartAI or formation row uses these guids.
DELETE FROM `creature_addon` WHERE `guid` IN (372270,372271,372272,371766,371543,371520,371526,371529,371514,371504,371544,371541);
DELETE FROM `creature` WHERE `guid`=372270 AND `id`=34959;
DELETE FROM `creature` WHERE `guid`=372271 AND `id`=34958;
DELETE FROM `creature` WHERE `guid`=372272 AND `id`=34957;
DELETE FROM `creature` WHERE `guid`=371766 AND `id`=36613;
DELETE FROM `creature` WHERE `guid`=371543 AND `id`=37179;
DELETE FROM `creature` WHERE `guid` IN (371520,371526,371529) AND `id`=35486;
DELETE FROM `creature` WHERE `guid`=371514 AND `id`=37748;
DELETE FROM `creature` WHERE `guid`=371504 AND `id`=37598;
DELETE FROM `creature` WHERE `guid`=371544 AND `id`=37676;
DELETE FROM `creature` WHERE `guid`=371541 AND `id`=37680;
DELETE FROM `gameobject` WHERE `id`=195492 AND `guid` BETWEEN 216093 AND 216107;

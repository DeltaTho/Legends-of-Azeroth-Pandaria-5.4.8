-- Kezan phasing KP-3 / KP-13 / KP-12: the party crowd of one chapter stops staying for the rest of Kezan.
--
-- KP-3. Retail 381 only: 35235 Partygoer (passed out), 35237 Pirate Party Crasher (dead), 35238 Partygoer, 49338/49339 KTC
-- staff; retail 382 only: 35236 Partygoer (cowering). Retail sniffed KTC HQ in 382, 383 and 384 without them. Ours had 248
-- (381..384) and 240 (382..384): 52+12+28+7 lying/passed-out in 381 and 62 cowering in 382 stay through the heist and 447.
-- Here: 35235/35237/35238/49338/49339 -> 8 (state 381: 14115 rewarded, 14116 not yet; they go when The Uninvited Guest is handed in), 35236 -> 16 (A Bazillion Macaroons only).
-- KP-13. Candy Cane 35053 / Chip Endale 35054 HQ copies (240) are retail 382 only (TDB 252783 / 252798 phase 382); HQ sniffed
-- in 383/384 without them. -> 16; their dock copies (192) take over for 14125 on.
-- KP-12 (sourced, both TDBs): the lying guests, dead pirates and staff are not selectable; ours lacked UNIT_FLAG_NOT_SELECTABLE
-- (0x2000000). Added to 35235/35237/49338/49339 (|, idempotent). No quest, SmartAI or condition names these entries [V].
-- Ours: nothing beyond mapping retail chapters to our bits.
UPDATE `creature` SET `phaseMask`=8  WHERE `map`=648 AND `zoneId`=4737 AND `id` IN (35235,35237,35238,49338,49339) AND `phaseMask`=248;
UPDATE `creature` SET `phaseMask`=16 WHERE `map`=648 AND `zoneId`=4737 AND `id`=35236 AND `phaseMask`=240;
UPDATE `creature` SET `phaseMask`=16 WHERE `guid` IN (229825,229826) AND `id` IN (35053,35054) AND `phaseMask`=240;
UPDATE `creature_template` SET `unit_flags`=`unit_flags` | 33554432 WHERE `entry` IN (35235,35237,49338,49339);

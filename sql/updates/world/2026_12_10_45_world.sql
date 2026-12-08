-- Mulgore (zone 215) gameobjects doubled on one spot (within 1.5 yd of a same-entry object that stays, no event).
-- Sourced: dossier D item 1 (objects), doubles scan. Herbs/ore: an unpooled copy stands on a pooled node, so the spot always had
-- a node and sometimes two; the unpooled copy goes. Ambercorn (vanilla quest 771, retired): two on one spot. Cairne Offering 2:
-- two on one spot. Rechecked 2026-11-30 against mop_world: none of the 59 guids is in a pool, event, gameobject_addon,
-- gameobject SmartAI or linked respawn, and each keeps a same-entry survivor within 1.5 yd (186053 Copper Vein: 1.51 yd to 10732).
DELETE FROM `gameobject` WHERE `id`=1617 AND `guid` IN (174987,175003,175010,175046,175052,175056,186063,186064,186069); -- Silverleaf x9
DELETE FROM `gameobject` WHERE `id`=1618 AND `guid` IN (174975,175001,175045,175047,186051); -- Peacebloom x5
DELETE FROM `gameobject` WHERE `id`=1619 AND `guid` IN (174990,175050,186052,186067); -- Earthroot x4
DELETE FROM `gameobject` WHERE `id`=1731 AND `guid` IN (174994,175017,175027,175028,175030,175053,186053,186072); -- Copper Vein x8
DELETE FROM `gameobject` WHERE `id`=2912 AND `guid` IN (174915,174916,174917,174918,174919,174921,174923,174924,174925,174926,174927,174928,174929,174930,174932,174933,174935,174938,174939,174952,174953,174954,174955,174956,174957,174959,174960,174962,174964,174965,174966,174967); -- Ambercorn x32
DELETE FROM `gameobject` WHERE `id`=208434 AND `guid` IN (184211); -- Cairne Offering 2 x1

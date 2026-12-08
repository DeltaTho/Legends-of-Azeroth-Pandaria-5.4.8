-- Kezan phasing, walk K4-m2: the Claims Adjuster 37602 (14125 ender, guid 230559) stands beside Sassy for the whole of 447.
--
-- Ours was mask 128 (only after 447 is complete), so he appeared as 14125 completed. Retail has him in 384 (TDB 12.1 and 4.4.2
-- guid 253719 at (-8419.56,1323.39,104.597), identical to our spot), i.e. from the moment all four heist quests are rewarded:
-- our 64 (447 in progress) and 128 (after). -> 192. His shredder 207751, the 447 fire and the fireworks stay at 128 (ours,
-- finer than TDB: the after-explosion props wait for the explosion).
UPDATE `creature` SET `phaseMask`=192 WHERE `guid`=230559 AND `id`=37602 AND `phaseMask`=128;

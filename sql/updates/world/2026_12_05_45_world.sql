-- Booty Bay: the Bruisers can move and fight (H-F).
--
-- Booty Bay Bruiser 4624 (53 spawns): the template carries UNIT_FLAG_STUNNED (0x40000; unit_flags 294928), both TDBs do not (0):
-- the guards stand frozen, cannot turn, chase or defend. Sourced behaviour (Wowhead comments, R\evidence\H_npcs.md): they net,
-- shoot with a knock-back when the target is out of melee reach, help players friendly with Booty Bay (2006-12-13 [+33]) and
-- kill Rippa from the dock. The spells come with the next file (F2-N); this one clears the flag (template and spawns).
-- Respawn: "a bit over two minutes" (2011-08-21), "about every 3 minutes 8 seconds, variable" (2012-05-18) -> 120-190 s (mop 300).
UPDATE `creature_template` SET `unit_flags`=`unit_flags`&~0x40000 WHERE `entry`=4624;
UPDATE `creature` SET `unit_flags`=`unit_flags`&~0x40000 WHERE `id`=4624;
UPDATE `creature` SET `spawntimesecs`=120, `spawntimesecs_max`=190 WHERE `id`=4624 AND `map`=0;

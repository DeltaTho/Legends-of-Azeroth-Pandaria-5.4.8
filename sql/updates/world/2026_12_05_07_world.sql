-- Northern Stranglethorn: the Kurzen fight (Bad Medicine 26732, The Source of the Madness 26734, Stopping Kurzen's Legacy 26737).
--
-- The Kurzen templates carried the level-85 Zul'Gurub prelude's "mauled corpse" state: IMMUNE_TO_PC on Headshrinker 941, Witch
-- Doctor 942 and Subchief 978, STUNNED on 978, aura 98775 Mauled to Death (stun + root) on Elite 939, 941, 942 and 978, and
-- IMMUNE_TO_NPC on all of them. So two of Bad Medicine's four Jungle Remedy sources and three of the Whispering Blue Stone's
-- sources could not be attacked, and the Elites stood frozen.
-- Sourced: both TDBs have none of these bits and no aura on any Kurzen entry; comments describe living, fighting mobs ("the
-- Whispering Blue Stone ... will have a chance to drop off of pretty much any mob inside the stockpile" 2011-01-02 [+14], "a
-- zillion lesser mobs in the passage ways" 2013-01-05 [+12]). Only those three bits are cleared; faction 46 is neutral both ways
-- to every faction near the compound (hostile.py), so dropping IMMUNE_TO_NPC starts no NPC fights.
-- Template-level, so the TDB Kurzen spawns the spawn pass adds (H_L2) are born attackable too: same build.
-- Out of scope, for the record: a level-85 player on the prelude now sees living Kurzen in the cave instead of mauled bodies.
UPDATE `creature_template` SET `unit_flags` = `unit_flags` & ~(0x100|0x200|0x40000)
 WHERE `entry` IN (937,938,939,940,941,942,943,976,978);
UPDATE `creature_template_addon` SET `auras` = NULL WHERE `entry` IN (939,941,942,978) AND `auras` = '98775';

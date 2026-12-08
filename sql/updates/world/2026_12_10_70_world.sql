-- Mulgore, The Restless Earth (14491): Agitated Earth Spirit 36845 moves from SmartAI to npc_agitated_earth_spirit
-- (zone_mulgore.cpp).
--
-- Mop's SmartAI (LoA's own; both TDBs give 36845 only Rock Barrage and do not script the drum): on Soothe Earth Spirit (69453)
-- a 50/50 timed list, 3 s later faction 35 + credit 36872 + despawn, or faction 14 + boss emote 0 + attack. The spirit did not
-- come to the drummer, a spirit already fighting could still roll calm and credit, and a displeased spirit that gave up the
-- chase walked home with faction 14 and attacked the next player passing (SmartAI::EnterEvadeMode restores no faction).
-- The script: walks up and stops in front of the drummer, 3 s, then calm (green, credit, gone) or displeased (emote 36715,
-- red, attacks); after the chase it turns green and disappears without credit; a drum on a spirit in combat does nothing and a
-- spirit attacked while drummed turns red without credit. Rock Barrage (81305) as the SmartAI row it replaces.
-- Sourced: Wowhead comments 2011-11-17 jtbalogh, 2013-08-20 Veradas, 2011-10-13 Darnag; creature_text 36845 group 0
-- (broadcast text 36715) is kept. Ours: the 50/50 roll (kept from LoA), the walk, the 3 s, the despawn delays.
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_agitated_earth_spirit' WHERE `entry` = 36845;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36845 AND `source_type` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (3684501, 3684502) AND `source_type` = 9;

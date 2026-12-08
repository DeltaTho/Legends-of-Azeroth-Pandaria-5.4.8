-- Azshara: 14194 Refleshification, every freed Mountainfoot Miner turns back to flesh. Section A1, dossier A3
-- (14194 claims 1, 4, 5).
--
-- What the player sees: The Refleshifier (the quest's item) on any stone miner: the stone clears, the miner says one of
-- his eight lines, runs about 15 yd and vanishes; credit comes half a second after the hit. Miners are freed with the
-- item only, as the sources describe.
--
-- Sourced: both TDBs give every miner one aura by template, 67024, and no spellclick rows; Wowhead 2011-09-11 [+12]
-- and the wiki (the freed miner speaks and runs off), 2010-11-25 [+1] (target a miner and use the item).
-- Ours: clearing the spellclick flag while a freed miner runs.
--  * 12 of the 33 miners (after section F) carried Stonified 67021 by spawn. The freeing list removes 67023 and
--    67024 only, so those 12 said "I'm free!" and stayed stone and stunned.
--  * The mop-only spellclick 67362 freed a miner by right-click without the item.
--  * A Stone Cold (14165) player could click a miner during its 6 s run: the list's invoker, and with it the credit
--    and the line, moved to that player and the half-freed miner sat on his back. The freed miner now drops its
--    spellclick flag at once (a respawn restores the template's npcflag).
-- Idempotent: absolute UPDATEs; DELETE + INSERT.
UPDATE `creature_template_addon` SET `auras` = '67024' WHERE `entry` = 35257;
UPDATE `creature_addon` a JOIN `creature` c ON c.`guid` = a.`guid` SET a.`auras` = '67024'
WHERE c.`id` = 35257 AND a.`auras` IN ('67021', '67023', '67024');

DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 35257 AND `spell_id` = 67362;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 35257 AND `SourceEntry` = 67362;

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35257;
UPDATE `smart_scripts` SET `link` = 6 WHERE `entryorguid` = 35257 AND `source_type` = 0 AND `id` = 5;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35257 AND `source_type` = 0 AND `id` = 6;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35257,0,6,0,61,0,100,0,0,0,0,0,0,83,16777216,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Mountainfoot Miner - Linked To Id 5 - Remove Npc Flag Spellclick');

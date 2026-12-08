-- Northern Stranglethorn: Saving Yenniku (26305) can be completed.
--
-- Yenniku 2530 had ScriptName npc_yenniku and AIName SmartAI. The C++ AI outranks SmartAI (CreatureAISelector: scripted AI
-- first), so his SmartAI never ran: he did nothing when Ana'thek the Cruel died, and npc_yenniku::SpellHit only acted for the
-- retired vanilla quest 592 and never gave the Filled Soul Gem. (Using the gem on him also crashed the worldserver through
-- CONDITION_SAI_PHASE; that null dereference is fixed in core 8cff1a34b. npc_yenniku itself is removed from
-- zone_stranglethorn_vale.cpp on the S5 branch, after this file.)
--
-- Sourced (Wowhead comments on 26305 2010-11-24 [+9]/[+29], 2010-12-05 [+13]/[+23], 2014-04-06 [+16]; both TDBs for the flag):
-- the gem says "invalid target" until Ana'thek is dead; then Yenniku attacks you; use the gem standing close: he is struck dumb,
-- the Filled Soul Gem appears in your bags and he despawns. IMMUNE_TO_PC (256) on the template as both TDBs.
-- Ana'thek 1059 SAI ids 0-3 (store his first aggressor, on death SetData 0 1 on Yenniku and send him that target) stay as they are.
--
-- The SmartAI below is LoA's own (neither TDB scripts Yenniku), rewritten:
-- - spawn / respawn: phase 0, default faction, kneel emote 431, IMMUNE_TO_PC, passive (he starts nothing, the gem fails:
--   condition 17/3607 type 101 wants SmartAI phase 1);
-- - data 0 1 (Ana'thek died): IMMUNE_TO_PC off, aggressive, phase 1, stands, says line 0, then attacks Ana'thek's first attacker;
-- - Yenniku's Release (3607) in phase 1: combat stop, phase 2, faction 83, "struck dumb" emote, Filled Soul Gem 3913 to the
--   player who used the gem (ours: the LoA rows gave it to Ana'thek's first attacker, possibly a pet or another player),
--   Stunned 78320, despawn after 10 s; respawn 300 s (as today; one comment says about 2 minutes, not certain: kept);
-- - evade in phase 1 (nobody used the gem): OnReset sets phase 0; on reaching home IMMUNE_TO_PC, passive and the kneel come back
--   (ours), and Ana'thek must die again.
UPDATE `creature_template` SET `ScriptName`='', `AIName`='SmartAI', `unit_flags`=`unit_flags`|256 WHERE `entry`=2530;
DELETE FROM `smart_scripts` WHERE `entryorguid`=2530 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2530,0,0,1,11,0,100,0,0,0,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Yenniku - On Respawn - Set Phase 0'),
(2530,0,1,2,61,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Yenniku - Linked - Set Faction Default'),
(2530,0,2,3,61,0,100,0,0,0,0,0,0,17,431,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Yenniku - Linked - Set Emote State 431'),
(2530,0,3,4,61,0,100,0,0,0,0,0,0,18,256,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Yenniku - Linked - Set Unit Flag IMMUNE_TO_PC'),
(2530,0,4,0,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Yenniku - Linked - Set React Passive'),
(2530,0,5,6,38,0,100,0,0,1,0,0,0,19,256,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Yenniku - On Data Set 0 1 (Ana''thek died) - Remove Unit Flag IMMUNE_TO_PC'),
(2530,0,6,7,61,0,100,0,0,0,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Yenniku - Linked - Set React Aggressive'),
(2530,0,7,8,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Yenniku - Linked - Set Phase 1'),
(2530,0,8,9,61,0,100,0,0,0,0,0,0,17,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Yenniku - Linked - Set Emote State 0'),
(2530,0,9,0,61,0,100,0,0,0,0,0,0,1,0,3000,0,0,0,0,1,0,0,0,0,0,0,0,0,'Yenniku - Linked - Say Line 0'),
(2530,0,10,0,52,1,100,0,0,2530,0,0,0,49,0,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Yenniku - On Text 0 Over (phase 1) - Attack Ana''thek''s first attacker'),
(2530,0,11,12,8,1,100,0,3607,0,0,0,0,203,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Yenniku - On Spellhit Yenniku''s Release (phase 1) - Combat Stop'),
(2530,0,12,13,61,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Yenniku - Linked - Set Phase 2'),
(2530,0,13,14,61,0,100,0,0,0,0,0,0,2,83,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Yenniku - Linked - Set Faction 83'),
(2530,0,14,15,61,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Yenniku - Linked - Say Line 1 (struck dumb)'),
(2530,0,15,16,61,0,100,0,0,0,0,0,0,56,3913,1,0,0,0,0,7,0,0,0,0,0,0,0,0,'Yenniku - Linked - Add Item Filled Soul Gem to the gem''s user'),
(2530,0,16,17,61,0,100,0,0,0,0,0,0,75,78320,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Yenniku - Linked - Add Aura Stunned'),
(2530,0,17,0,61,0,100,0,0,0,0,0,0,41,10000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Yenniku - Linked - Despawn after 10 sec'),
(2530,0,18,19,21,0,100,0,0,0,0,0,0,18,256,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Yenniku - On Reached Home (phase 1 evade) - Set Unit Flag IMMUNE_TO_PC'),
(2530,0,19,20,61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Yenniku - Linked - Set React Passive'),
(2530,0,20,0,61,0,100,0,0,0,0,0,0,17,431,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Yenniku - Linked - Set Emote State 431');
UPDATE `conditions` SET `Comment`='Yenniku''s Release (Soul Gem) - target must be in SmartAI phase 1 (Ana''thek dead)'
 WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=3607 AND `ConditionTypeOrReference`=101;

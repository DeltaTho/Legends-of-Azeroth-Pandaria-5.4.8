-- Cape of Stranglethorn / Zul'Gurub, Zanzil's Portals: Through the Troll Hole (26552 H / 26811 A) and Plunging Into Zul'Gurub
-- (26554 H / 26813 A) get their credit and their destinations, and the portals show only for players on those quests.
--
-- Sourced / data:
-- * Credit: 80830 / 80914 (the portals' spells) credit through SCRIPT_EFFECT of 80834 / 80916, server-side spells the 5.4.8 data
--   lacks; nothing else credits Troll Hole Credit 43253 / Plunging into ZG Credit 43321. Credit on use of the portal
--   (SmartGameObjectAI, GameObject::Use -> OnGossipHello, filter 1; the default use still casts the teleport).
-- * Chabal's Fetish 80985 (Horde start item of 26551-26555) teleports to DEST_DB and has no row in mop or either TDB; Maywiki's
--   Fetish 82540 has one beside Maywiki. Ours: the spot beside Chabal (terrain z 3.34).
-- Ours (pending user question Q5, "portal landings"): neither TDB nor any source gives where 80830 / 80914 land.
--   80830 lands east of areatrigger 6066 (the strip across the approach to Jeklik's terrace), facing west, so the player walks
--   into the Jeklik event; 80914 lands north of areatrigger 6069 (the Venoxis archway), facing south (terrain z 130.60 / 33.64).
-- Ours (inferred): the portals are quest-invisible (80831 / 80915 "See Quest Invis 1", detection 1000 at type 7, sit next to
--   80830 / 80914 in the id block) and seen while the portal quest is in the log and not complete; Plunging's portal by Jeklik's
--   terrace "appears" when Jeklik's hand-in adds 26554 (comment 26553 2011-03-02 [+2]: "He then creates a new portal").
DELETE FROM `gameobject_addon` WHERE `guid` IN (184124,184113);
INSERT INTO `gameobject_addon` (`guid`,`invisibilityType`,`invisibilityValue`) VALUES (184124,7,1000),(184113,7,1000);
DELETE FROM `spell_area` WHERE `spell` IN (80831,80915) AND `area` IN (311,19);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(80831,311,26552,0,0,0,2,1,8,0),   -- Ruins of Aboraz: Through the Troll Hole (H) in the log, incomplete (status mask 8)
(80831,311,26811,0,0,0,2,1,8,0),   -- (A)
(80915,19,26554,0,0,0,2,1,8,0),    -- Zul'Gurub: Plunging Into Zul'Gurub (H)
(80915,19,26813,0,0,0,2,1,8,0);    -- (A)

UPDATE `gameobject_template` SET `AIName` = 'SmartGameObjectAI' WHERE `entry` IN (204372,204386);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (204372,204386) AND `source_type` = 1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(204372,1,0,0,64,0,100,0,1,0,0,0,0,33,43253,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Zanzil''s Portal (Aboraz) - On Use - Credit Troll Hole Credit'),
(204386,1,0,0,64,0,100,0,1,0,0,0,0,33,43321,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Zanzil''s Portal (Jeklik) - On Use - Credit Plunging into ZG Credit');

DELETE FROM `spell_target_position` WHERE `id` IN (80830,80914,80985) AND `effIndex` = 0;
INSERT INTO `spell_target_position` (`id`,`effIndex`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(80830,0,0,-12125.0,-1465.0,130.7,3.14),   -- Through the Troll Hole: east of AT 6066 (Jeklik's ramp), facing west. OURS, pending Q5
(80914,0,0,-11992.0,-1630.0,33.8,4.71),    -- Plunging Into Zul'Gurub: north of the Venoxis arch (AT 6069), facing south. OURS, pending Q5
(80985,0,0,-13249.5,742.0,3.4,2.40);       -- Chabal's Fetish: beside Chabal. OURS

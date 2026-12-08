-- Arathi Highlands: Kinelory Strikes (26116) is an escort again.
-- The quest had no objective and SpecialFlags 0, so it was complete the moment it was accepted, and Kinelory had no
-- escort script, path or texts.
-- Sourced: the escort and its course (Wowhead "Type: Escort"; warcraft.wiki.gg "Protect Kinelory until she returns to
-- Quae", "Follow Kinelory to Apothecary Jorell's house and kill him"; Wowhead comments 2011-03-25 [+23], 2011-10-19
-- [+11], 2013-11-02 [+2]: counter-clockwise round Go'Shek Farm inside the cliffs to Jorell's house, she rummages, then RUNS
-- back clockwise along the upper rim; too far behind her and the quest fails; if she dies, abandon and wait for her
-- respawn); the route (AzerothCore waypoints 2713 of the same escort, Classic quest 660; every node checked against the
-- 5.4.8 ground); the lines (broadcast texts 816-822, 891, 892, 897, AzerothCore creature_text 2713; 818 and 897 quoted by
-- Cataclysm comments); bear form in combat only, no heal (both TDBs, comment reply [+3]); she joins a fight once the mobs
-- are on you (comment reply [+3]: her template's AID_PLAYERS type flag does this); she is gone from her spot while someone
-- else escorts her (comments 2013-09-07 [+108], 2021-08-19); the progress text (TDB 4.4.2 quest_request_items);
-- Apothecary Jorell stands in his house (both TDBs idle, mop wandered 3 yd).
-- Sourced too: she does not pull the mobs she walks past, they come running once the fight at the house starts, and she
-- attacks mobs once they are on you (2011-03-25 [+23] and reply [+3]); on the run back she leaves you to fight the orcs and
-- runs on (2013-11-02 [+2]); "When she's attacked, Kinelory will say ..." (warcraft.wiki.gg notes).
-- Ours, the mechanism of each:
-- * SpecialFlags 2 (this core needs it for a quest completed by an event).
-- * Which line at which node and the pauses (AzerothCore's, with "Found something... I think." 820, unused there, put between
--   818/819 and 821 as the id block runs). Event phases 1-6 (phase reset off during the escort) let each node's lines play once:
--   after a fight the evade return re-reaches the last node (mLastWPIDReached is the out-of-combat point), which replayed them.
-- * Her home position follows her: set at every node. A creature only fights victims within ~60 yd (x1.7 in active combat) of
--   its home (Creature::CanCreatureAttack), and her spawn is 128 yd from Jorell's house.
-- * Out to the house she has faction 76 (Dalaran: friendly to Alliance players, hostile to the Horde group). The Hammerfall
--   grunts and peons (83) are neutral to it, so they do not aggro her as she passes, while she is hostile to them, so through
--   her template's AID_PLAYERS flag she attacks one that is on a player and it fights back. At node 16 (10 yd from Jorell) she
--   takes her own faction 231 back, which 83 is hostile to: Jorell and the mobs by the house attack her. From node 20 (the run)
--   she is IMMUNE_TO_NPC: no orc can stop her and she helps nobody. Horde players see her hostile while she walks out.
-- * Defensive while escorting; the aggro line on the first damage taken, at most every 30 s, only during the escort.
-- * After a successful escort she stays at her spot and is a quest giver again at once (2021 comment: her time away depends
--   on her escort's speed); after a distance failure she vanishes 3 s later and respawns after her 5 minute spawn time
--   (comment: 5-10 minutes); the On Respawn rows put back her quest giver flag, IMMUNE_TO_NPC, react state and event phase
--   (a respawn does not reset unit_flags here; JustAppeared restores the template faction, and RemoveCorpse her home).
UPDATE `quest_template_addon` SET `SpecialFlags` = 2 WHERE `ID` = 26116;

DELETE FROM `quest_request_items` WHERE `ID` = 26116;
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`CompletionText`,`VerifiedBuild`) VALUES
(26116,0,1,'You''d best keep with Kinelory. I trust you, but if something happens to her, I won''t be accountable for my actions.',0);

-- Apothecary Jorell stands in his house
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `guid` = 161328 AND `id` = 2733;

DELETE FROM `creature_text` WHERE `CreatureID` = 2713;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(2713,0,0,'Well then, let''s get this started. The longer we''re here, the more damage the undead could be doing back in Hillsbrad.',12,7,100,0,0,0,0,816,0,'Kinelory - escort start'),
(2713,1,0,'Alright, this is where we really have to be on our paws. Be ready!',12,7,100,0,0,0,0,817,0,'Kinelory - inside the farm'),
(2713,2,0,'Watch my rear! I''ll see what I can find in all this junk...',12,7,100,0,0,0,0,818,0,'Kinelory - at the house'),
(2713,3,0,'%s begins rummaging through the apothecary''s belongings.',16,0,100,0,0,0,0,819,0,'Kinelory - at the house'),
(2713,4,0,'I bet Quae''ll think this is important. She''s pretty knowledgeable about these things--no expert, but knowledgeable.',12,7,100,0,0,0,0,821,0,'Kinelory - at the house'),
(2713,5,0,'Okay, let''s get out of here quick quick! Try and keep up. I''m going to make a break for it.',12,7,100,0,0,0,0,822,0,'Kinelory - run'),
(2713,6,0,'%s hands her pack to Quae.',16,0,100,0,0,0,0,891,0,'Kinelory - back at Quae'),
(2713,7,0,'We made it! Quae, we made it!',12,7,100,0,0,0,0,892,0,'Kinelory - back at Quae'),
(2713,8,0,'Attack me if you will, but you won''t stop me from getting back to Quae.',12,7,100,0,0,0,0,897,0,'Kinelory - aggro'),
(2713,9,0,'Found something... I think.',12,7,100,0,0,0,0,820,0,'Kinelory - at the house');

-- Route: AzerothCore waypoints 2713 (35 nodes); 17-19 are the house, 35 is her spawn point
DELETE FROM `waypoints` WHERE `entry` = 2713;
INSERT INTO `waypoints` (`entry`,`pointid`,`position_x`,`position_y`,`position_z`,`orientation`,`delay`,`point_comment`) VALUES
(2713,1,-1416.91,-3044.12,36.21,NULL,0,'Kinelory'),(2713,2,-1408.43,-3051.35,37.79,NULL,0,'Kinelory'),
(2713,3,-1399.45,-3069.2,31.25,NULL,0,'Kinelory'),(2713,4,-1400.28,-3083.14,27.06,NULL,0,'Kinelory'),
(2713,5,-1405.3,-3096.72,26.36,NULL,0,'Kinelory'),(2713,6,-1406.12,-3105.95,24.82,NULL,0,'Kinelory'),
(2713,7,-1417.41,-3106.8,16.61,NULL,0,'Kinelory'),(2713,8,-1433.06,-3101.55,12.56,NULL,0,'Kinelory'),
(2713,9,-1439.86,-3086.36,12.29,NULL,0,'Kinelory'),(2713,10,-1450.48,-3065.16,12.58,NULL,0,'Kinelory'),
(2713,11,-1456.15,-3055.53,12.54,NULL,0,'Kinelory'),(2713,12,-1459.41,-3035.16,12.11,NULL,0,'Kinelory'),
(2713,13,-1472.47,-3034.18,12.44,NULL,0,'Kinelory'),(2713,14,-1495.57,-3034.48,12.55,NULL,0,'Kinelory'),
(2713,15,-1524.91,-3035.47,13.15,NULL,0,'Kinelory'),(2713,16,-1549.05,-3037.77,12.98,NULL,0,'Kinelory'),
(2713,17,-1555.69,-3028.02,13.64,NULL,0,'Kinelory'),(2713,18,-1555.69,-3028.02,13.64,NULL,0,'Kinelory'),
(2713,19,-1555.69,-3028.02,13.64,NULL,0,'Kinelory'),(2713,20,-1551.19,-3037.78,12.96,NULL,0,'Kinelory'),
(2713,21,-1584.6,-3048.77,13.67,NULL,0,'Kinelory'),(2713,22,-1602.14,-3042.82,15.12,NULL,0,'Kinelory'),
(2713,23,-1610.68,-3027.42,17.22,NULL,0,'Kinelory'),(2713,24,-1601.65,-3007.97,24.65,NULL,0,'Kinelory'),
(2713,25,-1581.05,-2992.32,30.85,NULL,0,'Kinelory'),(2713,26,-1559.95,-2979.51,34.3,NULL,0,'Kinelory'),
(2713,27,-1536.51,-2969.78,32.64,NULL,0,'Kinelory'),(2713,28,-1511.81,-2961.09,29.12,NULL,0,'Kinelory'),
(2713,29,-1484.83,-2960.87,32.54,NULL,0,'Kinelory'),(2713,30,-1458.23,-2966.8,40.52,NULL,0,'Kinelory'),
(2713,31,-1440.2,-2971.2,43.15,NULL,0,'Kinelory'),(2713,32,-1427.85,-2989.15,38.09,NULL,0,'Kinelory'),
(2713,33,-1420.27,-3008.91,35.01,NULL,0,'Kinelory'),(2713,34,-1427.58,-3032.53,32.31,NULL,0,'Kinelory'),
(2713,35,-1427.4,-3035.17,32.26,NULL,0,'Kinelory');

UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = '' WHERE `entry` = 2713;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 2713 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2713,0,0,0,0,0,100,0,1000,3000,30000,38000,0,11,4948,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - In Combat - Cast ''Kinelory''s Bear Form'''),
(2713,0,1,2,19,0,100,0,26116,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - On Quest ''Kinelory Strikes'' Accepted - Say Line 0'),
(2713,0,2,3,61,0,100,0,0,0,0,0,0,83,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Remove Npc Flag Questgiver'),
(2713,0,3,4,61,0,100,0,0,0,0,0,0,19,512,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Remove Flag Immune To NPC'),
(2713,0,4,5,61,0,100,0,0,0,0,0,0,2,76,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Set Faction 76 (the farm orcs do not aggro her; she can attack them)'),
(2713,0,5,6,61,0,100,0,0,0,0,0,0,211,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Keep Event Phase Through Evades'),
(2713,0,6,7,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Set Event Phase 1'),
(2713,0,7,0,61,0,100,0,0,0,0,0,0,53,0,2713,0,26116,0,1,7,0,0,0,0,0,0,0,0,'Kinelory - Linked - Start Waypoint 2713 (walk, escort of 26116 for the invoker, defensive)'),
(2713,0,8,0,40,0,100,0,0,2713,0,0,0,101,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - On Any Waypoint Reached - Set Home Position (her leash follows her)'),
(2713,0,9,10,40,1,100,0,10,2713,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - On Waypoint 10 Reached (phase 1) - Say Line 1'),
(2713,0,10,11,61,0,100,0,0,0,0,0,0,54,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Pause Waypoint 5 s'),
(2713,0,11,0,61,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Set Event Phase 2'),
(2713,0,12,0,40,0,100,0,16,2713,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - On Waypoint 16 Reached - Restore Faction 231 (Jorell and the mobs by the house attack her)'),
(2713,0,13,14,40,2,100,0,17,2713,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - On Waypoint 17 Reached (phase 2) - Say Line 2'),
(2713,0,14,15,61,0,100,0,0,0,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Say Line 3'),
(2713,0,15,16,61,0,100,0,0,0,0,0,0,54,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Pause Waypoint 3 s'),
(2713,0,16,0,61,0,100,0,0,0,0,0,0,22,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Set Event Phase 3'),
(2713,0,17,18,40,4,100,0,18,2713,0,0,0,1,9,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - On Waypoint 18 Reached (phase 3) - Say Line 9'),
(2713,0,18,19,61,0,100,0,0,0,0,0,0,54,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Pause Waypoint 4 s'),
(2713,0,19,0,61,0,100,0,0,0,0,0,0,22,4,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Set Event Phase 4'),
(2713,0,20,21,40,8,100,0,19,2713,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - On Waypoint 19 Reached (phase 4) - Say Line 4'),
(2713,0,21,22,61,0,100,0,0,0,0,0,0,54,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Pause Waypoint 5 s'),
(2713,0,22,0,61,0,100,0,0,0,0,0,0,22,5,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Set Event Phase 5'),
(2713,0,23,24,40,16,100,0,20,2713,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - On Waypoint 20 Reached (phase 5) - Say Line 5'),
(2713,0,24,25,61,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Set Run On'),
(2713,0,25,26,61,0,100,0,0,0,0,0,0,18,512,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Set Flag Immune To NPC (she runs past the orcs)'),
(2713,0,26,27,61,0,100,0,0,0,0,0,0,54,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Pause Waypoint 2 s'),
(2713,0,27,0,61,0,100,0,0,0,0,0,0,22,6,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Set Event Phase 6'),
(2713,0,28,29,40,32,100,0,34,2713,0,0,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - On Waypoint 34 Reached (phase 6) - Say Line 6'),
(2713,0,29,30,61,0,100,0,0,0,0,0,0,1,7,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Say Line 7'),
(2713,0,30,31,61,0,100,0,0,0,0,0,0,54,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Pause Waypoint 5 s'),
(2713,0,31,0,61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Set Event Phase 1 (node 10 lies behind her; only node 35 is left)'),
(2713,0,32,33,58,0,100,0,35,2713,0,0,0,82,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - On Waypoint 35 Ended (escort done) - Add Npc Flag Questgiver'),
(2713,0,33,34,61,0,100,0,0,0,0,0,0,18,512,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Set Flag Immune To NPC'),
(2713,0,34,35,61,0,100,0,0,0,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Set Reactstate Aggressive'),
(2713,0,35,36,61,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Restore Faction'),
(2713,0,36,37,61,0,100,0,0,0,0,0,0,66,0,0,0,0,0,0,8,0,0,0,0,0,0,0,3.14159,'Kinelory - Linked - Set Orientation (her spawn facing)'),
(2713,0,37,38,61,0,100,0,0,0,0,0,0,101,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Set Home Position (node 35 is her spawn point, now with her spawn facing)'),
(2713,0,38,39,61,0,100,0,0,0,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Set Event Phase 0'),
(2713,0,39,0,61,0,100,0,0,0,0,0,0,211,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Reset Event Phase On Evade Again'),
(2713,0,40,0,57,0,100,0,0,2713,0,0,0,41,3000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - On Waypoint Stopped (escorter too far, quest failed) - Despawn in 3 s'),
(2713,0,41,0,32,63,100,0,1,4294967295,30000,30000,0,1,8,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - On Damaged During The Escort (phases 1-6, every 30 s at most) - Say Line 8'),
(2713,0,42,43,11,0,100,0,0,0,0,0,0,81,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - On Respawn - Set Npc Flag Questgiver'),
(2713,0,43,44,61,0,100,0,0,0,0,0,0,18,512,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Set Flag Immune To NPC'),
(2713,0,44,45,61,0,100,0,0,0,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Set Reactstate Aggressive'),
(2713,0,45,46,61,0,100,0,0,0,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Set Event Phase 0'),
(2713,0,46,0,61,0,100,0,0,0,0,0,0,211,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kinelory - Linked - Reset Event Phase On Evade Again');

-- Azshara, Archmage Xylem's trials (14300 The Trial of Fire, 24478 The Trial of Frost, 24479 The Trial of Shadow):
-- the three trial platforms can be reached and left, and what stands on them can be seen.
-- Sourced: "click the stone, then the portal" (Wowhead 14300 2010-11-23, 24478 2011-02-14, 24479 2010-12-04); "click the
--          different stones and the portal will change colors appropriately" (14300 2010-12-01); a return portal on the fire
--          and shadow platforms (14300 2011-02-22); the trials are run without the quest too (achievements 5448 / 5546 / 5547);
--          both TDBs: the Image at the foot of the pinnacle (36334) also ends the three trials and only he starts 14296.
-- Ours:    the four arrival points (no spell_target_position row in any source): 4 to 6 yd in front of each platform's portal
--          hub facing the trial, and beside Xylem's Image at the summit for the way back; heights are the terrain's + 0.3.

-- 1. Portal destinations. 68697 Frost / 68698 Fire / 68699 Shadow Portal and 66827 Arcane Portal (the return, on Waning
--    Sanity 195681) are TARGET_DEST_DB teleports without a row: the core then moves the player onto himself.
DELETE FROM `spell_target_position` WHERE `id` IN (68697,68698,68699,66827) AND `effIndex` = 0;
INSERT INTO `spell_target_position` (`id`,`effIndex`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(68697,0,1,4603.5,-6794.5,213.3,0.80),   -- Trial of Frost (area 5333), hub 196406 at 4599.9,-6798.0
(68698,0,1,4520.5,-5191.0,304.4,4.70),   -- Trial of Fire (area 4799), hub 196410 at 4521.2,-5184.2, runes to the south
(68699,0,1,4397.5,-5090.0,335.8,3.30),   -- Trial of Shadow (area 4800), hub 196409 at 4401.9,-5092.0, runes to the west
(66827,0,1,4936.0,-6463.0,160.9,1.60);   -- back to the summit (area 4801) beside Xylem's Image 36361

-- 2. One portal at a time. The three portals stand on one spot at the summit and all rendered at once; each is now seen
--    only with its stone's detection (68694 type 7, 68695 type 8, 68696 type 9, value 1000; spell_azshara_see_trial_portal
--    drops the other two). Xylem's Retreat 201606 on the same spot is not touched here.
DELETE FROM `gameobject_addon` WHERE `guid` IN (183649,183687,183685);
INSERT INTO `gameobject_addon` (`guid`,`invisibilityType`,`invisibilityValue`) VALUES
(183649,7,1),   -- 195364 Grim Intention -> 68699 Shadow Portal
(183687,8,1),   -- 195678 Burning Determination -> 68698 Fire Portal
(183685,9,1);   -- 195680 Icy Morality -> 68697 Frost Portal

DELETE FROM `spell_script_names` WHERE `spell_id` IN (68694,68695,68696) AND `ScriptName` IN ('spell_azshara_see_trial_portal');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(68694,'spell_azshara_see_trial_portal'),
(68695,'spell_azshara_see_trial_portal'),
(68696,'spell_azshara_see_trial_portal');

-- 3. Detection on the platforms. The frost Image 36336 (ends 24478), Henny 36364, the Eyes of Frost 35064 (area 5333) and
--    the Shadow Portal Bunnies 36345 (area 4800) carry 49414 (quest invisibility type 7). The stones' detections are
--    limited to the Arcane Pinnacle and end on leaving it, so nobody saw them, and an invisible Eye sees nobody either.
--    68653 See Quest Invis 1 (type 7, 1000, castable in all Azshara) sits in the trials' spell block with no caster: given
--    in both areas to everyone, quest or not. The dead 68694 row for 4800 of an earlier draft is cleared.
DELETE FROM `spell_area` WHERE (`spell` = 68653 AND `area` IN (5333,4800)) OR (`spell` = 68694 AND `area` = 4800);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(68653,5333,0,0,0,0,2,1,0,0),
(68653,4800,0,0,0,0,2,1,0,0);

-- 4. Givers and enders as both TDBs.
DELETE FROM `creature_questender` WHERE `id` = 36334 AND `quest` IN (14300,24478,24479);
INSERT INTO `creature_questender` (`id`,`quest`) VALUES (36334,14300),(36334,24478),(36334,24479);
DELETE FROM `creature_queststarter` WHERE `id` = 36361 AND `quest` = 14296;

-- 5. The Shadow Portal Bunnies 36345 are faction 14 with no AI name, so they got the aggressive default AI. Invisible to
--    everybody until now, they see the players 68653 lets see them, and would walk off their portals to attack: no AI.
UPDATE `creature_template` SET `AIName` = 'NullCreatureAI' WHERE `entry` = 36345 AND `ScriptName` = '';

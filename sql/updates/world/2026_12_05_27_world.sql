-- Stranglethorn Vale (Cape), 26597 / 26598 Mokk's event without static copies; 26602 Negolash as sourced
-- (internal notes G.md M1, G-E, G-F; plan S2).
-- Sourced: the three gorillas come one at a time through Witch Doctor Unbagwa's event, Mokk last (2010-12-01 [+8], [+3]); neither TDB
-- spawns 1511 / 1514 / 1516 and stale-c lists 1514 / 1516 gone in retail, so guids 317146 / 317149 / 317152 (Enraged Silverback),
-- 317154 (Mokk) and 317147 (Konda) - stacked within 0.4 yd below the cave with looping paths - are sniffed frames of the summons:
-- Mokk could be killed and his heart looted without the event, and a second Mokk stood there during it. "The three mobs net no XP or
-- loot" (2011-01-28 [+21]) and "the giant is not lootable" (2011-05-02 [+11]): both TDBs flags_extra 64 (no XP) on 1511 / 1514 / 1516 /
-- 1494 and LootID 0 on 1511 (Mokk keeps the heart). Negolash casts Knockdown 5164 every 15-18 s and his summon has an out-of-combat
-- timer (both TDBs: type 1, 300 s); mop's type 6 / 30 s left every click's Negolash standing until someone killed him.
-- Less grindy (not certain): Gorilla Fang 2799 at 50 % on the Cape gorillas (both TDBs 50; mop 30).
-- Konda's entry belongs to scope H; only this event uses 1516 (H skips it: G hand-off H-H).

DELETE FROM `creature_addon` WHERE `guid` IN (317146,317147,317149,317152,317154);
DELETE FROM `waypoint_data` WHERE `id` IN (317146,317147,317149,317152,317154);
DELETE FROM `creature` WHERE `guid` IN (317146,317149,317152) AND `id`=1511;
DELETE FROM `creature` WHERE `guid`=317154 AND `id`=1514;
DELETE FROM `creature` WHERE `guid`=317147 AND `id`=1516;

UPDATE `creature_template` SET `flags_extra`=`flags_extra`|64 WHERE `entry` IN (1494,1511,1514,1516);
UPDATE `creature_template` SET `lootid`=0 WHERE `entry` IN (1511,1494);
UPDATE `creature_loot_template` SET `ChanceOrQuestChance`=50 WHERE `item`=2799 AND `entry` IN (1557,1558,1559,2521);

DELETE FROM `smart_scripts` WHERE `entryorguid`=1494 AND `source_type`=0 AND `id`=5;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(1494,0,5,0,0,0,100,0,5000,8000,15000,18000,0,11,5164,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Negolash - In Combat - Cast ''Knockdown''');
UPDATE `smart_scripts` SET `action_param2`=1, `action_param3`=300000 WHERE `entryorguid`=2289 AND `source_type`=1 AND `id`=0 AND `action_type`=12 AND `action_param1`=1494;

-- Our Tribe, Imprisoned 24852: the brave freed from a Quilboar Cage speaks, runs off and is gone; the cage has a brave again
-- before it closes.
--
-- Sourced: warcraft.wiki.gg "After a cage is opened, a Captured Brave will emerge and speak one of the following ... The Captured
-- Brave will then run off and despawn"; Wowhead comment 2012-04-28 [+3] lists the three lines, which mop has as creature_text
-- 38345 group 0 (broadcast 38278-38280). Mop: the brave (one per cage, 0.1 yd, no AI) stays standing in the opened cage.
-- Neither TDB scripts it. Ours, the mechanism: the cage's loot state going to GO_ACTIVATED (SMART_EVENT_GO_STATE_CHANGED 70,
-- state 2; GameObject::Use reaches SetLootState(GO_ACTIVATED) only after the quest check and the credit, so a player without
-- the quest, or the client's separate report-use packet, cannot set it off) sets data on the brave inside; the brave runs 10 yd
-- forward from his facing (MOVE_OFFSET y = forward), turns invisible after 4 s and is removed 5 s later (SmartAI::UpdateDespawn).
-- Respawn: the cage never despawns. Its template (goober, consumable data5 0, noDamageImmune data11 0) makes GameObject::
-- LoadFromDB set GO_FLAG_NODESPAWN and respawn delay 0 (GetDespawnPossibility / IsDespawnAtAction both false), so after its
-- Data3 60 s in use GameObject::Update (GO_JUST_DEACTIVATED) sets it ready again and returns at "!m_respawnDelayTime": the cage
-- closes and stays. Its spawntimesecs (300) is never used and is left. The brave (ours): invisible at 4 s, removed at 9 s
-- (SmartAI::UpdateDespawn), respawn 50 s (mop 300), back at about 59 s, before the cage closes at 60 s.
UPDATE `gameobject_template` SET `AIName` = 'SmartGameObjectAI' WHERE `entry` = 202112;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 202112 AND `source_type` = 1;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`,
 `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`,
 `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(202112, 1, 0, 0, 70, 0, 100, 0, 2, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 38345, 3, 0, 0, 0, 0, 0, 0, 'Quilboar Cage - On Opened (loot state activated) - Set Data 1 1 on the Captured Brave inside');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 38345 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38345 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`,
 `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`,
 `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38345, 0, 0, 1, 38, 0, 100, 0, 1, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Brave - On Data Set 1 1 - Say Line 0 (random)'),
(38345, 0, 1, 2, 61, 0, 100, 0, 0, 0, 0, 0, 0, 59, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Brave - Linked - Set Run'),
(38345, 0, 2, 3, 61, 0, 100, 0, 0, 0, 0, 0, 0, 114, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 10, 0, 0, 'Captured Brave - Linked - Move 10 yd forward'),
(38345, 0, 3, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 4000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captured Brave - Linked - Despawn in 4 s');
UPDATE `creature` SET `spawntimesecs` = 50 WHERE `id` = 38345 AND `guid` IN (261087, 261504, 261505, 261673, 261690, 261691, 261722, 261723, 261724, 261725);

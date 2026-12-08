-- Swamp of Sorrows: Can't Take It With Them (27599): a Deceased Bogpaddle Privateer 46014 gave its Ditty Bag but left
-- an empty "Greetings" gossip window open (found by the smoke test of 2026-11-18, both factions).
-- Row 1 closed the gossip on the NPC itself (target 1), which closes nothing for the player; and even on the player it
-- would come too early, because the gossip handler sends the default menu after SmartAI unless an action overrides it
-- (NPCHandler.cpp HandleGossipHelloOpcode; only SMART_ACTION_SEND_GOSSIP_MENU sets the override).
-- Now: row 1 sends the (empty) menu to the player, which takes over the default one, and the new row 5 closes it on the
-- player; then the chain goes on as before (remove the gossip flag, timed reset).

DELETE FROM `smart_scripts` WHERE `entryorguid` = 46014 AND `source_type` = 0 AND `id` IN (1, 5);
INSERT INTO `smart_scripts`
(`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`,
 `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`,
 `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(46014, 0, 1, 5, 61, 0, 100, 0, 0, 0, 0, 0, 98, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Deceased Bogpaddle Privateer - Linked To Id 0 - Send Empty Gossip Menu To Invoker (overrides the default menu)'),
(46014, 0, 5, 2, 61, 0, 100, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 'Deceased Bogpaddle Privateer - Linked To Id 1 - Close Gossip For Invoker');

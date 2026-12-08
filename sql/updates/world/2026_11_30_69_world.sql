-- Ashenvale, 13640 Management Material, fix round 1 (walk W3): a peon the stalker kills still leaves his wood.
-- Sourced: comments 2010-11-28 (reply: "by design the Stalker is suppose to kill the Peon, because after doing so you
--   still get wood"), 2011-01-28 ("the orc dies, the wood's there"), 2014-07-14 ("they both died and I still got my
--   wood"); and the wood is the pile, not a drop of the stalker (item comment 2013-03-05: "They do in fact not drop from
--   the stalkers ... they are picked up from the stacks of wood"; Wowhead: contained in the object only) - so the
--   stalker's loot row removed by 2026_11_30_07 stays removed.
-- mop: the pile came only from the peon's own list, 10 s into the chop, and a dead peon's list stops; the stalker reaches
--   him about 3 s after it appears. About every second peon left nothing.
-- Ours: how the pile gets there - the stalker casts 63043 Summon Wood (the pile, 120 s, at its own feet, within 1 yd of the
--   peon) as it kills him.
UPDATE `smart_scripts` SET `link` = 7 WHERE `entryorguid` = 33458 AND `source_type` = 0 AND `id` = 5;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 33458 AND `source_type` = 0 AND `id` = 7;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(33458, 0, 7, 0, 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 63043, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ashenvale Stalker - Linked (peon killed) - Cast Summon Wood');

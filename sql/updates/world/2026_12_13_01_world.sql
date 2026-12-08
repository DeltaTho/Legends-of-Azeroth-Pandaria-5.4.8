-- Lost Isles: Hobart's accept lines no longer cut someone else's egg scene (walk LW4 minor; as 2026_12_12_45 for Bamm).
--
-- Hobart 38120 says his accept lines (ids 201 24671, 202 24744, 214 24856, 215 24954, 216 24958, 217 25214) with
-- SMART_ACTION_TALK on himself, which resets his text-over state; his 24744 hand-in scene (203-207) is chained by TEXT_OVER on it,
-- so another player accepting one of those quests during the scene cut the Greely lines and "Shut it down". SIMPLE_TALK (84)
-- says the same group without touching that state; $n is still the invoker (SmartScript.cpp:180-195). Id 203 (the scene's
-- first line) stays a TALK: the chain needs it.
UPDATE `smart_scripts` SET `action_type` = 84 WHERE `entryorguid` = 38120 AND `source_type` = 0 AND `id` IN (201, 202, 214, 215, 216, 217);

-- Kezan K-C1 (E2): "Fourth and Goal" (24503 / 28414) scores only an aimed kick.
-- spell_fourth_and_goal_kick_footbomb moves from 70052 (the triggered missile, which credited every kick
-- AfterCast) to 70051 (the shredder 37213's bar spell, TARGET_DEST_TRAJ), where the script reads the
-- client's aim before target selection and credits 37203 only when the arc passes the goal target.
-- Sourced: quest text / wiki boss emote "Kick the Footbomb between the smokestacks up and behind the
-- opposing goal!". Ours: the arc test and its 12 yd tolerance (zone_kezan.cpp).
DELETE FROM spell_script_names WHERE spell_id IN (70051, 70052) AND ScriptName = 'spell_fourth_and_goal_kick_footbomb';
INSERT INTO spell_script_names (spell_id, ScriptName) VALUES
(70051, 'spell_fourth_and_goal_kick_footbomb');

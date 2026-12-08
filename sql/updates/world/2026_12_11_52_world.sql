-- Kezan K-C1 (coverage 1.4): the Kezan Citizens comment on "The New You" (14109 / 14110).
-- Sourced: wiki The_New_You "On accept" - a Kezan Citizen whispers BroadcastText 40307; BroadcastText 40308 "Szabo. He's so
-- hot right now!" (KB 14109 claim 6 gives it to a citizen). Neither TDB has rows for these lines.
-- Ours: 40308's moment (when Szabo makes the Hip New Outfit, spell 66781), the nearest citizen as speaker (40 / 25 yd), the say type
-- of 40308. Spoken by quest_kezan_the_new_you / spell_kezan_create_hip_new_outfit (zone_kezan.cpp; restart needed).
DELETE FROM creature_text WHERE CreatureID IN (35063, 35075) AND GroupID IN (0, 1);
INSERT INTO creature_text (CreatureID, GroupID, ID, Text, Type, Language, Probability, Emote, Duration, Sound, SoundType, BroadcastTextId, TextRange, comment) VALUES
(35063, 0, 0, 'Hey look, it''s $n. I bet $g he''s : she''s; loaded. I hear that $g he''s : she''s; going after the Trade Prince''s job!', 15, 0, 100, 0, 0, 0, 0, 40307, 0, 'Kezan Citizen - The New You accepted (whisper, wiki)'),
(35075, 0, 0, 'Hey look, it''s $n. I bet $g he''s : she''s; loaded. I hear that $g he''s : she''s; going after the Trade Prince''s job!', 15, 0, 100, 0, 0, 0, 0, 40307, 0, 'Kezan Citizen - The New You accepted (whisper, wiki)'),
(35063, 1, 0, 'Szabo. He''s so hot right now!', 12, 0, 100, 0, 0, 0, 0, 40308, 0, 'Kezan Citizen - Hip New Outfit made (moment ours)'),
(35075, 1, 0, 'Szabo. He''s so hot right now!', 12, 0, 100, 0, 0, 0, 0, 40308, 0, 'Kezan Citizen - Hip New Outfit made (moment ours)');
UPDATE quest_template_addon SET ScriptName = 'quest_kezan_the_new_you' WHERE ID IN (14109, 14110);
DELETE FROM spell_script_names WHERE spell_id = 66781 AND ScriptName = 'spell_kezan_create_hip_new_outfit';
INSERT INTO spell_script_names (spell_id, ScriptName) VALUES (66781, 'spell_kezan_create_hip_new_outfit');

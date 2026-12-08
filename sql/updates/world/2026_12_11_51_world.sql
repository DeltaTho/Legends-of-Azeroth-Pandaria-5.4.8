-- Kezan K-C1 (K-Q review M6, KA F-16): Sister Goldskimmer's line on accepting "Learning the Word" (14009).
-- Sourced: BroadcastText 49030 (one per trainer, 49028-49034; the others are KA-16's). Said by npc_sister_goldskimmer::OnQuestAccept
-- (zone_kezan.cpp; the ScriptName is bound by kz-q 2026_12_11_12). Ours: emote 1 and range, as the other trainers' rows.
DELETE FROM creature_text WHERE CreatureID = 34692 AND GroupID = 1;
INSERT INTO creature_text (CreatureID, GroupID, ID, Text, Type, Language, Probability, Emote, Duration, Sound, SoundType, BroadcastTextId, TextRange, comment) VALUES
(34692, 1, 0, 'All you gotta do is learn Shadow Word: Pain and use it on some of the training dummies around here!', 12, 0, 100, 1, 0, 0, 0, 49030, 0, 'Sister Goldskimmer - 14009 accepted');

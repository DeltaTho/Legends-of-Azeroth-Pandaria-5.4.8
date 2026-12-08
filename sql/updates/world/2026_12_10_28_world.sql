-- Bael'dun Digger Corpse 36869: no mining emote on the corpses (coverage / review M1, walk W2 M5).
-- Sourced: creature_template_addon 36869 in both TDBs (12.1.0 and 4.4.2): emote 0, aura 29266 (dead pose); mop had emote 233
-- (EMOTE_STATE_WORK_MINING), which the 19 corpses added in 2026_12_10_25 would have inherited. 36870 already has emote 0.
-- Ours: nothing.
UPDATE `creature_template_addon` SET `emote`=0 WHERE `entry`=36869;

-- Kezan KB-B4 (14120 A Bazillion Macaroons?! .. 14125 447): fiery boulders rain down while Mount Kajaro erupts.
-- Sourced: the 5.4.8 spells 70473 "A Bazillion Macaroons?!: Summon Fiery Boulder Caster" (-> 37748) and 70472 "...: Fiery
-- Boulder" (DUMMY on a destination), the quest texts. Ours: who summons the caster and how often (player_kezan_bazillion_boulders:
-- every 15-30 s, 15-40 yd from a player outdoors in Kezan between the 14120 turn-in and 447 complete, private to him).
-- 37748 had neither AI nor script; its static copy is deleted by kz-q (2026_12_11_22). Idempotent.
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_bazillion_boulder_caster' WHERE `entry`=37748;

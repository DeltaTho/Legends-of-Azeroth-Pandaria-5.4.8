-- Lost Isles (LI-C2): 24864 Irresistible Pool Pony - the lured hatchlings leave with their player (dossier L3 F11; C++
-- loi_npc_pool_pony_hatchling).
-- What the player sees: nothing new while on the quest; after an abandon, a logout or a teleport (150 yd) the hatchlings
-- that followed him are gone instead of standing there for good (and doubling on a retake).
-- Ours: the leash and the check (no source; 44589 had no AI).
UPDATE `creature_template` SET `ScriptName` = 'npc_li_pool_pony_hatchling', `AIName` = '' WHERE `entry` = 44589;

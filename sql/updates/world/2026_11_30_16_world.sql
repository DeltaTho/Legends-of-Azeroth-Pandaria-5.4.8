-- Ashenvale, 13848 Bad News Bear-er: Commander Grimfang (34122, the quest's ender at Zoram'gar) is immune to players and NPCs
-- as both TDBs (unit_flags 768); mop had 512 only, so Alliance players could kill the turn-in NPC.
UPDATE `creature_template` SET `unit_flags`=768 WHERE `entry`=34122;

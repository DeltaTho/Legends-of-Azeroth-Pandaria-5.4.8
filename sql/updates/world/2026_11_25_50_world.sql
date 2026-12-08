-- Arathi Highlands, Faldir's Cove: Blackwater Boon (95675, water breathing and +150 % swim speed, 30 min) for Sunken Treasure (26051)
-- and Drowned Sorrows (26055), the two quests played on the floor of The Drowned Reef.
-- Sourced: the buff on accepting either quest (warcraft.wiki.gg Notes of both quests; Wowhead comments 2010-11-27, 2010-12-02,
-- 2010-12-31, 2025-07-29); both quests carry 0x100000 in mop and both TDBs, TrinityCore's PLAYER_CAST_ON_ACCEPT (an accept spell the
-- player casts on itself). Its 30 minutes, Arathi Highlands only (AreaGroup 2974 = zone 45) and surviving death are the DBC spell's own.
-- Ours: spell_area rows instead of a one-shot accept cast. The core casts them on accept (Player::AddQuest -> SendQuestUpdate ->
-- UpdateZoneDependentAuras), keeps the buff while either quest is in the log, incomplete or complete (status mask 2|8 = 10), and
-- removes it on turn-in or abandon of the last of the two. It comes back on returning to the zone (the comments: lost in Wetlands
-- water, an instance or a battleground, and "no way to get it back": a retail fault, not kept), at login, at resurrection, at any
-- quest status change and, by the two rows on The Drowned Reef (area 328), on swimming back into the reef after the 30 minutes ran out.
DELETE FROM `spell_area` WHERE `spell` = 95675;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(95675,45,26051,0,0,0,2,1,10,11),
(95675,45,26055,0,0,0,2,1,10,11),
(95675,328,26051,0,0,0,2,1,10,11),
(95675,328,26055,0,0,0,2,1,10,11);

-- Ashenvale, They're Out There! (13980), fix round 1: Jinx's Elf Detection Ray 65739 only while 13980 is in the log
-- (incomplete 8 | complete 2 = 10), in the four areas of its AreaGroup 1643 (Silverwind Refuge 420, Mystral Lake 421,
-- Talondeep Vale 1276, The Skunkworks 4715). SpellInfo::CheckLocation requires one spell_area row to fit once any exists, so
-- after an abandon the aura falls at the next area change or login (Player::UpdateAreaDependentAuras), and the goggles no
-- longer work without the quest. Not at the moment of abandon: this core's quest-status pass over spell_area is commented out
-- (Player.cpp ~17525). autocast 0: the accept cast (SourceSpellID) and the goggles give the aura, as before. Ours.
DELETE FROM `spell_area` WHERE `spell`=65739;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(65739,420,13980,0,0,0,2,0,10,0),
(65739,421,13980,0,0,0,2,0,10,0),
(65739,1276,13980,0,0,0,2,0,10,0),
(65739,4715,13980,0,0,0,2,0,10,0);

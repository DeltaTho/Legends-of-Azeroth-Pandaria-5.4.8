-- Azshara, Bear's Head: a fall from the plateau does no harm (Xylem's Asylum 14299 and the chain after it).
-- Ships with zone_azshara_b3.cpp (spell_azshara_bears_head_safe_fall, player_azshara_spirit_world).
--
-- Sourced: Wowhead 14299 2012-12-22 [+3] "If you fall off when you're transported, there is a portal at the base of
-- the mountain toward the east that will take you up to the top"; 14389 2010-11-29 [+15] "if you simply jump off the
-- cliff and land in the area where Azuregos is you won't take even 1hp of fall damage". Spell.dbc: 82655 "Safe Fall"
-- (safe fall 999, 10 min) can be cast in Bear's Head 1224 only (AreaGroup 2103); its one cast in the data is effect 1
-- of 68744 "Fall to Death Portal". (69815 "Safe Fall", beside 69814 in the id block, is the same aura without area or
-- duration and has no caster at all.)
-- What was there: only a player who had used Ambitious Reach in the last ten minutes had it. The Tower Portal sets
-- the player down on the plateau at z 227, the refuge lies at z 147: walking off the edge was a fall of 77 yd or
-- more, a real death at any level.
-- OURS: how the plateau gives it - spell_area casts 82655 on everybody who enters Bear's Head, whatever his quests,
-- and the script casts it again when the ten minutes run out, or the buff is clicked off, inside the area. No quest
-- key: a player who abandons Xylem's Asylum on the plateau loses the portals' detection (2026_12_15_45) and must
-- still get down alive; the script also sends him to Xylem's Image at the summit, the quest's only giver.
-- A player who leaves Bear's Head in the air loses the spell there.
DELETE FROM `spell_area` WHERE `spell` = 82655 AND `area` = 1224;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(82655,1224,0,0,0,0,2,1,0,0);

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_azshara_bears_head_safe_fall';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(82655,'spell_azshara_bears_head_safe_fall');

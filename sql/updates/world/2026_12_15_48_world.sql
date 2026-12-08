-- Azshara, Turning the Tables (14391): the Spirit of Azuregos leaves the spirit world once the chain is done.
--
-- Sourced: at the end of Easy is Boring he says "Yeah, yeah. I'm on my way" and Turning the Tables sends the player to
-- Kalecgos to announce him; after Fade to Black he stands at the Northern Rocketway Terminus (2026_12_15_43). His one
-- spawn 311486 (36436, phase mask 4, asleep beside Anara) had no rule: a player who fell again after the chain, even
-- after Farewell, Minnow, still found him sleeping in Bear's Head.
-- OURS: the rule and its mechanism. He is seen until Turning the Tables 14391 is rewarded (he ends 14389, gives and
-- ends 14390 and gives 14391, also to a player who abandoned it), by anyone who is in the spirit world before that.
-- 49414 "Generic Quest Invisibility 1" (type 7) on the entry, and 68653 "See Quest Invis 1" (type 7, 1000, castable in
-- all Azshara) by spell_area in Bear's Head while 14391 is not rewarded; spell_area is re-read on the hand-in. Nothing
-- else in area 1224 carries a type-7 invisibility. Section B2's rows of 68653 are for areas 5333 and 4800.
-- Anara stays: she is the way back.
UPDATE `creature_template_addon` SET `auras` = '49414' WHERE `entry` = 36436;

DELETE FROM `spell_area` WHERE `spell` = 68653 AND `area` = 1224;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(68653,1224,0,14391,0,0,2,1,0,11);

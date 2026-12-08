-- Lost Isles: The Hammer and the Mechashark as 5.x players describe them (walk LW4-W1, dossier L3 U1; 24817 A Goblin in Shark's Clothing).
--
-- Was: The Hammer 36682 (level 8 elite, Health_mod 20 = 3,120 hp, DamageModifier 2) hit for about 17-23 per 2 s after the
-- shark's armor, while the Mechashark 38318 (Health_mod 3 = 411 hp) repairs 200 per 10 s: the shark out-healed him, and the
-- laser killed him in 8-10 s.
-- Sourced (evidence\quest_24817.md): npc 36682 comment 2013-02-22 [+5] "Health Doubled in Mists of Pandaria from 3,120 to 6,240"
-- (and 2013-12-20 "now over 6k"); quest comment 2012-09-01 (5.0): "roughly 6240hp", "100-130 damage a hit", Mechashark "roughly
-- 822 HP"; wiki: 5.0.4 doubled The Hammer's health; comments 2010-12-09 ("the shark takes big bites"), 2011-03-18 ("dying
-- about 17 times"). Both TDBs keep the 4.x modifiers (20 / 3, DamageModifier 1).
-- Numbers: 36682 Health_mod 40 -> 156 x 40 = 6,240 hp. 38318 Health_mod 6 -> 137 x 6 = 822 hp. 36682 DamageModifier 11.5 ->
-- per swing (24/14 + 3.485..5.23) x 2 x 11.5 = 120-160 before armor, 98-131 after the shark's 18 % (armor 239 vs level 8).
-- Ours: BaseAttackTime stays 2000 (the comment's "1-1.5 sec" is a guess; the slower swing is the less grindy value). Expected
-- fight: The Hammer ~57 dps against 822 hp + Repair 20 hps (~22 s to sink the shark); the shark's laser + barrage ~460 dps
-- (~14 s for 6,240 hp): hard, winnable with Repair used. A level-8 player swimming into him dies in two or three bites
-- ("stay well clear of The Hammer").
UPDATE `creature_template` SET `Health_mod` = 40, `DamageModifier` = 11.5 WHERE `entry` = 36682;
UPDATE `creature_template` SET `Health_mod` = 6 WHERE `entry` = 38318;

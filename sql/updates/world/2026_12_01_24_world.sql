-- Stonetalon Mountains (Horde), scope C/F: 26058 In Defense of Krom'gar Fortress - one Goblin Heavy Gun on each of the four
-- gun spots beside Bombgutz. Each spot held a 41894 0.1-0.3 yd from the usable 41895 (311261-311264). In both TDBs 41894 is
-- the hidden copy (template auras 78285 invisibility + 29266 feign death); nothing in mop or either TDB refers to it (no
-- spellclick, no SmartAI, no summon). The four unused copies are removed so only the clickable guns stand there.
DELETE FROM `creature_addon` WHERE `guid` IN (271232,271233,271234,271235);
DELETE FROM `creature` WHERE `guid` IN (271232,271233,271234,271235) AND `id`=41894;

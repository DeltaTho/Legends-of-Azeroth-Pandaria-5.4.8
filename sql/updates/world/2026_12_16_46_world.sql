-- Azshara, 14484 Head of the Snake: Lord Kassarus 36822 "stays in the exact same spot and never moves" (Wowhead
-- 2010-12-08). He had no movement row and chased his victim, with the Gob Squad out usually a goblin.
-- Rooted 1 roots him at spawn (Creature::UpdateEntry). His SmartAI still reaches: Impaling Spine 69463 has 80 yd range.
DELETE FROM `creature_template_movement` WHERE `CreatureId` = 36822;
INSERT INTO `creature_template_movement` (`CreatureId`, `Ground`, `Swim`, `Flight`, `Rooted`, `Chase`, `Random`, `InteractionPauseTimer`) VALUES
(36822, 1, 1, 0, 1, 0, 0, NULL);

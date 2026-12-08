-- Azshara: thirteen invisible bunnies and vehicle seats no longer show up as rabbits.
-- Section E (contract from sections A2 and D2: the two lists compared, the rest fixed here).
--
-- What the player sees: a summoned copy of one of these bunnies or seats is never a rabbit (the grapple points and
-- tower seats of Slinky's climb, the Azsharite core cart, the light-and-magic bunnies scripts summon).
-- Each entry has two creature_template_model rows, display 328 (a rabbit) and its invisible stalker display, both
-- with Probability 1 and no trigger flag, so CreatureTemplate::GetRandomValidModel gave the rabbit every second time.
-- The static Azshara spawns were never affected: each carries its own creature.modelid, which ObjectMgr::ChooseDisplayId
-- takes first. Only summons and spawns without a model id drew from the weights (one 35845 in zone 6101).
-- Sourced: both TDBs (4.4.2 build 57294 and 12.1.0 build 69497, row for row) have Probability 0 on the 328 row and 1
-- on the other for all thirteen, and flags_extra 0. Same fix as 2026_12_14_53 / _56 (35585, 35761) and
-- 2026_12_17_22 (ten Twilight Skies bunnies).
-- The entries: the ten of section A2's list (35845, 36126, 36707, 36738, 36716, 36718, 36720, 36753, 36754, 36755)
-- and three more found by the same query over every entry spawned in the zone (34346, 36025, 36654). Not touched:
-- 721 Rabbit itself.
-- Idempotent: absolute UPDATE.
UPDATE `creature_template_model` SET `Probability` = 0 WHERE `CreatureDisplayID` = 328 AND `Idx` = 0
  AND `CreatureID` IN (34346, 35845, 36025, 36126, 36654, 36707, 36716, 36718, 36720, 36738, 36753, 36754, 36755);

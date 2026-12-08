-- Azshara, Orgrimmar Rear Gate: one Ag'tor Bloodfist in each state of the gate.
-- Section E, dossier E ("Rear Gate battle"), draft E-visibility block A. NEEDS 2026_12_14_25 (section A1), which makes
-- the two layers: phase 123 = the gate under attack (14146 in the log, or rewarded with 14155 not taken, or 14155
-- incomplete), phase 124 = the quiet gate (everybody else, Alliance included). Without that file these rows hide
-- both Ag'tors from everybody.
--
-- What the player sees
--  * Quiet gate: Ag'tor Bloodfist 8576 at his post, giving 14117 / 14118 / 14128 and taking 14117 / 14118 / 14127 /
--    25648, as today.
--  * Gate under attack: he is gone; in his place Ag'tor 35194 fights the Talrendis Raiders beside the Orgrimmar
--    Gatekeepers until the Talrendis Ancient is dead. He gives and takes the same quests between blows.
--  Before, both stood 24 yd apart in every state, the second one mute.
-- Sourced: Wowhead (Ag'tor 2010-11-26 [+12], 2011-05-03 [+2]; 14117 2013-03-25 [+27]; 14118 [+22]: during the attack
-- Ag'tor fights); 35194 is the template made for it (neither TDB spawns it: their sniffers were never in the battle).
-- Ours, and against those same comments: the fighting Ag'tor serves quests. On retail he did not ("impossible to
-- turn in any quests to Ag'tor" until Arborcide was done; 35194 has npcflag 0 in both TDBs), which left 14117 /
-- 14118 / 14127 / 14128 / 25648 without giver and ender for as long as a player sat on the gate quests. The pass's
-- rule is a giver and an ender in every state, so 35194 gets 8576's quest rows and the quest-giver flag. To go back
-- to the retail behaviour delete block 3 below and nothing else.
-- Ours as well: the phase ids (A1's), and how the fight is kept a fight:
--  * DamageModifier 0.05: at level 45 he would bring a level 11-12 raider from full health to its 85 % sparring floor
--    or to 1 health in one blow (Unit::DealDamage cuts a killing blow of an NPC to "health - 1"), and the gate would
--    be a row of 1-health raiders. With 0.05 he hits for about 4 and wears a raider down to the floor in ten swings.
--    Kill credit never depended on him (raiders carry NO_PLAYER_DAMAGE_REQ since 2026_12_14_25).
--  * Sparring floor 85 % for himself: thirty archers with a 60 s respawn would otherwise shoot him down in time.
--  He has no creature_text. A say would be safe: ranged text goes to players InSamePhase (mask and phase ids).
-- Idempotent: absolute UPDATEs; DELETE + INSERT.

-- 1. One Ag'tor per layer.
UPDATE `creature` SET `phaseId` = 123 WHERE `guid` = 242037 AND `id` = 35194;
UPDATE `creature` SET `phaseId` = 124 WHERE `guid` = 195626 AND `id` = 8576;

-- 2. A fight that lasts.
UPDATE `creature_template` SET `DamageModifier` = 0.05 WHERE `entry` = 35194;
DELETE FROM `creature_sparring_template` WHERE `creature_id` = 35194;
INSERT INTO `creature_sparring_template` (`creature_id`,`health_limit_pct`,`comment`) VALUES
(35194,85,'Ag''tor Bloodfist - endless fight with the Talrendis Raiders at the Rear Gate (14146)');

-- 3. The fighting Ag'tor gives and takes what the standing one does (8576's rows without the retired 3506 Betrayed,
--    whose starter object is spawned nowhere). A talk in mid-fight is allowed by the core
--    (Player::GetNPCIfCanInteractWith has no combat rule).
UPDATE `creature_template` SET `npcflag` = 2 WHERE `entry` = 35194;
DELETE FROM `creature_queststarter` WHERE `id` = 35194;
INSERT INTO `creature_queststarter` (`id`,`quest`) VALUES (35194,14117),(35194,14118),(35194,14128);
DELETE FROM `creature_questender` WHERE `id` = 35194;
INSERT INTO `creature_questender` (`id`,`quest`) VALUES (35194,14117),(35194,14118),(35194,14127),(35194,25648);

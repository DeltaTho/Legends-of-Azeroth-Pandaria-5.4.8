-- The Lost Isles, 25207 Good-bye, Sweet Oil: the 51 fires 202614 "Good-bye Sweet Oil Fire" appear after the button. L6 F3, plan R2.
-- They have phaseMask 1 (never seen); TDB 12.1.0 has them in phase 184 (63 rows). They must not burn before the button:
-- spell_area gives 73893 "Good-bye, Sweet Oil: See Quest Invisibility" (MOD_INVISIBILITY_DETECT type 4, amount 1) in area 4952
-- from 25207 complete until 25266 is rewarded. The fires get the matching invisibility (type 4, value 1) and phase 184.
-- What the player sees: no fires on the oil platform before the Big Red Button; after it (quest complete) "a lot of things
-- caught on fire" (Wowhead comment 2011-01-20) while he is in the Gallywix Labor Mine area 4952; gone again after 25266.
-- Sourced: the phase (TDB), the detect aura and its spell_area row (existing data). Ours: invisibility on the objects (no TDB
-- stores gameobject invisibility). They stay 184-only although the spell_area row reaches into 185 (TDB: 184).
-- Idempotent: DELETE + INSERT of the addon rows; the mask UPDATE is absolute.

DELETE FROM `gameobject_addon` WHERE `guid` IN (SELECT `guid` FROM (SELECT `guid` FROM `gameobject` WHERE `id` = 202614 AND `map` = 648) AS g);
INSERT INTO `gameobject_addon` (`guid`, `invisibilityType`, `invisibilityValue`) SELECT `guid`, 4, 1 FROM `gameobject` WHERE `id` = 202614 AND `map` = 648;
UPDATE `gameobject` SET `phaseMask` = 32768 WHERE `id` = 202614 AND `map` = 648 AND `phaseMask` IN (1, 32768);

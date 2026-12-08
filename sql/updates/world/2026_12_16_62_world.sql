-- Azshara, Blacken the Skies (24430): 'Command Center Bombed' can be earned, and the bomb only hurts what it is meant for.
-- Section C3, dossier C7-valormok-offensive (24430 claims 5-7, findings F1 and F4). Data only; works with or without the
-- wind rider script of 2026_12_16_64.
--
-- Before: the bunny hit by Bomb Explosion 69370 told "the closest Valormok Wind Rider within 50 yd" to credit "the closest
-- player within 3 yd" (36654 id 0 -> 36793 id 1). A ridden wind rider is charmed by its pilot, and a charmed creature runs
-- PossessedAI instead of its SmartAI (CreatureAI::OnCharmed -> Unit::UpdateCharmAI), so that SET_DATA reached nobody: the
-- objective could never complete. Any of the bunnies counted, the four on the northern tower included.
--
-- Now: the seven bunnies at the command center (2698..2732 / -3898..-3874, around Commander Jarrodenus and the quest's map
-- point 2694,-3882) give the kill credit 36906 straight to whoever cast the bomb: SMART_EVENT_SPELLHIT hands over the
-- caster (the wind rider) and CALL_KILLEDMONSTER on a vehicle credits the players in its seats. Per-guid scripts, which
-- replace the entry script for those spawns. The four northern-tower bunnies (237214, 237312, 237316, 237319) and any
-- bunny spawned later keep the entry script: they explode and burn, without credit.
-- Explosion and fire (62987, 52855, 60 s) are as before; the bunny that is hit now burns as well (the old row reached only
-- the others), and 3 s cooldowns keep one bomb from setting each bunny off once per neighbour.
--
-- Bomb Explosion 69370 (5.4.8 DBC): effect 0 DUMMY, 30 yd, and effect 1 SCHOOL_DAMAGE 2249, 10 yd, both
-- TARGET_UNIT_DEST_AREA_ENTRY. Without conditions an ENTRY target check filters nothing (Spell.cpp
-- WorldObjectSpellTargetCheck), so the damage also fell on Horde grunts and players under the bomb.
-- Ours: the dummy reaches only the bunnies and the damage only Talrendis Glaive Throwers (the quest's targets; nothing
-- sources bombs killing Defenders, Sentinels or Jarrodenus, whom the next quest has "gravely wounded", not dead).
--
-- Spawn rows of section F's entry 36654, changed here because the scene needs it: the eleven bunnies had MovementType 1 /
-- wander 3 (both TDBs: idle). They hang 6 to 80 yd above the ground on a roof and a tower; a ground creature that wanders
-- walks down to the floor and takes the fire with it.

UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `id` = 36654 AND `map` = 1;

-- Ours: a movement row that holds them up there. Neither TDB has one for 36654, but in this core a creature placed in the
-- air without Flight in creature_template_movement is dropped to the ground by the client, whatever the server holds: the
-- explosion and the fire would be drawn on the floor of the building and at the foot of the tower. The server position,
-- which the bomb's 30 yd test uses, does not depend on it.
DELETE FROM `creature_template_movement` WHERE `CreatureId` = 36654;
INSERT INTO `creature_template_movement` (`CreatureId`,`Ground`,`Swim`,`Flight`,`Rooted`) VALUES (36654,0,0,1,0);

-- Ours: the bunny becomes faction 35 (both TDBs: 190, neutral to everyone). A harmful spell that lands on a unit its caster
-- is not friendly to starts combat with it (Spell::DoAllEffectOnTarget -> Unit::CombatStart): every bomb on the building
-- put the pilot in combat with the bunnies, and each bunny then evaded, which strips its auras - the fire it had just
-- lit (SmartAI::EnterEvadeMode -> RemoveAuras). A friendly bunny is still found by the ENTRY target check.
UPDATE `creature_template` SET `faction` = 35, `AIName` = 'SmartAI' WHERE `entry` = 36654;
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` IN (36654,-237152,-237153,-237154,-237156,-237160,-237280,-237284);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36654,0,0,1,8,0,100,0,69370,0,3000,3000,0,45,0,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Spellhit ''Bomb Explosion'' - Set Data 0 1 (self)'),
(36654,0,1,0,61,0,100,0,0,0,0,0,0,45,0,1,0,0,0,0,11,36654,30,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Set Data 0 1 (other bunnies within 30 yd)'),
(36654,0,2,3,38,0,100,0,0,1,3000,3000,0,11,62987,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Data Set 0 1 - Cast ''Explosion'''),
(36654,0,3,4,61,0,100,0,0,0,0,0,0,11,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Cast ''Cosmetic - Low Poly Fire (with Sound)'''),
(36654,0,4,0,61,0,100,0,0,0,0,0,0,67,36654,60000,60000,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Create Timed Event (fire out after 60 s)'),
(36654,0,5,0,59,0,100,0,36654,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Timed Event - Remove Aura ''Cosmetic - Low Poly Fire'''),
(-237152,0,0,1,8,0,100,0,69370,0,3000,3000,0,45,0,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Spellhit ''Bomb Explosion'' - Set Data 0 1 (self)'),
(-237152,0,1,0,61,0,100,0,0,0,0,0,0,45,0,1,0,0,0,0,11,36654,30,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Set Data 0 1 (other bunnies within 30 yd)'),
(-237152,0,2,3,38,0,100,0,0,1,3000,3000,0,11,62987,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Data Set 0 1 - Cast ''Explosion'''),
(-237152,0,3,4,61,0,100,0,0,0,0,0,0,11,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Cast ''Cosmetic - Low Poly Fire (with Sound)'''),
(-237152,0,4,0,61,0,100,0,0,0,0,0,0,67,36654,60000,60000,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Create Timed Event (fire out after 60 s)'),
(-237152,0,5,0,59,0,100,0,36654,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Timed Event - Remove Aura ''Cosmetic - Low Poly Fire'''),
(-237152,0,6,0,8,0,100,0,69370,0,0,0,0,33,36906,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Light and Magic Bunny (command center) - On Spellhit ''Bomb Explosion'' - Kill Credit ''Talrendis Command Center'' to the bomber'),
(-237153,0,0,1,8,0,100,0,69370,0,3000,3000,0,45,0,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Spellhit ''Bomb Explosion'' - Set Data 0 1 (self)'),
(-237153,0,1,0,61,0,100,0,0,0,0,0,0,45,0,1,0,0,0,0,11,36654,30,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Set Data 0 1 (other bunnies within 30 yd)'),
(-237153,0,2,3,38,0,100,0,0,1,3000,3000,0,11,62987,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Data Set 0 1 - Cast ''Explosion'''),
(-237153,0,3,4,61,0,100,0,0,0,0,0,0,11,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Cast ''Cosmetic - Low Poly Fire (with Sound)'''),
(-237153,0,4,0,61,0,100,0,0,0,0,0,0,67,36654,60000,60000,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Create Timed Event (fire out after 60 s)'),
(-237153,0,5,0,59,0,100,0,36654,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Timed Event - Remove Aura ''Cosmetic - Low Poly Fire'''),
(-237153,0,6,0,8,0,100,0,69370,0,0,0,0,33,36906,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Light and Magic Bunny (command center) - On Spellhit ''Bomb Explosion'' - Kill Credit ''Talrendis Command Center'' to the bomber'),
(-237154,0,0,1,8,0,100,0,69370,0,3000,3000,0,45,0,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Spellhit ''Bomb Explosion'' - Set Data 0 1 (self)'),
(-237154,0,1,0,61,0,100,0,0,0,0,0,0,45,0,1,0,0,0,0,11,36654,30,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Set Data 0 1 (other bunnies within 30 yd)'),
(-237154,0,2,3,38,0,100,0,0,1,3000,3000,0,11,62987,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Data Set 0 1 - Cast ''Explosion'''),
(-237154,0,3,4,61,0,100,0,0,0,0,0,0,11,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Cast ''Cosmetic - Low Poly Fire (with Sound)'''),
(-237154,0,4,0,61,0,100,0,0,0,0,0,0,67,36654,60000,60000,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Create Timed Event (fire out after 60 s)'),
(-237154,0,5,0,59,0,100,0,36654,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Timed Event - Remove Aura ''Cosmetic - Low Poly Fire'''),
(-237154,0,6,0,8,0,100,0,69370,0,0,0,0,33,36906,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Light and Magic Bunny (command center) - On Spellhit ''Bomb Explosion'' - Kill Credit ''Talrendis Command Center'' to the bomber'),
(-237156,0,0,1,8,0,100,0,69370,0,3000,3000,0,45,0,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Spellhit ''Bomb Explosion'' - Set Data 0 1 (self)'),
(-237156,0,1,0,61,0,100,0,0,0,0,0,0,45,0,1,0,0,0,0,11,36654,30,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Set Data 0 1 (other bunnies within 30 yd)'),
(-237156,0,2,3,38,0,100,0,0,1,3000,3000,0,11,62987,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Data Set 0 1 - Cast ''Explosion'''),
(-237156,0,3,4,61,0,100,0,0,0,0,0,0,11,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Cast ''Cosmetic - Low Poly Fire (with Sound)'''),
(-237156,0,4,0,61,0,100,0,0,0,0,0,0,67,36654,60000,60000,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Create Timed Event (fire out after 60 s)'),
(-237156,0,5,0,59,0,100,0,36654,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Timed Event - Remove Aura ''Cosmetic - Low Poly Fire'''),
(-237156,0,6,0,8,0,100,0,69370,0,0,0,0,33,36906,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Light and Magic Bunny (command center) - On Spellhit ''Bomb Explosion'' - Kill Credit ''Talrendis Command Center'' to the bomber'),
(-237160,0,0,1,8,0,100,0,69370,0,3000,3000,0,45,0,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Spellhit ''Bomb Explosion'' - Set Data 0 1 (self)'),
(-237160,0,1,0,61,0,100,0,0,0,0,0,0,45,0,1,0,0,0,0,11,36654,30,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Set Data 0 1 (other bunnies within 30 yd)'),
(-237160,0,2,3,38,0,100,0,0,1,3000,3000,0,11,62987,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Data Set 0 1 - Cast ''Explosion'''),
(-237160,0,3,4,61,0,100,0,0,0,0,0,0,11,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Cast ''Cosmetic - Low Poly Fire (with Sound)'''),
(-237160,0,4,0,61,0,100,0,0,0,0,0,0,67,36654,60000,60000,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Create Timed Event (fire out after 60 s)'),
(-237160,0,5,0,59,0,100,0,36654,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Timed Event - Remove Aura ''Cosmetic - Low Poly Fire'''),
(-237160,0,6,0,8,0,100,0,69370,0,0,0,0,33,36906,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Light and Magic Bunny (command center) - On Spellhit ''Bomb Explosion'' - Kill Credit ''Talrendis Command Center'' to the bomber'),
(-237280,0,0,1,8,0,100,0,69370,0,3000,3000,0,45,0,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Spellhit ''Bomb Explosion'' - Set Data 0 1 (self)'),
(-237280,0,1,0,61,0,100,0,0,0,0,0,0,45,0,1,0,0,0,0,11,36654,30,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Set Data 0 1 (other bunnies within 30 yd)'),
(-237280,0,2,3,38,0,100,0,0,1,3000,3000,0,11,62987,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Data Set 0 1 - Cast ''Explosion'''),
(-237280,0,3,4,61,0,100,0,0,0,0,0,0,11,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Cast ''Cosmetic - Low Poly Fire (with Sound)'''),
(-237280,0,4,0,61,0,100,0,0,0,0,0,0,67,36654,60000,60000,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Create Timed Event (fire out after 60 s)'),
(-237280,0,5,0,59,0,100,0,36654,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Timed Event - Remove Aura ''Cosmetic - Low Poly Fire'''),
(-237280,0,6,0,8,0,100,0,69370,0,0,0,0,33,36906,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Light and Magic Bunny (command center) - On Spellhit ''Bomb Explosion'' - Kill Credit ''Talrendis Command Center'' to the bomber'),
(-237284,0,0,1,8,0,100,0,69370,0,3000,3000,0,45,0,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Spellhit ''Bomb Explosion'' - Set Data 0 1 (self)'),
(-237284,0,1,0,61,0,100,0,0,0,0,0,0,45,0,1,0,0,0,0,11,36654,30,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Set Data 0 1 (other bunnies within 30 yd)'),
(-237284,0,2,3,38,0,100,0,0,1,3000,3000,0,11,62987,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Data Set 0 1 - Cast ''Explosion'''),
(-237284,0,3,4,61,0,100,0,0,0,0,0,0,11,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Cast ''Cosmetic - Low Poly Fire (with Sound)'''),
(-237284,0,4,0,61,0,100,0,0,0,0,0,0,67,36654,60000,60000,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Create Timed Event (fire out after 60 s)'),
(-237284,0,5,0,59,0,100,0,36654,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Timed Event - Remove Aura ''Cosmetic - Low Poly Fire'''),
(-237284,0,6,0,8,0,100,0,69370,0,0,0,0,33,36906,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Light and Magic Bunny (command center) - On Spellhit ''Bomb Explosion'' - Kill Credit ''Talrendis Command Center'' to the bomber');

-- The wind rider's two SmartAI rows: id 1 was the credit that could not fire. Id 0 (flight aura on Data Set 0 1, sent by the
-- Grounded Wind Rider's click) is still what gets a wind rider into the air until 2026_12_16_64 replaces it.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36793 AND `source_type` = 0 AND `id` = 1;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 69370;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,69370,0,0,31,0,3,36654,0,0,0,0,'','Bomb Explosion (effect 0, dummy) - only the explosion bunnies'),
(13,2,69370,0,0,31,0,3,36890,0,0,0,0,'','Bomb Explosion (effect 1, damage) - only Talrendis Glaive Throwers');

-- The spellclick condition tested 24430 INCOMPLETE (type 9), so a pilot who lost his mount with both objectives done
-- had to walk back from Talrendis Point. Ours: a mount for as long as the quest is in the log (type 47, mask 8 | 2).
-- Its comment named another quest.
UPDATE `conditions` SET `ConditionTypeOrReference` = 47, `ConditionValue2` = 10,
  `Comment` = 'Grounded Wind Rider - spellclick only with Blacken the Skies in the log'
WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 36900 AND `SourceEntry` = 69328 AND `ConditionValue1` = 24430;

-- Azshara, Azsharite Experiment Number Two (14388): Assistant Greely 36077 shrinks the player, who rides a Rocketway Rat
-- 36437 to Gormungan 36297 and squeaks at him.
-- Sourced (warcraft.wiki.gg quest Notes; Wowhead quest 14388 comments):
--   * Greely asks "Are you ready to be shrunkified?" while the quest is in the log and casts Shrunkified 68710 (3 min);
--     a player could shrink again before handing in (2010-11-24 reply [+4]: "Before I turned in the quest i shrunk again
--     and hopped on a rat ... you can still mount rats so long as you are shrunken").
--   * SQUEAK!! is offered only to a player mounted on a rat (2010-11-24 reply [+18], 2012-04-29 [+5]).
--   * "EeeeEEEEEEKK!" - Gormungan stomps on the rat, the rider is thrown off and stunned and is full size again -
--     "Oh, $n, it was just you. Please don't scare me like that." (wiki; 2010-11-24 reply [+3]).
-- DBC 5.4.8: 68726 Riding a Rat = CONTROL_VEHICLE on the rat + a dummy aura (effect 1) on the rider, which the core
-- removes when the rider leaves the seat, so "has 68726 effect 1" = "is riding a rat". 68747 Giant Forcecast (target: a
-- unit; SpellVisual 14482; range id 1): FORCE_CAST 68746 Giant Stomp on its target + KILL_CREDIT 36438. 68746's only
-- target is 94 = the caster's own vehicle, so forced on the rider it hits exactly his own rat. 68749 Stun (5 s) targets
-- passenger 0 of the caster and so works only when a vehicle casts it.
-- Before: SQUEAK and the credit needed only the quest (on foot, full size); Gormungan cast 68746 and 68749 himself, which
-- found no target; the despawn went to the NEAREST rat within 5 yd, another rider's or a riderless one; a full-size
-- player could ride; Greely's "shrunkified" line showed to everyone (two texts, no conditions).
-- Ours: Gormungan is the caster of 68747 (read from its target, visual and name; before, the player cast it on himself);
-- the extra direct credit row; a rat that loses its rider for any reason leaves and respawns at the terminus (no source
-- says what an abandoned rat did; alive and far from home it would be lost to the next player).
-- "Has 68726 effect 1" holds only while the scripts of file 2026_12_16_02 keep that aura from outliving the ride (it is
-- no longer saved, and it ends with the shrink).
-- SHIPS ONLY WITH THE C++ of spell_azshara_shrunkified (zone_azshara_b6.cpp, file 2026_12_16_02): the rat's click now
-- depends on an aura, and the client is told that a creature is clickable only when its NPC flags are sent. Nothing
-- re-sends them when an aura lands (Player::UpdateForQuestWorldObjects runs on quest changes), so the script does it when
-- Shrunkified is applied and removed. Without it the rats standing around Greely stay unclickable after the shrink.

-- 1. Greely, menu 10797. 14969 "Grapplehammer relies on me..." is the default; 14970 and the shrink option show while
--    14388 is in the log, complete or not (QUESTSTATE mask 10 = in progress 8 + complete 2).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 10797 AND `SourceEntry` = 14970;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10797 AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(14,10797,14970,0,0,47,0,14388,10,0,0,0,0,'','Greely text 14970 (ready to be shrunkified?) - Azsharite Experiment Number Two in the log'),
(15,10797,0,0,0,47,0,14388,10,0,0,0,0,'','Greely option Shrink me! - Azsharite Experiment Number Two in the log');
UPDATE `gossip_menu_option` SET `OptionNpcflag` = 1 WHERE `MenuID` = 10797 AND `OptionID` = 0;

--    Greely casts Shrunkified herself (wiki: "Greely casts Shrunkified"); before, the player cast it on himself, untriggered,
--    which a mounted player cannot. Only ids 0-2 are touched: ids 3-4 belong to Dozercism (Secret Lab section).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36077;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36077 AND `source_type` = 0 AND `id` IN (0, 1, 2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
  `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,
  `action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,
  `target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36077,0,0,1,62,0,100,0,10797,0,0,0,0,11,68710,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Assistant Greely - On Gossip Select 10797/0 - Cast Shrunkified on the player'),
(36077,0,1,2,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Assistant Greely - Linked - Close Gossip'),
(36077,0,2,0,61,0,100,0,0,0,0,0,0,1,0,0,1,0,0,0,7,0,0,0,0,0,0,0,0,'Assistant Greely - Linked - Say Line 0 (Move fast, $n!)');

-- 2. Only a shrunken player can mount a rat. The quest condition goes: Shrunkified comes from Greely's option alone, and
--    a player who has completed the objective may still ride (comment above).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 36437 AND `SourceEntry` = 68726;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,36437,68726,0,0,1,0,68710,0,0,0,0,0,'','Rocketway Rat spellclick - the clicker is Shrunkified');

-- 3. SQUEAK!! (10780/2): quest in progress, shrunken and riding a rat.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10780 AND `SourceEntry` = 2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10780,2,0,0,9,0,14388,0,0,0,0,0,'','Gormungan SQUEAK - Azsharite Experiment Number Two in progress'),
(15,10780,2,0,0,1,0,68726,1,0,0,0,0,'','Gormungan SQUEAK - riding a Rocketway Rat'),
(15,10780,2,0,0,1,0,68710,0,0,0,0,0,'','Gormungan SQUEAK - Shrunkified');
UPDATE `gossip_menu_option` SET `OptionNpcflag` = 1, `ActionMenuID` = 0 WHERE `MenuID` = 10780 AND `OptionID` = 2;

-- 4. Gormungan, ids 5-13 (ids 0-4 are the two earlier quests, previous file).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36297 AND `source_type` = 0 AND `id` BETWEEN 5 AND 13;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
  `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,
  `action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,
  `target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36297,0,5,6,62,0,100,0,10780,2,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gormungan - On Gossip Select 10780/2 (SQUEAK) - Store the squeaker'),
(36297,0,6,7,61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gormungan - Linked - Close Gossip'),
(36297,0,7,8,61,0,100,0,0,0,0,0,0,1,0,3000,0,0,0,0,1,0,0,0,0,0,0,0,0,'Gormungan - Linked - Say Line 0 (EeeeEEEEEEKK!)'),
(36297,0,8,9,61,0,100,0,0,0,0,0,0,11,68747,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gormungan - Linked - Cast Giant Forcecast on the squeaker (credit; he stomps his own rat)'),
(36297,0,9,10,61,0,100,0,0,0,0,0,0,33,36438,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gormungan - Linked - Quest Credit Gormungan Scared (also if the cast failed)'),
(36297,0,10,0,61,0,100,0,0,0,0,0,0,28,68710,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Gormungan - Linked - Remove Shrunkified from the squeaker'),
(36297,0,13,0,52,0,100,0,0,36297,0,0,0,1,1,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Gormungan - On Text Over Line 0 - Say Line 1 (Oh, $n, it was just you) to the squeaker');

-- 5. Rocketway Rat: stomped (68746 arrives from its own rider) it stuns the rider as the vehicle and throws him off; a rat
--    without a rider stops being clickable, leaves 1 s later and respawns at the terminus on its spawn timer (300 s plus
--    the 60 s corpse time). SmartAI stays active on a ridden vehicle (SmartAI::OnCharmed does not hand the creature to
--    PossessedAI).
--    The template gets UNIT_NPC_FLAG_SPELLCLICK (16777216): a respawn resets the NPC flags to the template's
--    (Creature::setDeathState, JUST_RESPAWNED) and the vehicle kit sets the flag only when the creature enters the world,
--    so with npcflag 0 a rat that had respawned once could not be clicked again until the grid reloaded.
--    The rat is pacified from the moment it is ridden: when a rider leaves, SmartAI::OnCharmed(false) starts an attack on
--    him (the rule that a vehicle leaves its passenger alone is not reached by SmartAI), so every rat ran at its ex-rider
--    and flagged him in combat for the seconds until it left. Unit::Attack refuses a pacified unit. The event runs on
--    both ends of the charm and before that attack; the flag is gone with the respawn. Scurry 68728 has no prevention
--    type, so the rider can still use it. Ours (no source has a rat biting its rider).
UPDATE `creature_template` SET `AIName` = 'SmartAI', `npcflag` = `npcflag` | 16777216 WHERE `entry` = 36437;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36437 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
  `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,
  `action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,
  `target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36437,0,0,1,8,0,100,0,68746,0,0,0,0,11,68749,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Rocketway Rat - On Spellhit Giant Stomp - Cast Stun (hits its rider)'),
(36437,0,1,0,61,0,100,0,0,0,0,0,0,28,68726,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Rocketway Rat - Linked - Remove Riding a Rat (throws the rider off)'),
(36437,0,2,3,28,0,100,0,0,0,0,0,0,83,16777216,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Rocketway Rat - On Passenger Removed - Remove Spellclick Flag (back on respawn)'),
(36437,0,3,0,61,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Rocketway Rat - Linked - Despawn after 1 s'),
(36437,0,4,0,29,0,100,0,0,0,0,0,0,18,131072,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Rocketway Rat - On Charmed (ridden / rider left) - Set Pacified (does not attack its ex-rider)');

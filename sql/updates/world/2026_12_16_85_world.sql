-- Azshara, Fade to Black (24467): the Sable Ridge scene (Twilight Lord Katrana 36638, Malicion 36649, Kalecgos 36689).
-- Katrana is npc_azshara_twilight_lord_katrana and Malicion npc_azshara_malicion (zone_azshara_c4.cpp), on the existing
-- positions, texts, summon and Frostfire Breath kill; Kalecgos keeps his SmartAI. This file must ship with the scripts.
--
-- Sourced (Wowhead 24467 comments, wiki Fade_to_Black):
--  * either pull starts both; Malicion lifts off as if to attack, then stops and watches over the altar while Katrana
--    yells and fights (2012-05-19 [+1] / [+2]; 2010-11-24 [+34]; 2010-12-01 [+12]).
--  * her barrier breaks when she is dragged through Malicion's flames (2012-01-18 [+2]).
--  * at Katrana's death Malicion grabs the one closest, carries him in front of where he started and says his line;
--    Kalecgos arrives, yells, kills him, says "And so it is done." and takes the turn-in (wiki; 2010-11-24 [+11];
--    2010-12-06 [+1]; 2013-06-02 [+5]).
--  * the scene runs for anyone, on the quest or not (2012-01-27 [+7]; 2012-05-19).
--  * Malicion deals no damage to players (2010-11-23 [+1] reply; 2010-11-24 [+0]); orchestrator ruling 2026-12-05.
--  * Kalecgos is friendly to both sides (faction 2110 in both TDBs; mop had 1801, hostile to the Alliance).
-- Inferred, not sourced: that Flame Burst 69113-69115 / 88596 are Malicion's "flames" (the DBC id block beside 69135
-- Twilight Barrier and 69143 Summon Malicion; no sniff, comment or script names the caster or the spell). 69115 brings
-- its DBC knock-back (about 8 yd, players within 8 yd of the landing) and with it a cast interrupt; no comment mentions
-- being thrown about, so both are to be judged in play (to drop them: a condition 13/1/69115 that excludes everyone).
-- Ours: the 40 yd of the flames and the 60 yd of the grab; "closest to Katrana" counted among living PLAYERS, chosen
-- once (a pet or totem in the seat earns no credit); the area credit on his death (DBC 69853 Malicion Kill Credit,
-- KILL_CREDIT2 36649, 60 yd, castable while dead, unused until now: it also reaches group members, the quest being
-- sharable); the flame timing (first after 5-7 s, then every 9-12 s) and that its knock-back moves players only; the
-- lift-off on a pull only (the old script lifted him off for any hostile within 20 yd in sight, where he then hovered
-- for ever); Malicion landing again within 10 s when Katrana is not fighting; a failsafe, he goes home when he is
-- still alive 90 s after the grab began, and stands down after 15 s without a signal from Katrana; the
-- don't-set-in-combat attribute on the flames, which are removed when he stands down; that he never fights back
-- but can be fought and killed while he watches (high levels did, 2010-11-24 [+5]), his death by any hand giving the
-- same area credit; the pair's respawn (Katrana 120 s after her death as before: 60 s corpse + 60 s spawn time;
-- Malicion's corpse 60 s instead of the rank's 300, and he returns with her, or alone 120 s after his death while
-- she lives; pulled while he is dead she brings him back on the spot). The flame patch still burns
-- for its DBC 10 a tick: the no-damage ruling is kept for his melee, the patch is what the barrier story needs.
-- Not reproduced: retail's failure when Katrana was one-shot (no grab, no Kalecgos, Malicion evading in the air).
--
-- What this replaces (code on main): conditions 22/2/36638 and 22/3/36649 let only a player on the
-- quest start the scene (a pet's killing blow or a helper never did); Malicion grabbed the player stored at his first
-- line-of-sight event, up to 180 s old and never cleared; the grabbed player cast Ride Vehicle 43671 untriggered
-- (refused while mounted, shapeshifted or casting); the 83 elite hit the level 19 once before the grab; Katrana's death
-- reached him only within 20 yd; the credit went to the stored player alone.
-- Vehicle 571 seat 6746 has no CAN_ENTER_OR_EXIT but is usable by override (VehicleSeat flagsB), so the forced rider is
-- seated and cannot leave; Malicion's death removes the ride aura and drops him.

-- 1. No damage to players, and none during the grab (DamageModifier 0 -> damage 0, clamped to 1).
UPDATE `creature_template` SET `DamageModifier` = 0 WHERE `entry` = 36649;
-- 2. Kalecgos as both TDBs.
UPDATE `creature_template` SET `faction` = 2110 WHERE `entry` = 36689;
-- 3. The scene for anyone.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceEntry` IN (36638,36649) AND `SourceId` = 0;
-- 4. Malicion is not clickable (neither TDB has the row; with cast_flags 2 the click did nothing).
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 36649 AND `spell_id` = 43671;
-- 5. The area credit and the flames' knock-back reach players only.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (69853, 69115);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,69853,0,0,32,0,16,0,0,0,0,0,'','Malicion Kill Credit - players only'),
(13,1,69115,0,0,32,0,16,0,0,0,0,0,'','Flame Burst - the knock-back moves players only');

-- 6. Katrana: scripted.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36638 AND `source_type` = 0;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_azshara_twilight_lord_katrana' WHERE `entry` = 36638;

-- 7. Malicion: scripted (npc_azshara_malicion). His SmartAI rows go: SMART_ACTION_REMOVE_TIMED_EVENT cannot be used
--    on this core (SmartScript::OnUpdate replays the removal list every update and never empties it, so a removed
--    timed event can never be created again), and a watcher who must not fight cannot run through UpdateVictim.
--    Waypoints 36649 stay in the table, unused (the script flies to point 1 itself).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36649 AND `source_type` = 0;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_azshara_malicion' WHERE `entry` = 36649;

-- 7b. The flame patch does not put Malicion in combat with the player it lands on (69115 is a negative spell; 88596 is
--     its fire). No smart_scripts row casts either.
DELETE FROM `spell_custom_attribute` WHERE `spell` IN (69115, 88596) AND `attribute` = 'SPELL_ATTR0_CU_DONT_SET_IN_COMBAT_STATE';
INSERT INTO `spell_custom_attribute` (`spell`,`attribute`,`comment`) VALUES
(69115,'SPELL_ATTR0_CU_DONT_SET_IN_COMBAT_STATE','Flame Burst (Malicion, Azshara) - the watcher stays out of combat'),
(88596,'SPELL_ATTR0_CU_DONT_SET_IN_COMBAT_STATE','Flame Burst fire (Malicion, Azshara) - the watcher stays out of combat');

-- 8. Kalecgos looks for Malicion within 40 yd, not 20 (ours). Their path ends are 27.4 yd apart (4761.24,-7334.37,128.92
--    and 4782.98,-7319.07,135.52), so the breath found him only by the sum of the two models' sizes; a miss means no
--    kill and no credit while Kalecgos still says "And so it is done.". Frostfire Breath's own range is 40 yd.
UPDATE `smart_scripts` SET `target_param2` = 40 WHERE `entryorguid` = 36689 AND `source_type` = 0 AND `id` IN (2,4)
  AND `target_type` = 19 AND `target_param1` = 36649;

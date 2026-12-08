-- Azshara, Wasn't It Obvious? (14389): the fall from Ambitious Reach and the "death" on landing.
-- Ships with zone_azshara_b3.cpp (spell_azshara_fall_to_death_portal, spell_azshara_fall_to_death_aura,
-- npc_azshara_dead_player, player_azshara_spirit_world): neither half works without the other.
--
-- 1. Where the fall starts. Ambitious Reach 196474 (guid 183684, behind Joanna) makes its user cast 69814, which
--    force-casts 68744 "Fall to Death Portal" on him: TELEPORT_UNITS with TARGET_DEST_DB, Safe Fall 82655 and a
--    100 ms periodic dummy. 68744 had no spell_target_position row (mop_world, both TDBs). Instead the object carried a
--    SmartAI row (from the 2021 SmartAI import, in no TDB) that teleported the player to 3874.74 -4904.47 210 on its
--    gossip hello; the spell then "teleported" him onto that same spot. With the row below the spell does the move
--    and the SmartAI teleport goes, so that there is one teleport, done by the effect the periodic check follows.
--    Sourced: the sniffed Dead Player 37053 (guid 311492) lay at 3874.74 -4904.47, o 0.88: where a sniffing player
--    landed and "died". That spot is 49.1 yd from the centre of areatrigger 5610 (AreaTrigger.dbc: sphere of 46.54 yd
--    at 3922.08 -4891.25 150.86, phase id 171), the quest's only objective - 2.6 yd outside it.
--    OURS: the landing is 6 yd nearer to Anara on the same line (43 yd from the centre, terrain 146.6, same
--    orientation), so that the player stands inside the trigger when he turns "ghost" and the script reports it at
--    once; and the height, 33 yd above the ground - about two seconds of fall.
DELETE FROM `spell_target_position` WHERE `id` = 68744 AND `effIndex` = 0;
INSERT INTO `spell_target_position` (`id`,`effIndex`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(68744,0,1,3880.52,-4902.86,180.0,0.88);

--    Who may use Ambitious Reach. The object's data5 names PlayerCondition 9491, which the 5.4.8 PlayerCondition.dbc
--    does not hold and the core does not read: retail limited it, to whom is not known. It was open to anyone (a
--    player without the quest, an Alliance player, a player who finished the chain), each of whom fell into the
--    spirit world. OURS, on the object's spell 69814 (cast by nothing else): Wasn't It Obvious? 14389 in the log,
--    complete or rewarded, and Turning the Tables 14391 not yet rewarded - the fall is needed again by a player whom
--    Anara returned to life before Easy is Boring was done, or who abandoned Turning the Tables. A refused click
--    says "You cannot use the gateway yet" (custom cast error 151, the nearest wording the client has); the object
--    still dismounts its user before the cast is checked (core, every type-22 object).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceGroup` = 0 AND `SourceEntry` = 69814;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,69814,0,0,47,0,14389,74,0,0,184,151,'','Ambitious Reach (Forcecast Fall to Death Port) - Wasn''t It Obvious? in the log, complete or rewarded'),
(17,0,69814,0,0,8,0,14391,0,0,1,184,151,'','Ambitious Reach (Forcecast Fall to Death Port) - Turning the Tables not rewarded');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 196474 AND `source_type` = 1;
UPDATE `gameobject_template` SET `AIName` = '' WHERE `entry` = 196474;

-- 2. The landing. Sourced from the DBC: the 100 ms dummy of 68744 names 75404 "Fall to Death Aura", which removes
--    68744, names 69812 "Death?" and is itself removed by landing (AuraInterruptFlags 0x02000000, Player::HandleFall).
--    Neither dummy had a script, so nothing ever cast 75404 or 69812 on a player who fell.
--    OURS: 75404 has no duration and no area limit of its own; the spell_area row (no autocast) ties it to Bear's
--    Head like the rest of the chain, so a player who leaves the area in the air (a flight form) loses it there.
--    The objective: areatrigger 5610 exists in phase 171 only (AreaTrigger.dbc), the phase of 69812; the server did
--    not look at that and credited a living player who walked into the refuge. The condition restores it.
DELETE FROM `spell_area` WHERE `spell` = 75404 AND `area` = 1224;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(75404,1224,0,0,0,0,2,0,0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 30 AND `SourceGroup` = 0 AND `SourceEntry` = 5610;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(30,0,5610,0,0,1,0,69812,0,0,0,0,0,'','Areatrigger 5610 (Find Anara) - only in the spirit world (aura Death?)');
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_azshara_fall_to_death_portal','spell_azshara_fall_to_death_aura');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(68744,'spell_azshara_fall_to_death_portal'),
(75404,'spell_azshara_fall_to_death_aura');

-- 3. Dead Player 37053 is the personal summon of 69812 (effect 2, SummonProperties 942), not a world spawn. The
--    static copy guid 311492 (phase 1, invisible stalker model) with the entry's SmartAI "out of combat line of sight
--    1 yd -> cross-cast 69812 on the closest player" was the only way into the spirit world, on a spot nobody could
--    know, and the same SmartAI ran on every summoned body: each cast summoned a body that cast again. Neither TDB
--    has SmartAI for the entry. The summoned body now takes its owner's look and lies dead (C++).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 37053 AND `source_type` = 0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceEntry` = 37053 AND `SourceId` = 0;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_azshara_dead_player' WHERE `entry` = 37053;
DELETE FROM `creature_addon` WHERE `guid` = 311492;
DELETE FROM `creature` WHERE `guid` = 311492 AND `id` = 37053;

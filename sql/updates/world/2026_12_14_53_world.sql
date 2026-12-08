-- Azshara, Lake Mennar: Memories of the Dead (14215), the vision of the besieged academy.
-- Sourced: the ring buff "Attuned to Kalytha" without which she cannot be seen or spoken to, lost when it "falls off"
-- and back on abandon + retake (Wowhead 2011-03-05 [+182], 2010-12-16 [+9], 2010-11-27 [+8], 2013-06-30 [+4]); she paces
-- a very small area (2011-10-02 [+15]); acolytes and defenders fight off imps and defilers, the acolytes hold shields and
-- wards (wiki notes and acolyte gossip); the six defender says (wiki notes, broadcast_text 35878-35883).
-- Ours: how the buff is given (autocast in Lake Mennar while the quest is incomplete), the acolytes' ward beam and its
-- spell (67734 from the quest's own block 67704-67776), the rhythm of the defenders' says, sparring at 85%.
-- Demons stay hostile to the player in the vision (user question Q3, default: no source says otherwise).
-- The spawn rows of 35563 / 35565 / 35583 / 35584 / 35585 belong to the spawn section (F); only phase mask, movement and
-- AI are set here, and three demons that had nobody to fight are moved to the two defenders who had no demon (ours).

-- Attuned to Kalytha 67717 (detect invisibility type 7, 1000; AreaGroup 1743 = Lake Mennar 1234) was given by nothing.
-- Status 8 = incomplete: it goes when Selwyn credits the quest and on abandon, and comes back on re-entering the area.
DELETE FROM `spell_area` WHERE `spell` = 67717;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(67717,1234,14215,0,0,0,2,1,8,0);

-- The vision itself, Memories of the Dead 67704 (10 min, phase mask 4, the look of Kalytha), outlived an abandon: the
-- player stayed Kalytha in the vision until he left Lake Mennar or the 10 min ran out. A spell_area row without autocast
-- ties it to the incomplete quest: it goes with an abandon (Selwyn removes it himself when he credits). The row is also
-- tested when the aura is cast, with the caster's quest log (SpellInfo::CheckLocation), and a creature has none: Kalytha
-- cast it on the player, now the player casts it on himself (cast flags 0x10 force target self | 0x02 triggered).
DELETE FROM `spell_area` WHERE `spell` = 67704;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(67704,1234,14215,0,0,0,2,0,8,0);
UPDATE `smart_scripts` SET `action_param2` = 18 WHERE `entryorguid` = 35567 AND `source_type` = 0 AND `id` = 0 AND `action_type` = 11 AND `action_param1` = 67704;

-- The Spirit of Kalytha stood visible to everybody. 49414 Generic Quest Invisibility 1 = invisibility type 7, amount 1.
UPDATE `creature_template_addon` SET `auras` = '22650 49414' WHERE `entry` = 35567;
UPDATE `creature` SET `wander_distance` = 2, `MovementType` = 1 WHERE `guid` = 243105 AND `id` = 35567;

-- Memories of the Dead 67704 puts the player on phase mask 4 (aura 261 misc 4). The four acolytes stood on mask 2, which
-- nothing grants: nobody ever saw them. Their four Shield Bunnies stood in the normal world (mask 1) and wandered.
UPDATE `creature` SET `phaseMask` = 4 WHERE `id` = 35565 AND `guid` IN (243128,243130,243168,243172);
UPDATE `creature` SET `phaseMask` = 4, `wander_distance` = 0, `MovementType` = 0 WHERE `id` = 35585 AND `guid` IN (243054,243170,243203,243205);

-- The bunny has two displays, 328 (a rabbit) and 27823 (invisible), both with Probability 1, and the core picks by
-- weight (CreatureTemplate::GetRandomValidModel): every other ward would have been a rabbit on the end of the beam.
-- Both TDBs have Probability 0 on 328 and flags_extra 0.
UPDATE `creature_template_model` SET `Probability` = 0 WHERE `CreatureID` = 35585 AND `Idx` = 0 AND `CreatureDisplayID` = 328;

-- acolytes hold a beam on their ward (each has one bunny 27-31 yd away); cast flags 0x02 triggered | 0x20 aura not present
-- (event 60, in and out of combat: the demons keep the acolytes in combat for good, and a broken beam must come back)
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (35563, 35565) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (35563, 35565) AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,
 `event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,
 `action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,
 `target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35565,0,0,0,60,0,100,0,1000,1000,10000,10000,0,11,67734,34,0,0,0,0,19,35585,40,0,0,0,0,0,0,'Mennar Acolyte - Update - Channel ward beam on nearest Shield Bunny'),
(35563,0,0,0,0,0,100,0,3000,20000,25000,45000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Mennar Defender - In Combat - Say');

-- Ten defenders have a demon or two at their side; Defenders 243171 and 243204 had none, and Imp 243698, Defiler 243898
-- and Imp 243909 stood 20-41 yd from any defender, free to turn on a level 12 player. Each idle defender gets one of
-- them 4 yd in front of him, and the third joins Defender 243126 and his Defiler (z = terrain height + 0.1).
UPDATE `creature` SET `position_x` = 2726.0, `position_y` = -5405.6, `position_z` = 109.4, `orientation` = 2.59 WHERE `guid` = 243898 AND `id` = 35583;
UPDATE `creature` SET `position_x` = 2665.0, `position_y` = -5456.6, `position_z` = 115.9, `orientation` = 1.88 WHERE `guid` = 243909 AND `id` = 35584;
UPDATE `creature` SET `position_x` = 2756.5, `position_y` = -5285.5, `position_z` = 114.9, `orientation` = 2.22 WHERE `guid` = 243698 AND `id` = 35584;

-- Defender says. Creature text is delivered only to players in the speaker's phase (PlayerDistWorker -> InSamePhase),
-- so players in the normal world at the lake do not hear the vision.
DELETE FROM `creature_text` WHERE `CreatureID` = 35563 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(35563,0,0,'We mustn''t allow them through!',12,0,100,0,0,0,0,35878,0,'Mennar Defender - fighting'),
(35563,0,1,'More? Where are they all coming from!?',12,0,100,0,0,0,0,35879,0,'Mennar Defender - fighting'),
(35563,0,2,'Stop them!',12,0,100,0,0,0,0,35880,0,'Mennar Defender - fighting'),
(35563,0,3,'They''re storming the walls!',12,0,100,0,0,0,0,35881,0,'Mennar Defender - fighting'),
(35563,0,4,'We''re being overrun!',12,0,100,0,0,0,0,35882,0,'Mennar Defender - fighting'),
(35563,0,5,'Hold them off - just hold them off. The Archmage has a plan.',12,0,100,0,0,0,0,35883,0,'Mennar Defender - fighting');

-- The demons (FactionTemplate 2102) and the defenders and acolytes (1770) are hostile both ways and the demons wander,
-- so the battle was fought to the death within a minute and left corpses for 5 min. NPC damage stops at 85%.
DELETE FROM `creature_sparring_template` WHERE `creature_id` IN (35563, 35565, 35583, 35584);
INSERT INTO `creature_sparring_template` (`creature_id`,`health_limit_pct`,`comment`) VALUES
(35563,85,'Mennar Defender - endless fight in the Memories of the Dead vision (14215)'),
(35565,85,'Mennar Acolyte - endless fight in the Memories of the Dead vision (14215)'),
(35583,85,'Legion Defiler - endless fight in the Memories of the Dead vision (14215)'),
(35584,85,'Imp Desecrator - endless fight in the Memories of the Dead vision (14215)');

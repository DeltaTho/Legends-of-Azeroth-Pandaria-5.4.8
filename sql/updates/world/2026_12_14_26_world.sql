-- Azshara: 14155 Arborcide, the Talrendis Ancient turns on the shredder that cuts him. Section A1, dossier A2 (14155
-- claims 4, 5, 6, 7); walk A1-gate W2, M3.
--
-- What the player sees: the Ancient stands friendly and cannot be attacked. A shredder that stands right under him and
-- uses Buzzsaw (key 1) hurts him; with that first cut he turns hostile, yells "Keep your machines away from me, $r!
-- You'll be cleansed from this land like the weeds you are!" and fights: Boulder at 5-30 yd, Entangling Roots, a Smash
-- that knocks the shredder away, "howls out in pain" at 70 % and 40 %. He does not leave his spot. From then on Fling
-- Blade, the Grenade Launcher and Buzzsaw all hurt him, Recharge keeps the shredder going, and anyone can fight him,
-- also on foot. A pilot who backs out of his 30 yd can finish him with grenades and Fling Blade untouched. When the
-- fight is lost or left he turns friendly again and heals. When he dies, the killer and his group are credited by the
-- kill, and every other player on Arborcide within 100 yd by his Victory Aura; the gate battle then ends for each of
-- them (2026_12_14_25) and the standing Grabbit takes the quest. He is back after 60 s.
--
-- Sourced: Wowhead 2010-11-26 [+83] (friendly; stand on him in a shredder and press 1 to start), 2011-01-15 [+9] and
-- reply (go in close to get aggro, back off to the limit of Fling Blade, grenades and blade: he does not reach you),
-- 2010-12-17 reply ("he can't move and his boulder has only a 30 yard range"), 2010-11-24 [+4] and 2012-01-09 (grenades,
-- the healing button), 2011-01-28 and 2013-08-22 (killed on foot), 2010-11-27 [+9] and 2010-11-29 [+5] (the yell, heard
-- across the zone), the wiki (initially friendly, then hostile; grenades and Fling Blade from range; the new ability
-- is a heal). The always-friendly Ancient of the 2013-04 comments is called "currently bugged" there and "working
-- correctly" again on 2013-06-08. Broadcast texts 35481 (the yell), 35470 (the howl), 35480 (his greeting to Alliance
-- players, which is his gossip, not a combat line). Both TDBs: rows 1-5 (Boulder 66968, Roots 66967, Smash 66966, the
-- howls), npcflag gossip only, no quest starter. DBC 66993 "Quest Phase - Victory Aura" (castable while dead: kill
-- credit 35198 to the units within 100 yd, which needs conditions; nothing cast it).
-- Ours: the hostile faction (84, his own Talrendis camp: hostile to the Horde, friendly to the Alliance; hostile.py
-- 84 against the player factions: WILL FIGHT), turning on the first damage rather than on approach, the root that
-- keeps him on his spot.
-- Idempotent: absolute UPDATEs; DELETE + INSERT.
UPDATE `creature_template` SET `RegenHealth` = 1, `npcflag` = 1, `AIName` = 'SmartAI' WHERE `entry` = 35198;

-- Arborcide is given by the cowering Grabbit 35195 (and by the popup after 14146), who is there whenever it can be
-- taken; the mop-only starter row put a "!" over the tree the player is sent to fell.
DELETE FROM `creature_queststarter` WHERE `id` = 35198 AND `quest` = 14155;

-- Group 0 was said on aggro but held his Alliance greeting 35480 (that text is his gossip). Group 2 was an earlier
-- shape of this file.
DELETE FROM `creature_text` WHERE `CreatureID` = 35198 AND `GroupID` IN (0, 2);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(35198,0,0,'Keep your machines away from me, $r! You''ll be cleansed from this land like the weeds you are!',14,0,100,0,0,0,0,35481,2,'Talrendis Ancient - on aggro (zone-wide, as sourced)');

-- Rows 1-5 (both TDBs) stay: Boulder at 5-30 yd, Roots, Smash, the two howls.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35198 AND `source_type` = 0 AND `id` IN (0, 6, 7, 8, 9, 10, 11, 12, 13);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 8 AND `SourceEntry` = 35198 AND `SourceId` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
-- The yell is heard across the zone, so it is said once per spawn life, not at every engagement (an evade re-arms a
-- "no repeat" row: a pilot who cut him and left the seat could repeat it every few seconds). Event phase 1 = "has not
-- yelled yet", set on spawn and respawn and kept through resets (SMART_ACTION_SET_EVENT_FLAG_RESET 0).
(35198,0,11,12,11,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Talrendis Ancient - On Respawn - Set Event Phase 1 (may yell)'),
(35198,0,12,0,61,0,100,0,0,0,0,0,0,211,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Talrendis Ancient - Linked - Keep The Event Phase Through Resets'),
(35198,0,0,13,4,1,100,0,0,0,0,0,0,1,0,0,0,0,0,0,21,50,0,0,0,0,0,0,0,'Talrendis Ancient - On Aggro (Phase 1) - Yell Line 0 to the closest player'),
(35198,0,13,0,61,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Talrendis Ancient - Linked - Set Event Phase 2 (has yelled)'),
(35198,0,6,7,32,0,100,1,1,1000000,0,0,0,2,84,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Talrendis Ancient - On Damaged (the first Buzzsaw cut) - Set Faction 84 (No Repeat)'),
(35198,0,7,0,61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Talrendis Ancient - Linked - Attack Start Invoker'),
(35198,0,8,10,25,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Talrendis Ancient - On Reset (spawn, respawn, after a fight) - Restore Faction (friendly)'),
(35198,0,10,0,61,0,100,0,0,0,0,0,0,103,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Talrendis Ancient - Linked - Set Root On'),
(35198,0,9,0,6,0,100,0,0,0,0,0,0,11,66993,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Talrendis Ancient - On Death - Cast Quest Phase - Victory Aura');

-- 66993 Quest Phase - Victory Aura: both effects only on players who have Arborcide unfinished (the killer and his
-- group already have their credit from the kill itself).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 66993;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
(13,3,66993,0,0,32,0,16,0,0,0,'Victory Aura - players only'),
(13,3,66993,0,0,9,0,14155,0,0,0,'Victory Aura - on Arborcide');

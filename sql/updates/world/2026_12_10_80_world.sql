-- Mulgore, Bloodhoof Village: Krang Stonehoof's sparring show (dossier D, D-9 / 4.2).
--
-- Mop: none of it runs. Krang Stonehoof 3063 has no AI; Hulfnar Stonetotem 10599 and Thontek Rumblehoof 10600 carry factions
-- 1607 / 1606 (hostile to each other) with IMMUNE_TO_NPC, so they stand idle, and a SmartAI War Stomp nobody triggers; Hulfnar
-- wanders 3 yd; the eight Novice Warriors 10721 stand; no creature_text for any of them.
-- Sourced: TDB 4.4.2 and TDB 12.1.0 (identical rows, VerifiedBuild 0 scripts): templates faction 104, unit_flags 512
-- (IMMUNE_TO_NPC), flags_extra 0x40000042 (civilian, no xp, knockback immunity) on 10599/10600 - plus ours 0x00200000
-- (NO_KNOCK_BACK, the flag this core reads for knockback immunity; it does not read 0x40000000); Novice Warrior template addon
-- StandState 1 (sit); spawns 294712 (Hulfnar, idle, facing 0.260144) and 294698 (Thontek at -2337.35,-513.064, facing
-- 2.12583); creature_text 3063 groups 0-8, 10599 groups 0-1, 10600 group 0 (BroadcastText 5966-5968, 6005-6100, all in mop's
-- broadcast_text with VerifiedBuild 18019), moved to groups 10+. The show itself (smart_scripts 3063/10599/10600/10721 and
-- their action lists) is played by npc_krang_stonehoof / npc_krang_sparring_partner in zone_mulgore.cpp; the novices are
-- driven by Krang, so they need no AI.
-- Ours: the scripts' handling of interruptions (see zone_mulgore.cpp); the spawn row of Hulfnar and Thontek keep mop's
-- respawn (300 s, TDB 120).

-- Krang Stonehoof
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_krang_stonehoof' WHERE `entry`=3063;

-- Hulfnar Stonetotem, Thontek Rumblehoof
UPDATE `creature_template` SET `faction`=104, `unit_flags`=512, `flags_extra`=1075839042, `AIName`='',
  `ScriptName`='npc_krang_sparring_partner' WHERE `entry` IN (10599,10600);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (10599,10600) AND `source_type`=0;

UPDATE `creature` SET `MovementType`=0, `wander_distance`=0, `orientation`=0.260144 WHERE `guid`=260796 AND `id`=10599;
UPDATE `creature` SET `position_x`=-2337.35, `position_y`=-513.064, `position_z`=-9.29993, `orientation`=2.12583
  WHERE `guid`=260794 AND `id`=10600;

-- Novice Warrior: seated until Krang calls them up
UPDATE `creature_template_addon` SET `StandState`=1 WHERE `entry`=10721;

DELETE FROM `creature_text` WHERE `CreatureID` IN (3063,10599,10600) AND `GroupID` BETWEEN 10 AND 18;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(3063,10,0,'Hulfnar!  Thontek!  Stand and address me.',12,3,100,1,0,0,0,6005,0,'Krang Stonehoof - sparring show start'),
(3063,11,0,'I want you both to demonstrate the techniques I have taught you for the benefit of the younger students here.  Ready...  begin!',12,3,100,1,0,0,0,6020,0,'Krang Stonehoof - sparring show'),
(3063,12,0,'Enough talk you two!  Commence fighting!',12,3,100,22,0,0,0,6025,0,'Krang Stonehoof - sparring show fight'),
(3063,13,0,'Now that''s a War Stomp!  Good job!',12,3,100,21,0,0,0,6072,0,'Krang Stonehoof - War Stomp praise'),
(3063,13,1,'That''s how it''s done class!  You better be paying attention!',12,3,100,21,0,0,0,6073,0,'Krang Stonehoof - War Stomp praise'),
(3063,13,2,'Now that''s putting your hoof down!',12,3,100,21,0,0,0,6074,0,'Krang Stonehoof - War Stomp praise'),
(3063,14,0,'Ish nu!  That''s enough!',12,3,100,1,0,0,0,6091,0,'Krang Stonehoof - sparring show surrender'),
(3063,15,0,'Well Done!',12,3,100,1,0,6575,0,6038,0,'Krang Stonehoof - sparring show end'),
(3063,16,0,'Good, good.  Now bow to each other.',12,3,100,1,0,0,0,6098,0,'Krang Stonehoof - sparring show end'),
(3063,17,0,'Now bow to me.',12,3,100,1,0,0,0,6099,0,'Krang Stonehoof - sparring show end'),
(3063,18,0,'Good job you two.  Now go have a seat.',12,3,100,1,0,0,0,6100,0,'Krang Stonehoof - sparring show end'),
(10599,10,0,'Start running!',12,3,100,25,0,6280,0,5966,0,'Hulfnar Stonetotem - sparring show taunt'),
(10599,11,0,'Bring it on!',12,3,100,22,0,6281,0,5967,0,'Hulfnar Stonetotem - sparring show taunt'),
(10600,10,0,'Do not push me, or I will impale you on my horns!',12,3,100,22,0,6277,0,5968,0,'Thontek Rumblehoof - sparring show taunt');

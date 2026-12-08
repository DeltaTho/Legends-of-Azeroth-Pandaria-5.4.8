-- Azshara: the Orgrimmar Rear Gate is under attack only for a player on 14146 Defend the Gates! / 14155 Arborcide.
-- Section A1, dossiers A2 (14146 claims 2, 4, 5, 6; decisions) and A1 ("Rear Gate siege state").
--
-- What the player sees
--  * Before 14146 is accepted, after the Talrendis Ancient is dead (14155 complete or handed in), any Horde player on
--    another step and every Alliance player: a quiet gate. Labor Captain Grabbit 35086 stands at his post and serves his
--    quests; no Talrendis Raiders, no Orgrimmar Gatekeepers, no Backup Shredders, no cowering Grabbit.
--  * From accepting 14146 (offered over the radio when 14135 is handed in) until the Ancient dies: the standing Grabbit is
--    gone; in his place Grabbit 35195 cowers (he still takes 14146 and gives 14155). Talrendis Raiders hold the ground in
--    front of the gate and fight the Orgrimmar Gatekeepers, who shout "Defend the gates!"; two Backup Shredders stand
--    behind Grabbit for a player who lost his own. 14146 is handed in from the log with "Nice kills, ..." and Arborcide is
--    offered at once; the attack goes on until the Ancient is dead, then the gate is quiet again and the standing Grabbit
--    takes 14155.
--  * Two players at the gate on different steps each see their own state; a player in the battle is seen by the others
--    fighting nothing (and the reverse), as with every phased event.
--
-- Sourced: Wowhead (Ag'tor 2010-11-26 [+12], 14117 2013-03-25 [+27], 2011-05-03 [+2]: the attack runs from Defend the
-- Gates! until the Ancient dies; 14146 2010-11-24 [+4]: the turn-in Grabbit cowers; 2010-11-26 [+5]: log turn-in and the
-- next quest at once; 2010-12-17 [+18], 2011-01-28 [+3]: the backups behind Grabbit were a phasing matter); DBC 66886
-- "Quest Phase - Defend the Gates" (a phase aura: the battle was a phased layer); both TDBs: quest Flags 589824, no
-- spawn of 35177 / 35190 / 35195 (their sniffers were never in the battle), Grabbit 35086 faction 2159; TDB 4.4.2
-- quest_offer_reward 14146.
-- Ours (no source records it): the phase ids (the DBC's own phase 170 is listed in phase_area for Western Plaguelands
-- and would be stripped here; 123 / 124 are unnamed "Blank Phase" ids with no spawn, phase_area row, condition or
-- spell: checked 2026-12-07), the zone-wide grant, the Gatekeepers as part of the battle layer (a creature in a phase
-- and one in none cannot see each other, so phase-0 gatekeepers could never fight the raiders; neither TDB spawns
-- them), the gatekeepers seeking raiders, the 85 % sparring limits, Grabbit 35195 not attackable by NPCs, the 30 s
-- respawn of the Backup Shredders.
-- Section E puts the two Ag'tor Bloodfists on these phases (35194 in 123, 8576 in 124) in its own file.
-- Idempotent: absolute UPDATEs; DELETE + INSERT.

SET @PH_BATTLE := 123, @PH_CALM := 124, @ZONE := 16;

-- 1. The layers. By entry: section F deletes doubled raiders and gatekeepers before this file.
UPDATE `creature` SET `phaseId` = @PH_BATTLE WHERE `id` IN (35177, 35190, 35195, 35196) AND `map` = 1;
UPDATE `creature` SET `phaseId` = @PH_CALM WHERE `id` = 35086 AND `map` = 1;
-- A Backup Shredder is used up by each click and there are two of them.
UPDATE `creature` SET `spawntimesecs` = 30 WHERE `id` = 35196 AND `map` = 1;

DELETE FROM `phase_area` WHERE `AreaId` = @ZONE AND `PhaseId` IN (@PH_BATTLE, @PH_CALM);
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(@ZONE,@PH_BATTLE,'Azshara - Orgrimmar Rear Gate under attack (Defend the Gates! until the Talrendis Ancient is dead)'),
(@ZONE,@PH_CALM,'Azshara - Orgrimmar Rear Gate quiet (everyone not in the gate battle)');

-- CONDITION_QUESTSTATE (47) masks: 1 none, 2 complete, 8 incomplete, 64 rewarded. Rows of one ElseGroup are ANDed.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 26 AND `SourceGroup` IN (@PH_BATTLE, @PH_CALM) AND `SourceEntry` = @ZONE;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`Comment`) VALUES
-- battle = 14146 in the log  OR  14155 incomplete  OR  (14146 rewarded AND 14155 not taken)
(26,@PH_BATTLE,@ZONE,0,0,47,0,14146,10,0,0,'Gate battle: Defend the Gates! in the log'),
(26,@PH_BATTLE,@ZONE,0,1,47,0,14155,8,0,0,'Gate battle: Arborcide incomplete'),
(26,@PH_BATTLE,@ZONE,0,2,47,0,14146,64,0,0,'Gate battle: Defend the Gates! rewarded'),
(26,@PH_BATTLE,@ZONE,0,2,47,0,14155,1,0,0,'Gate battle: and Arborcide not taken'),
-- quiet = NOT battle = (!A AND !B AND !C) OR (!A AND !B AND !D)
(26,@PH_CALM,@ZONE,0,0,47,0,14146,10,0,1,'Gate quiet: Defend the Gates! not in the log'),
(26,@PH_CALM,@ZONE,0,0,47,0,14155,8,0,1,'Gate quiet: Arborcide not incomplete'),
(26,@PH_CALM,@ZONE,0,0,47,0,14146,64,0,1,'Gate quiet: Defend the Gates! not rewarded'),
(26,@PH_CALM,@ZONE,0,1,47,0,14146,10,0,1,'Gate quiet: Defend the Gates! not in the log'),
(26,@PH_CALM,@ZONE,0,1,47,0,14155,8,0,1,'Gate quiet: Arborcide not incomplete'),
(26,@PH_CALM,@ZONE,0,1,47,0,14155,1,0,1,'Gate quiet: Arborcide complete or rewarded');

-- 2. The fight in the battle layer. Raiders (faction 84) and gatekeepers (85) are hostile both ways. Gatekeepers
--    (level 16) would wear the level 11-12 raiders down and cost the player his kill credit (a creature that NPCs took
--    below half gives none), so NPC damage stops at 85 % on both sides: the battle lasts until players end it.
DELETE FROM `creature_sparring_template` WHERE `creature_id` IN (35177, 35190);
INSERT INTO `creature_sparring_template` (`creature_id`,`health_limit_pct`,`comment`) VALUES
(35177,85,'Talrendis Raider - endless fight with the Orgrimmar Gatekeepers at the Rear Gate (14146)'),
(35190,85,'Orgrimmar Gatekeeper - endless fight with the Talrendis Raiders at the Rear Gate (14146)');
-- A blow that would kill is cut to "health - 1" even from above the limit (Unit::DealDamage), so one hard hit (the
-- level 45 Ag'tor 35194 that section E puts into this phase) leaves a raider at 1 health, and the player's finishing
-- blow would then be far less than the half a kill credit needs. CREATURE_FLAG_EXTRA_NO_PLAYER_DAMAGE_REQ (0x400000)
-- on the raiders: whoever of the players finishes a raider is credited, however much the defenders did before (ours;
-- with the sparring limit no NPC can ever make the kill itself).
UPDATE `creature_template` SET `flags_extra` = 4194304 WHERE `entry` = 35177;
-- Standing NPCs never start a fight on their own (line of sight is checked on movement only).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35190;
-- Their old row id 0 (On Aggro: "Defend the gates!" / "For the Horde!" / "For the Warchief!") goes: creature text is
-- sent to every player in range by phase mask, not by phase id (CreatureTextMgr::SendChatPacket), so players at the
-- quiet gate would hear and see the speech bubbles of gatekeepers they cannot see. Rows 1-3 stay (the enrage emote of
-- row 2 needs 30 % health, which NPC damage no longer reaches). Raiders, Grabbit 35195 and the Backup Shredders have
-- no text.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35190 AND `source_type` = 0 AND `id` IN (0, 4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35190,0,4,0,1,0,100,0,2000,6000,6000,12000,0,49,0,0,0,0,0,0,19,35177,25,0,0,0,0,0,0,'Orgrimmar Gatekeeper - Out of Combat - Attack closest Talrendis Raider');
-- The cowering Grabbit (2160) and the raiders are hostile by faction; he is a quest giver, not a combatant.
UPDATE `creature_template` SET `unit_flags` = 512 WHERE `entry` = 35195;

-- 3. 14146: handed in from the log (both TDBs 589824), with its reward text (TDB 4.4.2; missing in mop).
UPDATE `quest_template` SET `Flags` = 589824 WHERE `ID` = 14146;
DELETE FROM `quest_offer_reward` WHERE `ID` = 14146;
INSERT INTO `quest_offer_reward` (`ID`,`Emote1`,`Emote2`,`Emote3`,`Emote4`,`EmoteDelay1`,`EmoteDelay2`,`EmoteDelay3`,`EmoteDelay4`,`RewardText`,`VerifiedBuild`) VALUES
(14146,4,1,0,0,0,0,0,0,'Nice kills, $N - They''ve never dealt with the likes of you!',0);

-- 4. Labor Captain Grabbit 35086: faction as both TDBs (Bilgewater Cartel: friendly to Horde, hostile to Alliance), as
--    the cowering 35195 already is (2160).
UPDATE `creature_template` SET `faction` = 2159 WHERE `entry` = 35086;
-- Ours: with 2159 an Alliance player (always in the quiet phase) could kill the level 15 giver of the whole Rear Gate
-- chain, 300 s respawn. Neither TDB gives him a protecting flag; UNIT_FLAG_IMMUNE_TO_PC keeps players from attacking
-- him and changes nothing for the Horde (gossip and quests do not use it).
UPDATE `creature_template` SET `unit_flags` = 256 WHERE `entry` = 35086;

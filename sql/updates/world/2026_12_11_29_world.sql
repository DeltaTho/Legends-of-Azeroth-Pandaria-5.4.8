-- Kezan: ambient life from both TDBs - the Kaja'Cola Balloons advertise, the crying partygoers cry, the socialites sit
-- (coverage audit 1.13; KP.md section 7, returned as cosmetic).
--
-- Mop: 37804 Kaja'Cola Balloon (9 spawns) has six machine-translated yells and no AI; 35201 Kezan Partygoer (15, seated) has
-- no AI; 48961 Kezan Socialite (31, state 32) has no template aura, so the 25 without their own addon stand.
-- Sourced: TDB 4.4.2 / 12.1.0 SmartAI 37804 "Out of Combat - Say Line 0" (30-120 s); BroadcastText 37401-37408 (the balloon
-- slogans: "Drink Kaja'Cola!", "Kaja'Cola! It gives you IDEAS!", ...; TDB's own 37804 texts are partygoer lines filed under the
-- wrong entry); SmartAI 35201 "On Update - Play Emote 18" (cry; initial 1-9 s, repeat 10-40 s); template addon 48961 aura
-- 91298 (Cosmetic - Sit).
-- Ours: the balloon texts as says (TDB type 12; mop had yells - nine balloons yelling every minute or two would fill the chat
-- across town); the emote row out of combat only (event 1; they never fight).
-- Not built: 35185's random movement (TDB AnimTier 3, hovering in the pool, mop 0: random moves would walk them out of the
-- pool) and the gossip-hello random emotes of 48719/48721/48806/48949/51411/37761/37762 (cosmetic; no rows found in the 12.1.0
-- dump).
DELETE FROM `creature_text` WHERE `CreatureID`=37804;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`SoundType`,`BroadcastTextId`,`TextRange`,`comment`) VALUES
(37804,0,0,'Drink Kaja''Cola!',12,0,100,0,0,0,0,37401,0,'Kaja''Cola Balloon'),
(37804,0,1,'All new Kaja''Cola! Now with 100 percent more ideas!',12,0,100,0,0,0,0,37402,0,'Kaja''Cola Balloon'),
(37804,0,2,'Take the Kaja''Cola Taste Test Challenge!',12,0,100,0,0,0,0,37403,0,'Kaja''Cola Balloon'),
(37804,0,3,'Kaja''Cola! It gives you IDEAS!',12,0,100,0,0,0,0,37404,0,'Kaja''Cola Balloon'),
(37804,0,4,'Kaja''Cola! Jinxy the Weasel says, Drink it... or else!',12,0,100,0,0,0,0,37405,0,'Kaja''Cola Balloon'),
(37804,0,5,'Kaja''Cola is a proud sponsor of the Bilgewater Buccaneers!',12,0,100,0,0,0,0,37406,0,'Kaja''Cola Balloon'),
(37804,0,6,'Kaja''Cola! When your tinkering has to be second to none!',12,0,100,0,0,0,0,37407,0,'Kaja''Cola Balloon'),
(37804,0,7,'Enjoy the refreshingly intelligent taste of all new Kaja''Cola!',12,0,100,0,0,0,0,37408,0,'Kaja''Cola Balloon');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (37804,35201) AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (37804,35201) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(37804,0,0,0,1,0,100,0,30000,120000,30000,120000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kaja''Cola Balloon - Out of Combat - Say Line 0'),
(35201,0,0,0,1,0,100,0,1000,9000,10000,40000,0,5,18,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Out of Combat - Play Emote 18 (cry)');
UPDATE `creature_template_addon` SET `auras`='91298' WHERE `entry`=48961;

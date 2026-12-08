-- Azshara, Southern Rocketway Terminus: the Twilight Skies check-in and pre-flight demonstration are there only for
-- a player on Twilight Skies.
-- Section E, dossier E ("Phase 236"), draft E-visibility block B. Goes with section D2's files 2026_12_17_20 .. 23 and
-- zone_azshara_d2.cpp (the flight, the Loudspeaker's countdown): D2 wrote no spawn or phase row and says its lines
-- only to players in the speaker's phase.
--
-- What the player sees: on the terminus roof Friz Groundspin 50367, Hobart Grapplehammer 47209, Assistant Greely
-- 47208, the Loudspeaker 47206, the Air Defense Cannon 47210 and the demonstration parachute 47217 appear when
-- Twilight Skies (the check-in, 28849) is accepted, and stay until the flight quest 26388 is handed in: Friz takes
-- the check-in and gives the flight, the demonstration runs, the countdown is heard. Everybody else sees the roof with
-- Geezle, the rocket-jockey and the rocketway only. Before, the six stood there for everybody.
-- Sourced: both TDBs spawn exactly these six in PhaseId 236 (zone 16, area 4828); this client's Phase.dbc 236 is
-- "Twilight Highlands Horde Zeppelin Event", the phase of the flight's own auras 85287 / 85297.
-- Ours: the window (neither TDB grants 236 by area or condition), from the quest roles: Friz ends 28849 and starts
-- 26388. Group 1 keeps the roof for a character that got the flight quest by the old route without the check-in.
-- Friz has no other role (npcflag 2, no gossip, no taxi); Hobart 36379 and Greely 36077 on the ground floor are other
-- entries and stay for everybody. Players always keep phase 169 as well (Player::Update, WorldObject::IsPhased), so
-- everything in no phase stays visible to a player in 236.
-- Idempotent: DELETE + INSERT; absolute UPDATE.

DELETE FROM `phase_area` WHERE `AreaId` = 16 AND `PhaseId` = 236;
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(16,236,'Azshara - Southern Rocketway Terminus: Twilight Highlands Horde Zeppelin Event (Twilight Skies)');

-- CONDITION_QUESTSTATE (47) masks: 1 none, 2 complete, 8 incomplete, 64 rewarded.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 26 AND `SourceGroup` = 236 AND `SourceEntry` = 16;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,236,16,0,0,47,0,28849,74,0,0,0,0,'','Zeppelin event - Twilight Skies (check-in) taken, complete or rewarded'),
(26,236,16,0,0,47,0,26388,64,0,1,0,0,'','Zeppelin event - and Twilight Skies (flight) not rewarded'),
(26,236,16,0,1,47,0,26388,10,0,0,0,0,'','Zeppelin event - or Twilight Skies (flight) in the log');

UPDATE `creature` SET `phaseId` = 236
WHERE `guid` IN (194918, 194919, 194920, 194921, 300859, 300860)
  AND `id` IN (47206, 47208, 47209, 47210, 47217, 50367) AND `map` = 1;

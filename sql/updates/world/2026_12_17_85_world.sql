-- Azshara, Northern Rocketway Terminus: Kalec waits there from Turning the Tables until Fade to Black is handed in;
-- then Azuregos stands there until Farewell, Minnow is handed in.
-- Section E, dossier E ("Terminus Kalec", "Quest invisibility" row 36676), drafts E-terminus-kalec and E-visibility C6.
-- MUST SHIP WITH section B3's 2026_12_15_43 (Azuregos 311484 moved to the ground, his own addon row deleted so that
-- the entry's 49415 hides him: after that file these rows are the only thing that shows the giver of 14392) and
-- 2026_12_15_44 (the terminus Kalec, spawn 311490, in no phase: without this file he stands there for everybody in
-- every state, a second Kalec beside Azuregos).
--
-- What the player sees
--  * Before Turning the Tables 14391 is accepted: no Kalec and no Azuregos at the terminus. Kalec is in Bilgewater
--    Harbor (spawn 194855, no phase, for everybody, always).
--  * 14391 accepted (from the Spirit of Azuregos): Kalec stands at the terminus; he takes 14391 and gives and takes
--    Fade to Black 24467 there (so does the harbor Kalec; Kalecgos 36689 at Sable Ridge takes 24467 too).
--  * 24467 handed in: Kalec is gone from the terminus and Azuregos stands there; he gives Farewell, Minnow 14392 (once
--    Pro-liberation and Ice Cold are done, 2026_12_15_43).
--  * 14392 handed in (to Sorata): Azuregos is gone.
-- Sourced: 14391's turn-in is at the terminus (TDB 12.1.0 quest POI; Wowhead pins; 2010-11-25 [+6]); 24467's
-- completion log "Speak to Kalecgos at the Northern Rocketway Terminus"; "Kalec phased out as I landed and Azuregos
-- appeared" (2011-04-19 [+1]); Azuregos appears after Fade to Black (14299 2010-11-24 [+27]); his entry carries 49415
-- Generic Quest Invisibility 2 (type 8) and 69141 "See Quest Invis 2" (type 8, 1000) is limited by the DBC to the
-- terminus areas 2497 and 4814 (AreaGroup 2143).
-- Ours: Kalec's lower bound (no source has him there before 14391 sends the player; earlier he would be a second
-- giver of 14130 and ender of 14407 far from the harbor), the phase id, and both windows' exact states.
--  * Phase 2274 "Marcio's Test Phase" (Phase.dbc, flags 0, in no phase group, granted by no spell): used by no
--    spawn, phase_area row, condition, script or other section's file. Not 197 as first planned: that id is listed
--    for Silverpine's area 130 too, and WorldObject::UpdateAreaAndZonePhase removes every phase listed for another
--    area before re-adding by condition, so every holder in either zone would lose and regain it on each area change
--    and quest update (phase packet, visibility pass, pets). Not 236: that one is zone-wide for every Twilight Skies
--    player. Zone-wide (AreaId 16) so that he does not pop at an area border.
--  * Both areas get a 69141 row: the border runs 40 yd north of Azuregos and with one row he would vanish for a
--    player stepping over it.
-- The spawn's phase is set by UPDATE on a row 2026_12_15_44 creates (DELETE + INSERT, phase 0, its comment still
-- says 197). If that file is ever edited after both are applied, the updater re-runs it alone and Kalec stands at
-- the terminus for everybody again, with no error: re-run this file then, or let _44 insert phaseId 2274 itself.
-- 69141's limit to 2497 + 4814 was read from the DBC (SpellCastingRequirements 4901 -> AreaGroup 2143).
-- Idempotent: DELETE + INSERT; absolute UPDATE.

-- 1. Azuregos 36676: seen while Fade to Black is rewarded and Farewell, Minnow is not (quest_end_status 11 = none,
--    complete, incomplete).
DELETE FROM `spell_area` WHERE `spell` = 69141 AND `area` IN (2497, 4814);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`gender`,`autocast`,
  `quest_start_status`,`quest_end_status`) VALUES
(69141,2497,24467,14392,0,0,2,1,64,11),
(69141,4814,24467,14392,0,0,2,1,64,11);

-- 2. The terminus Kalec: 14391 taken, complete or rewarded (it has no objectives) and 24467 not rewarded.
DELETE FROM `phase_area` WHERE `AreaId` = 16 AND `PhaseId` = 2274;
INSERT INTO `phase_area` (`AreaId`,`PhaseId`,`Comment`) VALUES
(16,2274,'Azshara - Kalec at the Northern Rocketway Terminus (Turning the Tables .. Fade to Black)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 26 AND `SourceGroup` = 2274 AND `SourceEntry` = 16;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,
  `ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,
  `ErrorType`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(26,2274,16,0,0,47,0,14391,74,0,0,0,0,'','Azshara phase 2274 - Turning the Tables taken, complete or rewarded'),
(26,2274,16,0,0,47,0,24467,64,0,1,0,0,'','Azshara phase 2274 - Fade to Black not rewarded');
UPDATE `creature` SET `phaseId` = 2274 WHERE `guid` = 311490 AND `id` = 35867;

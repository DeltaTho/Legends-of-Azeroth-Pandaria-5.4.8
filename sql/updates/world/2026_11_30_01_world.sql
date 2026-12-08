-- Ashenvale, Splintertree Post: Kadrak 33837 stands in Splintertree only for a player whose 13712 To the Rescue! is complete
-- or rewarded (dossier A F-A4, section 3; plan.md S1).
--
-- Sourced: comment 2011-12-12 [+79] on 13712: "there is no Kadrak in Splintertree until AFTER you complete the quest, & he
--   will accept the quest hand-in fine"; neither TDB nor the TCPP 4.3.4 sniff spawns 33837 (never seen in the default
--   phase). 64241 "Quest Phase 2" (aura 261 misc 0 / miscB 171) sits in Kadrak's spell block between 64239 Summon Brutusk
--   III / 64240 Summon Kadrak and 64243 Kadrak Gossip Timer; the DBC makes it permanent, hidden client-side, kept through
--   death, castable while dead or mounted, and limits it to AreaGroup 2993 = Ashenvale (331) and Northern Barrens (17) -
--   the two zones of the ride. It is the "keep this phase" aura of 13712.
-- Inferred / ours: that Kadrak 33837 stands in that phase 171 (no source says how retail kept him visible; the spell
--   block, the gate object "Phase 2" and the scene entry "Raging Ancient [Phase 2 Kodo Ride Scenery]" point there), and who
--   holds the aura: every player in Ashenvale with 13712 complete or rewarded (quest_start_status 66), by spell_area
--   autocast. Evaluated at the ride's credit, on arriving in the zone from the wind-rider shortcut, at login and on
--   resurrection; it goes on leaving the zone (the DBC's own limit) and when 13712 is abandoned before the turn-in.
--   Why the aura and not a phase_area row: phase_area already lists 171 for zone 28 (Western Plaguelands, Koltira); a
--   second row would make UpdateAreaAndZonePhase strip and re-add 171 for players there on every quest update. With the
--   aura nothing changes outside Ashenvale, and the DBC spell is used for what it was made for.
-- Phase 171 keeps phaseMask 1 (misc 0, no spell_phase row): a player wearing Imp Disguise (phaseMask 2) does not see him.
-- Choice points: the area (331; 431 would limit it to Splintertree Post), the quest states (66).

UPDATE `creature` SET `phaseId` = 171 WHERE `guid` = 311012 AND `id` = 33837;

DELETE FROM `spell_area` WHERE `spell` = 64241 AND `area` IN (331, 431);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(64241, 331, 13712, 0, 0, 0, 2, 1, 66, 0);

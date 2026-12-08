-- Ashenvale, Splintertree Post: the "attack on Splintertree" camp state (the gate object's "Phase 1") is seen only by the
-- imp of 13798 Rain of Destruction; the kodo-ride gate ("Phase 2") is retired; the normal camp is left as sniffed.
-- Dossier A sections 1-3 (plan.md S1).
--
-- Sourced: the three gate objects are named "Splintertree Gate - Normal" (194648), "- Phase 1" (194649), "- Phase 2"
--   (194647). 63704 Imp Disguise (13798) is transform 33804 + aura 261 misc 2 / miscB 170 in the 5.4.8 DBC = old phaseMask 2,
--   phase id 170. Both TDBs and the TCPP 4.3.4 sniff have only the normal camp in the default phase (33760 33726 33728
--   33766 33825 33688 33697 12903 33195, gate 194648 in TCPP) and none of the entries moved here. Comment 2010-07-09 on
--   13798: "As you leave the tunnel you will see that almost everyone in the camp has been killed. Only Draaka and her
--   siege engine are still standing"; wiki: "The mine will phase". Comments 2010-08-12 and its replies: players walked off
--   the tower into the attackers, waited at the mark and ran back, again and again, and nobody reports being attacked.
-- Inferred / ours:
--   * which spawns make up that state: the whole 311029-311242 import batch except Kadrak (its Durak 33977, Draaka 33961,
--     demolisher 33960, cowering peons 33807, overseers 33979, dead guards 33944, missile and rock bunnies, all 29 bowmen
--     33914, the assailants 33945 and ancients 33912 - the "30 elves / 5 ancients" of 13798);
--   * phaseMask 3 on the two Splintertree Tower spell foci 301007 (ours already, in no TDB): Throw Accursed Ore 64074 needs
--     focus 1605 and Spell::SearchSpellFocus only finds objects in the caster's phaseMask (GameObjectSearcher), which for the
--     imp is 2 - with the foci in mask 1 the ore could never be thrown;
--   * the dead guards 33944 get the corpse flags the sniffed road corpses 56894 of the same name have (TDB 12.1.0:
--     0x22040000 STUNNED | NOT_SELECTABLE | PREVENT_EMOTES): the elves stand 1-6 yd from them and could attack a body that
--     is only stunned (Unit::isTargetableForAttack refuses NOT_SELECTABLE);
--   * the bowmen and assailants do not start fights (flags_extra CIVILIAN, as mop's ancients 33912 of the same layer
--     already have): see the comments above. They die to the fel fire through their SmartAI as before;
--   * the kodo-ride gate goes to phaseMask 4 (the old mask of 64241 "Quest Phase 2"), which nothing in this core grants:
--     the 13712 ride plays with private actors in the normal phase and a public door cannot open for one player.
-- This core: a player with 63704 gets phase id 170 (WorldObject::SetPhased) AND phaseMask 2 instead of 1
--   (PhaseMgr::RegisterPhasingAuraEffect -> PhaseData::SendPhaseMaskToPlayer), so he sees only this layer (and all-mask
--   spawns) and nobody without the aura sees it. Phase 170 is also listed for zone 28 in phase_area: UpdateAreaAndZonePhase
--   strips it and puts it back from the aura in the same pass, with one visibility update at the end.

-- 1. The attack state: phaseMask 2 + phase 170.
--    Was: 33912, 33945 and 23 of 29 x 33914 in phaseMask 2 (seen by nobody: nothing cast 63704); 33807 33814 33944 33948
--    33960 33961 33977 33979 and 6 x 33914 in phaseMask 1 = on top of the normal camp for everybody.
UPDATE `creature` SET `phaseMask` = 2, `phaseId` = 170
 WHERE `map` = 1 AND `zoneId` = 331
   AND `id` IN (33807, 33814, 33912, 33914, 33944, 33945, 33948, 33960, 33961, 33977, 33979);

--    Splintertree Gate - Phase 1 (closed, at ground level): only in that state.
UPDATE `gameobject` SET `phaseMask` = 2, `phaseId` = 170 WHERE `guid` = 183507 AND `id` = 194649;

--    The tower spell foci of the Accursed Ore: in both states (choice point: one value).
UPDATE `gameobject` SET `phaseMask` = 3 WHERE `guid` IN (217373, 217374) AND `id` = 301007;

-- 2. Splintertree Gate - Phase 2 (type 0 door of the 13712 scenery): retired, kept. Was phaseMask 1: a second closed gate.
--    Splintertree Gate - Normal 194648 (guid 169610, swung up at z 98.3) stays: the gateway is open in the normal state.
UPDATE `gameobject` SET `phaseMask` = 4 WHERE `guid` = 182991 AND `id` = 194647;

-- 3. The bodies of the attack state lie still and are bodies: Splintertree Guard 33944 (template aura 29266) had
--    MovementType 1 / wander 3 and unit_flags 0.
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0 WHERE `map` = 1 AND `zoneId` = 331 AND `id` = 33944;
UPDATE `creature_template` SET `unit_flags` = 570687488 WHERE `entry` = 33944;

--    Triggers and posed NPCs of the state that wandered 3 yd (import default): missile targets, rock bunnies, the cowering
--    peons (emote 431) and Draaka 33961, who stands ON the demolisher (z 104.9 over 98.4).
UPDATE `creature` SET `MovementType` = 0, `wander_distance` = 0
 WHERE `map` = 1 AND `zoneId` = 331 AND `MovementType` = 1 AND `id` IN (33807, 33814, 33948, 33961);

-- 4. The attackers leave the imp alone (choice point: flags_extra bit 2 on two templates).
UPDATE `creature_template` SET `flags_extra` = `flags_extra` | 2 WHERE `entry` IN (33914, 33945);

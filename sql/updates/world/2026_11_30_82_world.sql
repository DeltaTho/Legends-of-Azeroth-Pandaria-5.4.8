-- Ashenvale fix round 1 (S5, item 1): 13947 Blastranaar! targets in phaseMask 2.
-- 65469 Ride Wind Rider carries aura 261 with misc 2 / miscB 170 (5.4.8 SpellEffect, read again). On a player HandlePhase adds
-- phase id 170 AND PhaseMgr::RegisterPhasingAuraEffect takes misc as a phase mask: PhaseData::SendPhaseMaskToPlayer sets the
-- rider's mask to 2 (not 3), and Unit::SetPhaseMask passes it to the charmed wind rider. Visibility and spell target searches
-- need both the mask and the phase id (WorldObject::InSamePhase), so the targets in mask 1 + phase 170 (2026_11_30_47) were
-- invisible and untargetable from the ride. They go to mask 2 + phase 170, as S1's Splintertree attack layer under Imp Disguise
-- 63704 (the same aura shape), ~2 km away (ruling R8). The S1 reviewer's lead was right; the vehicles walk had missed the mask.
UPDATE `creature` SET `phaseMask`=2 WHERE `id` IN (34494,34492,34501) AND `map`=1 AND `zoneId`=331 AND `phaseId`=170;
